local api = vim.api
-- SVG stays editable and searchable as text.
local extensions = { "png", "jpg", "jpeg", "gif", "webp", "avif", "bmp", "ico", "tif", "tiff", "jxl", "qoi", "heic" }
local messages = api.nvim_create_namespace("image-preview")
local placements = {}
local png_header = "\137PNG\r\n\26\n"
local max_side = 2560
local max_png_bytes = 4 * 1024 * 1024
local cell_ratio = 0.5
local queried_cell_size = false

local function supported()
  local term = vim.env.TERM
  local program = vim.env.TERM_PROGRAM
  local kitty = term == "xterm-kitty"
    or term == "xterm-ghostty"
    or term == "xterm-rex"
    or program == "ghostty"
    or program == "rex"
  return kitty
    and vim.ui.img
    and not (vim.env.TMUX or vim.env.ZELLIJ)
    and vim.iter(api.nvim_list_uis()):any(function(ui)
      return ui.stdout_tty
    end)
end

local function remove(win)
  local preview = placements[win]
  placements[win] = nil
  if preview.id then
    vim.ui.img.del(preview.id)
  end
  if preview.job and not preview.job:is_closing() then
    preview.job:kill(15)
  end
end

local function clean(buf)
  local tab = api.nvim_get_current_tabpage()
  for win, preview in pairs(placements) do
    if
      buf == preview.buf
      or not api.nvim_win_is_valid(win)
      or api.nvim_win_get_tabpage(win) ~= tab
      or api.nvim_win_get_buf(win) ~= preview.buf
    then
      remove(win)
    end
  end
end

local function place(win, preview)
  local pos = vim.fn.screenpos(win, 1, 1)
  local info = vim.fn.getwininfo(win)[1]
  local max_width, max_height = info.width - info.textoff, info.height
  local covered = api.nvim_win_get_config(win).relative == "" and api.nvim_win_get_config(0).relative ~= ""
  if pos.row == 0 or pos.col == 0 or max_width <= 0 or max_height <= 0 or covered then
    if preview.id then
      vim.ui.img.del(preview.id)
      preview.id, preview.bounds = nil, nil
    end
    return
  end

  local aspect = preview.width / preview.height / cell_ratio
  local width = math.min(max_width, math.max(1, math.floor(max_height * aspect)))
  local height = math.min(max_height, math.max(1, math.floor(max_width / aspect)))
  local width_limited = max_width < max_height * aspect
  local bounds = {
    row = pos.row + math.floor((max_height - height) / 2),
    col = pos.col + math.floor((max_width - width) / 2),
    -- With only one dimension set, the terminal preserves the aspect ratio.
    width = width_limited and width or 0,
    height = width_limited and 0 or height,
    zindex = -1,
  }
  if not vim.deep_equal(preview.bounds, bounds) then
    preview.id = vim.ui.img.set(preview.id or preview.png, bounds)
    preview.bounds = bounds
  end
end

local function png_dimension(data, offset)
  local a, b, c, d = data:byte(offset, offset + 3)
  return ((a * 256 + b) * 256 + c) * 256 + d
end

local function read_png(path)
  local ok, data = pcall(vim.fn.readblob, path)
  if ok and #data >= 24 and data:sub(1, #png_header) == png_header then
    return data
  end
end

local function show_message(buf, message)
  api.nvim_buf_set_extmark(buf, messages, 0, 0, {
    id = 1,
    virt_text = { { message, "Comment" } },
    virt_text_pos = "overlay",
  })
end

local function render(path, buf, win)
  if not api.nvim_win_is_valid(win) or api.nvim_win_get_buf(win) ~= buf then
    return
  end
  if not supported() then
    show_message(buf, "Image preview requires a Kitty Graphics terminal and Neovim with vim.ui.img.")
    return
  end
  if not queried_cell_size then
    queried_cell_size = true
    vim.tty.request("\27[16t", { timeout = 250 }, function(response)
      local height, width = response:match("^\27%[6;(%d+);(%d+)t$")
      if height and tonumber(height) > 0 and tonumber(width) > 0 then
        cell_ratio = tonumber(width) / tonumber(height)
        clean()
        for active_win, active_preview in pairs(placements) do
          if active_preview.png then
            place(active_win, active_preview)
          end
        end
        return true
      end
    end)
  end

  local preview = placements[win]
  if preview and preview.buf == buf and preview.path == path then
    if preview.png then
      place(win, preview)
    end
    return
  end
  if preview then
    remove(win)
  end

  preview = { buf = buf, path = path }
  placements[win] = preview
  local function display(png)
    clean()
    if placements[win] ~= preview then
      return
    end
    preview.job = nil
    if png then
      preview.width, preview.height = png_dimension(png, 17), png_dimension(png, 21)
      if preview.width > 0 and preview.height > 0 then
        api.nvim_buf_clear_namespace(buf, messages, 0, -1)
        preview.png = png
        place(win, preview)
        return
      end
    end
    show_message(buf, "Could not load the image for preview.")
  end

  if path:lower():sub(-4) == ".png" and vim.fn.getfsize(path) <= max_png_bytes then
    local png = read_png(path)
    if png and math.max(png_dimension(png, 17), png_dimension(png, 21)) <= max_side then
      display(png)
      return
    end
  end

  if vim.fn.has("mac") == 1 and vim.fn.executable("sips") == 1 then
    local target = vim.fn.tempname() .. ".png"
    -- Bound the payload sent over the terminal, including for large PNG files.
    local command = { "sips", "-s", "format", "png", "-Z", tostring(max_side), path, "--out", target }
    local on_exit = vim.schedule_wrap(function(result)
      local png = result.code == 0 and placements[win] == preview and read_png(target)
      vim.uv.fs_unlink(target)
      display(png)
    end)
    local ok, job = pcall(vim.system, command, { timeout = 3000 }, on_exit)
    if ok then
      preview.job = job
      return
    end
  end

  show_message(buf, "Could not load the image for preview.")
end

return {
  {
    "image-preview",
    virtual = true,
    lazy = false,
    config = function()
      local group = api.nvim_create_augroup("image-preview", { clear = true })
      api.nvim_create_autocmd("BufReadCmd", {
        group = group,
        pattern = vim.tbl_map(function(extension)
          local pattern = extension:gsub("%a", function(letter)
            return "[" .. letter .. letter:upper() .. "]"
          end)
          return "*." .. pattern
        end, extensions),
        callback = function(event)
          vim.bo[event.buf].swapfile = false
          vim.bo[event.buf].buftype = "nofile"
          vim.bo[event.buf].modifiable = false
          vim.b[event.buf].image_preview_path = api.nvim_buf_get_name(event.buf)
          clean(event.buf)
        end,
      })
      api.nvim_create_autocmd({ "BufWinLeave", "WinClosed" }, {
        group = group,
        callback = function()
          vim.schedule(clean)
        end,
      })
      api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "WinResized", "TabEnter" }, {
        group = group,
        callback = function()
          vim.schedule(function()
            clean()
            for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
              local buf = api.nvim_win_get_buf(win)
              local path = vim.b[buf].image_preview_path
              if path then
                render(path, buf, win)
              end
            end
          end)
        end,
      })
      -- Telescope swaps cached preview buffers without BufWinLeave.
      api.nvim_create_autocmd("User", {
        group = group,
        pattern = "TelescopePreviewerLoaded",
        callback = function()
          clean()
        end,
      })
      api.nvim_create_autocmd("BufWipeout", {
        group = group,
        callback = function(event)
          clean(event.buf)
        end,
      })
    end,
  },
  {
    "nvim-telescope/telescope.nvim",
    opts = {
      defaults = {
        buffer_previewer_maker = function(path, buf, opts)
          local is_image = vim.list_contains(extensions, vim.fn.fnamemodify(path, ":e"):lower())
          local stat = is_image and vim.uv.fs_stat(path)
          if not stat or stat.type ~= "file" then
            require("telescope.previewers").buffer_previewer_maker(path, buf, opts)
            return
          end

          -- Telescope attaches a new preview buffer on the next scheduled tick.
          vim.schedule(function()
            if not api.nvim_buf_is_valid(buf) then
              return
            end
            local win = (opts and opts.winid) or vim.fn.bufwinid(buf)
            vim.b[buf].image_preview_path = path
            render(path, buf, win)
          end)
        end,
      },
    },
  },
}

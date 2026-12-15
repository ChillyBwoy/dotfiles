local api = vim.api
local images = {
  "config.splash_art.wolf",
  "config.splash_art.jackal",
  "config.splash_art.kabosu",
  "config.splash_art.cat",
  "config.splash_art.safe_neko",
}

local function show()
  local win = api.nvim_get_current_win()
  local original = api.nvim_get_current_buf()
  if vim.b[original].startup_splash then
    return
  end

  local image = vim.fn.rand() % #images + 1
  local art = require(images[image])
  local pixels = art.pixels
  local namespace = api.nvim_create_namespace("startup_splash")
  local buf = api.nvim_create_buf(false, true)
  vim.b[buf].startup_splash = true
  -- NvimTree excludes nofile buffers from its file-opening targets.
  vim.bo[buf].buftype = "nowrite"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].modifiable = false
  vim.cmd.buffer({ args = { tostring(buf) }, mods = { hide = true } })

  local options = vim.wo[win][0]
  options.number = false
  options.relativenumber = false
  options.cursorline = false
  options.signcolumn = "no"
  options.statuscolumn = ""
  vim.opt_local.fillchars:append({ eob = " " })

  local source_width = #pixels[1]
  local source_height = #pixels
  local highlights = {}
  local function highlight(upper, lower)
    local pair = upper .. lower
    if not highlights[pair] then
      highlights[pair] = "StartupSplash_" .. image .. "_" .. pair
      api.nvim_set_hl(0, highlights[pair], {
        fg = art.palette[tonumber(upper, 16) + 1],
        bg = art.palette[tonumber(lower, 16) + 1],
      })
    end
    return highlights[pair]
  end

  local function render()
    local width = api.nvim_win_get_width(win)
    local height = api.nvim_win_get_height(win)
    local scale = math.min(1, (width - 2) / source_width, (height - 2) * 2 / source_height)
    local cols = math.floor(source_width * scale)
    local rows = math.floor(source_height * scale / 2)
    api.nvim_buf_clear_namespace(buf, namespace, 0, -1)
    if cols < 1 or rows < 1 then
      return
    end

    local top = math.floor((height - rows - 2) / 2)
    local left = math.floor((width - cols) / 2)
    vim.bo[buf].modifiable = true
    api.nvim_buf_set_lines(buf, 0, -1, false, vim.fn["repeat"]({ "" }, top + rows + 2))
    vim.bo[buf].modifiable = false

    for row = 0, rows - 1 do
      local upper = pixels[math.floor((row + 0.25) * source_height / rows) + 1]
      local lower = pixels[math.floor((row + 0.75) * source_height / rows) + 1]
      local chunks = {}
      for col = 1, cols do
        local x = math.floor((col - 0.5) * source_width / cols) + 1
        -- A half block stores two image pixels in one terminal cell.
        chunks[col] = { "▀", highlight(upper:sub(x, x), lower:sub(x, x)) }
      end
      api.nvim_buf_set_extmark(buf, namespace, top + row, 0, {
        virt_text = chunks,
        virt_text_win_col = left,
      })
    end

    local hint = "Neovim  ·  q to dismiss"
    if width >= vim.fn.strdisplaywidth(hint) then
      api.nvim_buf_set_extmark(buf, namespace, top + rows + 1, 0, {
        virt_text = { { hint, "Comment" } },
        virt_text_win_col = math.floor((width - vim.fn.strdisplaywidth(hint)) / 2),
      })
    end
  end

  local function dismiss()
    if api.nvim_buf_is_valid(original) then
      api.nvim_win_set_buf(win, original)
    else
      vim.cmd.enew()
    end
  end
  vim.keymap.set("n", "q", dismiss, { buffer = buf, desc = "Dismiss splash screen" })
  vim.keymap.set("n", "i", function()
    dismiss()
    vim.cmd.startinsert()
  end, { buffer = buf, desc = "Return to the editor in insert mode" })
  local resize = api.nvim_create_autocmd("VimResized", {
    callback = function()
      if api.nvim_win_is_valid(win) and api.nvim_win_get_buf(win) == buf then
        render()
      end
    end,
  })
  api.nvim_create_autocmd("BufWipeout", {
    buffer = buf,
    callback = function()
      api.nvim_del_autocmd(resize)
    end,
  })
  render()
end

api.nvim_create_user_command("Splash", show, { desc = "Show a random splash screen" })

-- NvimTree takes over the directory's buffer and renames its argument on startup.
local directory_start = vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1

api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    local buf = api.nvim_get_current_buf()
    if directory_start then
      if vim.bo[buf].filetype == "NvimTree" and #api.nvim_tabpage_list_wins(0) == 1 then
        vim.cmd("rightbelow vnew")
        require("nvim-tree.api").tree.resize()
        show()
      end
      return
    end

    if
      vim.fn.argc() == 0
      and not vim.tbl_contains(vim.v.argv, "-")
      and #api.nvim_list_wins() == 1
      and api.nvim_buf_get_name(buf) == ""
      and vim.bo[buf].buftype == ""
      and not vim.bo[buf].modified
      and api.nvim_buf_line_count(buf) == 1
      and vim.fn.getline(1) == ""
    then
      show()
    end
  end,
})

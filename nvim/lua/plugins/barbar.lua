return {
  "romgrk/barbar.nvim",
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  init = function()
    vim.g.barbar_auto_setup = false
  end,
  keys = function()
    local keys = {
      { "<A-,>", "<cmd>BufferPrevious<CR>", desc = "Prev buffer" },
      { "<A-.>", "<cmd>BufferNext<CR>", desc = "Next buffer" },
      { "<A-c>", "<cmd>BufferClose<CR>", desc = "Close buffer" },
    }
    for index = 1, 9 do
      keys[#keys + 1] = {
        "<A-" .. index .. ">",
        "<cmd>BufferGoto " .. index .. "<CR>",
        desc = "Go to buffer " .. index,
      }
    end
    return keys
  end,
  opts = {
    -- The alternate buffer can be NvimTree after opening a file from the sidebar.
    focus_on_close = "right",
  },
  -- Neovim 0.13 support landed after the v1.9.1 release.
  commit = "a4bef5b4fc1f064f2f673172252028eae18191c9",
}

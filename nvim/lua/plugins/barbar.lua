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
  opts = {},
  version = "^1.0.0",
}

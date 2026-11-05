return {
  "rebelot/kanagawa.nvim",
  lazy = false,
  priority = 1000,
  opts = {
    compile = false,
    transparent = true,
    theme = "wave",
  },
  config = function(_, opts)
    require("kanagawa").setup(opts)
    vim.cmd("colorscheme kanagawa-wave")
  end,
  build = function()
    vim.cmd("KanagawaCompile")
  end,
}

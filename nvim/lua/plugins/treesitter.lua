return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").install({
      "vim",
      "lua",
      "vimdoc",
      "html",
      "css",
      "elixir",
      "eex",
      "heex",
      "gleam",
      "typescript",
      "python",
      "markdown",
      "markdown_inline",
    })

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("treesitter_highlight", { clear = true }),
      pattern = { "elixir" },
      callback = function(event)
        vim.treesitter.start(event.buf)
      end,
      desc = "Enable Tree-sitter highlighting for Elixir",
    })
  end,
}

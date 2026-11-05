return {
  "nvim-tree/nvim-tree.lua",
  -- Load before VimEnter so opening a directory works with netrw disabled.
  lazy = false,
  keys = {
    { "<C-S-b>", "<cmd>NvimTreeToggle<CR>", desc = "nvim-tree toggle window" },
    { "<leader><tab>", "<cmd>NvimTreeFocus<CR>", desc = "nvim-tree focus window" },
  },
  opts = {
    sort = {
      sorter = "case_sensitive",
    },
    view = {
      width = 30,
    },
    renderer = {},
    filters = {
      git_ignored = false,
      dotfiles = false,
      custom = {
        "**/__pycache__",
        "**/.git",
        "^\\.DS_Store$",
      },
      exclude = {
        ".gitkeep",
        ".gitignore",
      },
    },
  },
}

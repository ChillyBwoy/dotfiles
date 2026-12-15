return {
  "CoreyKaylor/diffbandit.nvim",
  version = "0.5.0",
  cmd = { "DiffBandit", "DiffBanditGit", "DiffBanditGitMenu" },
  keys = {
    {
      "<leader>go",
      function()
        local _, err = require("diffbandit").git_panel()
        if err then
          vim.notify(err, vim.log.levels.WARN)
        end
      end,
      desc = "Open Git diff and file list",
    },
    {
      "<leader>gh",
      function()
        local path = vim.api.nvim_buf_get_name(0)
        if path == "" or vim.bo.buftype ~= "" then
          return
        end
        local _, err = require("diffbandit").git_log({ pathspecs = { path } })
        if err then
          vim.notify(err, vim.log.levels.WARN)
        end
      end,
      desc = "Git file history",
    },
    { "<leader>gq", "<cmd>DiffBanditClose<CR>", desc = "Close Git diff" },
  },
  opts = {},
}

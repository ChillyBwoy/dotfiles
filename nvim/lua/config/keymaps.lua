local set = vim.keymap.set

set({ "n", "i", "v" }, "<C-s>", "<cmd>w<CR>", { desc = "Save file" })
set({ "n", "i", "v" }, "<D-s>", "<cmd>w<CR>", { desc = "Save file with Cmd+S" })

set("n", "<A-j>", ":m .+1<CR>==", { desc = "Move line down" })
set("n", "<A-k>", ":m .-2<CR>==", { desc = "Move line up" })

set("n", "<leader>q", "<cmd>cclose<CR>", { desc = "Close quickfix window" })

set("n", "<leader>e", function()
  vim.diagnostic.open_float({ border = "single", focusable = true })
end, { desc = "Show diagnostic floating window" })

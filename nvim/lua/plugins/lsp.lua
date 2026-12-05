return {
  "neovim/nvim-lspconfig",
  dependencies = {
    "saghen/blink.cmp",
    { "mason-org/mason.nvim", opts = {} },
    "mason-org/mason-lspconfig.nvim",
  },
  opts = {
    servers = {
      cssls = {},
      elixirls = {},
      eslint = {},
      gleam = {},
      html = {},
      lua_ls = {
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
          },
        },
      },
      pyright = {},
      rust_analyzer = {},
      tailwindcss = {},
      ts_ls = {
        filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
        init_options = {
          plugins = {
            {
              name = "@vue/typescript-plugin",
              location = vim.fn.stdpath("data")
                .. "/mason/packages/vue-language-server/node_modules/@vue/language-server",
              languages = { "vue" },
              configNamespace = "typescript",
            },
          },
        },
      },
      vue_ls = {},
      zls = {},
    },
    mason = {
      -- Gleam provides its own language server via `gleam lsp`.
      ensure_installed = {
        "cssls",
        "elixirls",
        "eslint",
        "html",
        "lua_ls",
        "pyright",
        "rust_analyzer",
        "tailwindcss",
        "ts_ls",
        "vue_ls",
        "zls",
      },
      -- Enable only the servers configured above, including non-Mason servers.
      automatic_enable = false,
    },
  },
  config = function(_, opts)
    local group = vim.api.nvim_create_augroup("lsp_keymaps", { clear = true })
    vim.api.nvim_create_autocmd("LspAttach", {
      group = group,
      callback = function(event)
        local function map(lhs, rhs, desc)
          vim.keymap.set("n", lhs, rhs, { buffer = event.buf, desc = desc })
        end

        map("<leader>gd", vim.lsp.buf.definition, "LSP Go to Definition")
        map("<leader>gr", vim.lsp.buf.references, "LSP References")
        map("<leader>ca", vim.lsp.buf.code_action, "LSP code action")
        map("<leader>rn", vim.lsp.buf.rename, "LSP rename variable")
        map("K", function()
          vim.lsp.buf.hover({ border = "single", focusable = true })
        end, "LSP Hover Info")
      end,
      desc = "Set buffer-local LSP keymaps",
    })

    local eslint_on_attach = vim.lsp.config.eslint.on_attach
    opts.servers.eslint.on_attach = function(client, bufnr)
      if eslint_on_attach then
        eslint_on_attach(client, bufnr)
      end

      local eslint_group = vim.api.nvim_create_augroup("eslint_fix_on_save", { clear = false })
      vim.api.nvim_clear_autocmds({ group = eslint_group, buffer = bufnr })
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = eslint_group,
        buffer = bufnr,
        command = "LspEslintFixAll",
        desc = "Apply ESLint fixes before saving",
      })
    end

    for server, config in pairs(opts.servers) do
      config.capabilities = require("blink.cmp").get_lsp_capabilities(config.capabilities)
      vim.lsp.config(server, config)
    end

    require("mason-lspconfig").setup(opts.mason)
    vim.lsp.enable(vim.tbl_keys(opts.servers))
  end,
}

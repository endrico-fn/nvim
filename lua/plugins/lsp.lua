return {
  {
    "b0o/SchemaStore.nvim",
    lazy = true,
    version = false,
  },

  {
    "smjonas/inc-rename.nvim",
    cmd = "IncRename",
    opts = {},
  },

  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    keys = {
      { "<leader>cm", "<cmd>Mason<cr>", desc = "Mason package manager" },
    },
    opts = {
      ui = {
        backdrop = 100,
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    },
  },

  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = {
        "lua_ls",
        "clangd",
        "gopls",
        "basedpyright",
        "ty",
        "ruff",
        "vtsls",
        "biome",
        "oxlint",
        "emmet_language_server",
        "svelte",
        "astro",
        "tailwindcss",
        "html",
        "cssls",
        "css_variables",
        "eslint",
        "bashls",
        "dockerls",
        "docker_compose_language_service",
        "gh_actions_ls",
        "sqls",
        "prismals",
        "graphql",
        "marksman",
        "tombi",
        "yamlls",
        "jsonls",
      },
      -- Exclude rust_analyzer (managed by rustaceanvim) and stylua (formatting handled by conform).
      automatic_enable = {
        exclude = { "rust_analyzer", "stylua" },
      },
    },
  },

  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = {
        "prettierd",
        "oxfmt",
        "stylua",
        "selene",
        "clang-format",
        "shfmt",
        "shellcheck",
        "actionlint",
        "yamllint",
        "hadolint",
        "sqlfluff",
        "debugpy",
        "codelldb",
        "js-debug-adapter",
        "goimports",
        "gofumpt",
        "golangci-lint",
        "delve",
      },
      start_delay = 3000,
    },
    config = function(_, opts)
      local mti = require("mason-tool-installer")
      mti.setup(opts)
      -- Trigger manually because `VimEnter` has already fired when VeryLazy runs.
      mti.run_on_start()
    end,
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local capabilities = {
        workspace = {
          fileOperations = {
            didRename = true,
            willRename = true,
          },
        },
      }
      local ok, blink = pcall(require, "blink.cmp")
      if ok then
        capabilities = blink.get_lsp_capabilities(capabilities)
      end

      -- Native Neovim 0.11+ / 0.12+ global LSP config.
      -- Server-specific overrides live in ~/.config/nvim/lsp/<server>.lua.
      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      -- Register ~/.config/nvim/lsp/*.lua via vim.lsp.config() so user overrides
      -- always take highest precedence over plugin rtp lsp/*.lua definitions.
      for _, file in ipairs(vim.fn.glob(vim.fn.stdpath("config") .. "/lsp/*.lua", false, true)) do
        local name = vim.fn.fnamemodify(file, ":t:r")
        local cfg = dofile(file)
        if type(cfg) == "table" then
          vim.lsp.config(name, cfg)
        end
      end
    end,
  },
}

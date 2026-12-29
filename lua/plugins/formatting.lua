local web_formatters = { "biome", "oxfmt", "prettierd", "prettier", stop_after_first = true }

return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "x" },
        desc = "Format buffer or range",
      },
      {
        "<leader>cF",
        function()
          vim.g.disable_autoformat = not vim.g.disable_autoformat
          local state = vim.g.disable_autoformat and "disabled" or "enabled"
          vim.notify("Format on save " .. state, vim.log.levels.INFO, { title = "Conform" })
        end,
        desc = "Toggle format on save",
      },
    },
    ---@module "conform"
    opts = function()
      return {
        formatters_by_ft = {
          lua = { "stylua" },
          c = { "clang-format" },
          cpp = { "clang-format" },
          go = { "goimports", "gofumpt" },
          rust = { "rustfmt", lsp_format = "fallback" },
          python = { "ruff_organize_imports", "ruff_format" },
          javascript = web_formatters,
          javascriptreact = web_formatters,
          typescript = web_formatters,
          typescriptreact = web_formatters,
          svelte = web_formatters,
          astro = web_formatters,
          html = web_formatters,
          css = web_formatters,
          scss = web_formatters,
          json = web_formatters,
          jsonc = web_formatters,
          yaml = web_formatters,
          markdown = web_formatters,
          sh = { "shfmt" },
          bash = { "shfmt" },
          zsh = { "shfmt" },
          toml = { "tombi", lsp_format = "fallback" },
        },
        default_format_opts = {
          lsp_format = "fallback",
        },
        format_on_save = function(bufnr)
          if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
            return
          end
          local bufname = vim.api.nvim_buf_get_name(bufnr)
          if bufname:match("/node_modules/") or bufname:match("/target/") then
            return
          end
          return { timeout_ms = 3000, lsp_format = "fallback" }
        end,
        formatters = {
          biome = {
            require_cwd = true,
          },
          oxfmt = {
            require_cwd = true,
            -- Override default vite.config.{ts,js} matching to avoid false positives.
            cwd = require("conform.util").root_file({
              ".oxfmtrc.json",
              ".oxfmtrc.jsonc",
              "oxfmt.config.ts",
              "oxfmt.config.mts",
            }),
          },
          shfmt = {
            append_args = { "-i", "2" },
          },
        },
      }
    end,
    init = function()
      vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
    end,
  },

  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile", "BufWritePost" },
    config = function()
      local lint = require("lint")
      -- Python is linted by ruff LSP, JS/TS/React/Svelte/Astro by eslint/biome/oxlint LSP,
      -- and Rust by rust-analyzer (clippy) to avoid duplicate diagnostics.
      lint.linters_by_ft = {
        go = { "golangcilint" },
        lua = { "selene" },
        dockerfile = { "hadolint" },
        sql = { "sqlfluff" },
        sh = { "shellcheck" },
        bash = { "shellcheck" },
        yaml = { "yamllint" },
      }

      -- Only run linters that require project config files when that config exists,
      -- preventing false positives (e.g. ANSI SQL dialect or missing selene stdlib).
      local conditional_linters = {
        sqlfluff = { ".sqlfluff" },
        selene = { "selene.toml" },
      }

      local function safe_try_lint()
        local names = lint._resolve_linter_by_ft(vim.bo.filetype)
        names = vim.tbl_filter(function(name)
          local markers = conditional_linters[name]
          if markers and not vim.fs.root(0, markers) then
            return false
          end
          local linter = lint.linters[name]
          local cmd = linter and (type(linter.cmd) == "function" and linter.cmd() or linter.cmd) or name
          return cmd and vim.fn.executable(cmd) == 1
        end, names)
        if #names > 0 then
          lint.try_lint(names)
        end
      end

      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("nvim_cfg_lint", { clear = true }),
        callback = safe_try_lint,
      })
    end,
  },
}

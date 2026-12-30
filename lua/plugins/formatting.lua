local biome_formatters = { "biome-check", "oxfmt", "prettierd", "prettier", stop_after_first = true }
local prettier_formatters = { "prettierd", "prettier", stop_after_first = true }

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
          javascript = biome_formatters,
          javascriptreact = biome_formatters,
          typescript = biome_formatters,
          typescriptreact = biome_formatters,
          svelte = prettier_formatters,
          astro = prettier_formatters,
          html = prettier_formatters,
          css = biome_formatters,
          scss = prettier_formatters,
          json = biome_formatters,
          jsonc = biome_formatters,
          yaml = biome_formatters,
          markdown = prettier_formatters,
          graphql = biome_formatters,
          sql = { "sqlfluff" },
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
          return { timeout_ms = 3000 }
        end,
        formatters = {
          ["biome-check"] = {
            require_cwd = true,
          },
          sqlfluff = {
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
      -- Rust by rust-analyzer (clippy), and sh/bash by bashls (shellcheck) to avoid duplicates.
      lint.linters_by_ft = {
        go = { "golangcilint" },
        lua = { "selene" },
        dockerfile = { "hadolint" },
        sql = { "sqlfluff" },
        yaml = { "yamllint", "actionlint" },
      }

      local function is_workflow_file(bufnr)
        local parent = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
        return vim.endswith(parent, "/.github/workflows")
          or vim.endswith(parent, "/.forgejo/workflows")
          or vim.endswith(parent, "/.gitea/workflows")
      end

      -- Only run linters when their condition matches: either a project config marker exists
      -- (avoiding false positives) or a predicate function returns true.
      local conditional_linters = {
        sqlfluff = { ".sqlfluff" },
        selene = { "selene.toml" },
        actionlint = is_workflow_file,
        yamllint = function(bufnr)
          return not is_workflow_file(bufnr)
            or vim.fs.root(bufnr, { ".yamllint", ".yamllint.yml", ".yamllint.yaml" }) ~= nil
        end,
      }

      local function safe_try_lint()
        local bufnr = vim.api.nvim_get_current_buf()
        local names = lint._resolve_linter_by_ft(vim.bo[bufnr].filetype)
        names = vim.tbl_filter(function(name)
          local rule = conditional_linters[name]
          if type(rule) == "function" then
            if not rule(bufnr) then
              return false
            end
          elseif type(rule) == "table" and not vim.fs.root(bufnr, rule) then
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

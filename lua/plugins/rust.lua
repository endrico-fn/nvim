return {
  {
    "mrcjkb/rustaceanvim",
    version = "^9",
    lazy = false,
    init = function()
      vim.g.rustaceanvim = function()
        local dap_cfg
        local mason_codelldb = vim.fn.stdpath("data") .. "/mason/packages/codelldb/extension/"
        local codelldb_path = mason_codelldb .. "adapter/codelldb"
        local liblldb_ext = vim.fn.has("mac") == 1 and "dylib" or "so"
        local liblldb_path = mason_codelldb .. "lldb/lib/liblldb." .. liblldb_ext
        if vim.fn.executable(codelldb_path) == 1 and vim.uv.fs_stat(liblldb_path) then
          local ok, cfg = pcall(require, "rustaceanvim.config")
          if ok then
            dap_cfg = {
              adapter = cfg.get_codelldb_adapter(codelldb_path, liblldb_path),
            }
          end
        end

        return {
          tools = {
            float_win_config = {
              border = "single",
            },
          },
          server = {
            on_attach = function(_, bufnr)
              local function map(mode, lhs, rhs, desc)
                vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
              end
              map({ "n", "x" }, "<leader>ca", function()
                vim.cmd.RustLsp("codeAction")
              end, "Rust code action")
              map({ "n", "x" }, "gra", function()
                vim.cmd.RustLsp("codeAction")
              end, "Rust code action")
              map("n", "K", function()
                vim.cmd.RustLsp({ "hover", "actions" })
              end, "Rust hover actions")
              map("n", "<leader>ce", function()
                vim.cmd.RustLsp("explainError")
              end, "Rust explain error")
              map("n", "<leader>cD", function()
                vim.cmd.RustLsp({ "renderDiagnostic", "current" })
              end, "Rust render diagnostic")
              map("n", "<leader>ck", function()
                vim.cmd.RustLsp("relatedDiagnostics")
              end, "Rust related diagnostics")
              map("n", "<leader>cM", function()
                vim.cmd.RustLsp("parentModule")
              end, "Rust parent module")
              map("n", "<leader>cx", function()
                vim.cmd.RustLsp("expandMacro")
              end, "Rust expand macro")
              map("n", "<leader>co", function()
                vim.cmd.RustLsp("openCargo")
              end, "Open Cargo.toml")
              map("n", "<leader>cC", function()
                vim.cmd.RustLsp("openDocs")
              end, "Open docs.rs")
              map("n", "<leader>dr", function()
                vim.cmd.RustLsp("debuggables")
              end, "Rust debuggables")
              map("n", "<leader>cX", function()
                vim.cmd.RustLsp("runnables")
              end, "Rust runnables")
            end,
            default_settings = {
              ["rust-analyzer"] = {
                cargo = {
                  allFeatures = true,
                  loadOutDirsFromCheck = true,
                  targetDir = true,
                  buildScripts = {
                    enable = true,
                  },
                },
                inlayHints = {
                  maxLength = 25,
                },
                checkOnSave = true,
                check = {
                  command = "clippy",
                  extraArgs = { "--no-deps" },
                },
                procMacro = {
                  enable = true,
                },
                files = {
                  excludeDirs = {
                    ".direnv",
                    ".git",
                    ".github",
                    "node_modules",
                    "target",
                    "dist",
                  },
                },
              },
            },
          },
          dap = dap_cfg,
        }
      end
    end,
  },

  {
    "saecki/crates.nvim",
    tag = "stable",
    event = { "BufRead Cargo.toml" },
    opts = {
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
      popup = {
        border = "single",
      },
    },
    config = function(_, opts)
      local crates = require("crates")
      crates.setup(opts)

      local function attach_keymaps(buf)
        local function map(lhs, rhs, desc)
          vim.keymap.set("n", lhs, rhs, { buffer = buf, silent = true, desc = desc })
        end
        map("<leader>cp", crates.show_popup, "Crates popup")
        map("<leader>cv", crates.show_versions_popup, "Crates versions")
        map("<leader>ct", crates.show_features_popup, "Crates features")
        map("<leader>cu", crates.upgrade_crate, "Upgrade crate")
        map("<leader>cU", crates.upgrade_all_crates, "Upgrade all crates")
      end

      if vim.fn.expand("%:t") == "Cargo.toml" then
        attach_keymaps(vim.api.nvim_get_current_buf())
      end

      vim.api.nvim_create_autocmd("BufRead", {
        group = vim.api.nvim_create_augroup("nvim_cfg_crates_keymaps", { clear = true }),
        pattern = "Cargo.toml",
        callback = function(ev)
          attach_keymaps(ev.buf)
        end,
      })
    end,
  },
}

return {
  {
    "saghen/blink.cmp",
    version = "1.*",
    -- Load on VeryLazy instead of CmdlineEnter/InsertEnter to avoid the async
    -- setup race condition where the first `:` keypress misses cmdline events.
    event = "VeryLazy",
    dependencies = {
      "rafamadriz/friendly-snippets",
    },
    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      completion = {
        menu = {
          draw = {
            treesitter = { "lsp" },
            columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "kind" } },
            components = {
              kind_icon = {
                text = function(ctx)
                  local ok, mini_icons = pcall(require, "mini.icons")
                  if not ok then
                    return ctx.kind_icon .. ctx.icon_gap
                  end
                  if ctx.source_name == "Path" and ctx.item and ctx.item.data and ctx.item.data.type then
                    local t = ctx.item.data.type
                    local unknown = vim.tbl_contains({ "link", "socket", "fifo", "char", "block", "unknown" }, t)
                    local icon = mini_icons.get(unknown and "os" or t, unknown and "" or ctx.label)
                    if icon then
                      return icon .. ctx.icon_gap
                    end
                  end
                  local icon = mini_icons.get("lsp", ctx.kind)
                  return (icon or ctx.kind_icon) .. ctx.icon_gap
                end,
              },
            },
          },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
        },
      },
      signature = {
        enabled = true,
        window = {
          show_documentation = true,
        },
      },
      cmdline = {
        keymap = {
          preset = "cmdline",
          ["<Left>"] = false,
          ["<Right>"] = false,
        },
        completion = {
          list = {
            selection = {
              preselect = false,
            },
          },
          menu = {
            auto_show = function()
              return vim.fn.getcmdtype() == ":"
            end,
          },
        },
      },
      sources = {
        default = { "lazydev", "lsp", "path", "snippets", "buffer" },
        per_filetype = {
          sql = { "dadbod", inherit_defaults = true },
          mysql = { "dadbod", inherit_defaults = true },
          plsql = { "dadbod", inherit_defaults = true },
        },
        providers = {
          snippets = {
            opts = {
              extended_filetypes = {
                typescript = { "javascript", "tsdoc" },
                typescriptreact = { "typescript", "javascript", "javascriptreact", "html" },
                astro = { "html", "css", "typescript", "javascript" },
                svelte = { "html", "css", "typescript", "javascript" },
              },
            },
          },
          lazydev = {
            name = "LazyDev",
            module = "lazydev.integrations.blink",
            score_offset = 100,
          },
          dadbod = {
            name = "Dadbod",
            module = "vim_dadbod_completion.blink",
          },
        },
      },
    },
    opts_extend = { "sources.default" },
  },

  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim", words = { "Snacks" } },
      },
    },
  },
}

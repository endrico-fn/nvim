-- Only pre-install injected parsers that never trigger their own FileType event.
-- Regular language parsers auto-install on demand when a matching file is opened.
local injected_parsers = {
  "regex",
  "luadoc",
  "jsdoc",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})

      -- Highlight .env* files with bash syntax without triggering shellcheck/bashls.
      vim.treesitter.language.register("bash", "dotenv")

      local has_cli = vim.fn.executable("tree-sitter") == 1
      if not has_cli then
        vim.notify_once(
          "tree-sitter CLI (>= 0.26.1) is not installed; automatic parser installation is paused. Install `tree-sitter-cli` via your OS package manager.",
          vim.log.levels.WARN,
          { title = "nvim-treesitter" }
        )
      else
        local installed = ts.get_installed()
        local missing = vim.tbl_filter(function(lang)
          return not vim.list_contains(installed, lang)
        end, injected_parsers)
        if #missing > 0 then
          ts.install(missing)
        end
      end

      -- Emulate auto_install on nvim-treesitter `main` branch + enable native
      -- highlighting, folding, and treesitter indentation per buffer.
      local requested = {}
      local function attach_ts(buf, lang)
        if not vim.api.nvim_buf_is_valid(buf) then
          return false
        end
        local ok = pcall(vim.treesitter.start, buf, lang)
        if not ok then
          return false
        end
        vim.api.nvim_buf_call(buf, function()
          vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          vim.wo[0][0].foldmethod = "expr"
        end)
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        return true
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("nvim_cfg_treesitter", { clear = true }),
        callback = function(ev)
          local ft = ev.match
          local lang = vim.treesitter.language.get_lang(ft) or ft
          if attach_ts(ev.buf, lang) then
            return
          end

          if not has_cli or requested[lang] then
            return
          end

          local available = ts.get_available()
          if not vim.list_contains(available, lang) then
            return
          end

          requested[lang] = true
          local ok, task = pcall(ts.install, { lang })
          if ok and type(task) == "table" and type(task.await) == "function" then
            pcall(function()
              task:await(vim.schedule_wrap(function()
                attach_ts(ev.buf, lang)
              end))
            end)
          end
        end,
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    init = function()
      vim.g.no_plugin_maps = true
    end,
    config = function()
      require("nvim-treesitter-textobjects").setup({
        move = {
          set_jumps = true,
        },
      })

      local move = require("nvim-treesitter-textobjects.move")
      local swap = require("nvim-treesitter-textobjects.swap")

      local move_maps = {
        { "]f", move.goto_next_start, "@function.outer", "Next function start" },
        { "[f", move.goto_previous_start, "@function.outer", "Prev function start" },
        { "]F", move.goto_next_end, "@function.outer", "Next function end" },
        { "[F", move.goto_previous_end, "@function.outer", "Prev function end" },
        { "]c", move.goto_next_start, "@class.outer", "Next class start" },
        { "[c", move.goto_previous_start, "@class.outer", "Prev class start" },
        { "]a", move.goto_next_start, "@parameter.inner", "Next argument start" },
        { "[a", move.goto_previous_start, "@parameter.inner", "Prev argument start" },
      }
      for _, m in ipairs(move_maps) do
        vim.keymap.set({ "n", "x", "o" }, m[1], function()
          if vim.wo.diff and (m[1] == "]c" or m[1] == "[c") then
            vim.cmd.normal({ m[1], bang = true })
            return
          end
          m[2](m[3], "textobjects")
        end, { desc = m[4] })
      end

      vim.keymap.set("n", "<leader>c>", function()
        swap.swap_next("@parameter.inner")
      end, { desc = "Swap next parameter" })
      vim.keymap.set("n", "<leader>c<", function()
        swap.swap_previous("@parameter.inner")
      end, { desc = "Swap prev parameter" })
    end,
  },

  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
  },
}

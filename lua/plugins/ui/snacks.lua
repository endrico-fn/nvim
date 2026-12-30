return {
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
      bigfile = { enabled = true },
      bufdelete = { enabled = true },
      dashboard = {
        enabled = true,
        preset = {
          header = [[
███╗   ██╗ ███████╗  ██████╗  ██╗   ██╗ ██╗ ███╗   ███╗
████╗  ██║ ██╔════╝ ██╔═══██╗ ██║   ██║ ██║ ████╗ ████║
██╔██╗ ██║ █████╗   ██║   ██║ ██║   ██║ ██║ ██╔████╔██║
██║╚██╗██║ ██╔══╝   ██║   ██║ ╚██╗ ██╔╝ ██║ ██║╚██╔╝██║
██║ ╚████║ ███████╗ ╚██████╔╝  ╚████╔╝  ██║ ██║ ╚═╝ ██║
╚═╝  ╚═══╝ ╚══════╝  ╚═════╝    ╚═══╝   ╚═╝ ╚═╝     ╚═╝]],
          keys = {
            { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
            { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
            { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
            { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
            {
              icon = " ",
              key = "c",
              desc = "Config",
              action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
            },
            { icon = " ", key = "s", desc = "Restore Session", section = "session" },
            { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy", enabled = package.loaded.lazy ~= nil },
            { icon = " ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          { section = "header" },
          { section = "keys", gap = 1, padding = 1 },
          { section = "startup" },
        },
      },
      dim = { enabled = true },
      explorer = { enabled = true },
      gh = { enabled = true },
      gitbrowse = { enabled = true },
      image = { enabled = vim.env.KITTY_WINDOW_ID ~= nil },
      indent = {
        enabled = true,
        animate = { enabled = false },
        scope = { only_current = true },
      },
      input = { enabled = true },
      lazygit = { enabled = true },
      notifier = {
        enabled = true,
        style = "compact",
      },
      picker = {
        enabled = true,
        prompt = "   ",
        layouts = {
          default = {
            layout = {
              backdrop = false,
              border = "none",
              box = "horizontal",
              width = 0.88,
              min_width = 110,
              height = 0.84,
              {
                box = "vertical",
                border = "single",
                title = " {title} {live} {flags} ",
                title_pos = "left",
                { win = "input", height = 1, border = "bottom" },
                { win = "list", border = "none" },
              },
              {
                win = "preview",
                title = " {preview} ",
                title_pos = "left",
                border = "single",
                width = 0.52,
              },
            },
          },
        },
        win = {
          input = {
            keys = {
              ["<C-t>"] = { "trouble_open", mode = { "n", "i" } },
              ["<A-s>"] = { "flash", mode = { "n", "i" } },
              ["s"] = { "flash" },
              ["<A-r>"] = { "grug_far", mode = { "n", "i" } },
              ["<C-d>"] = { "preview_scroll_down", mode = { "n", "i" } },
              ["<C-u>"] = { "preview_scroll_up", mode = { "n", "i" } },
            },
          },
        },
        actions = {
          trouble_open = function(picker)
            require("trouble.sources.snacks").open(picker, { type = "smart" })
          end,
          flash = function(picker)
            require("flash").jump({
              pattern = "^",
              label = { after = { 0, 0 } },
              search = {
                mode = "search",
                exclude = {
                  function(win)
                    return vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= "snacks_picker_list"
                  end,
                },
              },
              action = function(match)
                local idx = picker.list:row2idx(match.pos[1])
                picker.list:_move(idx, true, true)
              end,
            })
          end,
          grug_far = function(picker)
            local query = picker.input:get()
            picker:close()
            require("grug-far").open({
              transient = true,
              prefills = { search = query },
            })
          end,
        },
        sources = {
          files = { hidden = true },
          grep = { hidden = true },
          explorer = {
            hidden = true,
            actions = {
              explorer_gitbrowse = function(picker, item)
                require("utils.editor").explorer_gitbrowse(picker, item)
              end,
            },
            win = {
              list = {
                keys = {
                  ["G"] = "explorer_gitbrowse",
                },
              },
            },
          },
        },
      },
      quickfile = { enabled = true },
      scope = { enabled = true },
      scratch = { enabled = true },
      statuscolumn = {
        enabled = true,
        folds = { open = true, git_hl = true },
      },
      terminal = { enabled = true },
      words = { enabled = true },
      zen = { enabled = true },
      styles = {
        float = { backdrop = false },
        lazygit = { backdrop = false, border = "single" },
        terminal = { backdrop = false, border = "single" },
        blame_line = { backdrop = false, border = "single" },
      },
    },
    keys = {
      -- Top Pickers & Explorer
      {
        "<leader><space>",
        function()
          Snacks.picker.smart()
        end,
        desc = "Smart find files",
      },
      {
        "<leader>/",
        function()
          Snacks.picker.grep()
        end,
        desc = "Live grep",
      },
      {
        "<leader>,",
        function()
          Snacks.picker.buffers({
            confirm = require("utils.editor").smart_buffer_jump,
          })
        end,
        desc = "Buffers (smart jump)",
      },
      {
        "<leader>:",
        function()
          Snacks.picker.command_history()
        end,
        desc = "Command history",
      },
      {
        "<leader>e",
        function()
          require("utils.editor").toggle_explorer("float")
        end,
        desc = "File explorer (float)",
      },
      {
        "<leader>E",
        function()
          require("utils.editor").toggle_explorer("sidebar")
        end,
        desc = "File explorer (sidebar)",
      },
      {
        "<leader>.",
        function()
          Snacks.scratch()
        end,
        desc = "Toggle scratch buffer",
      },
      {
        "<leader>S",
        function()
          Snacks.scratch.select()
        end,
        desc = "Select scratch buffer",
      },

      -- Files & Projects
      {
        "<leader>ff",
        function()
          Snacks.picker.files()
        end,
        desc = "Find files",
      },
      {
        "<leader>fg",
        function()
          Snacks.picker.git_files()
        end,
        desc = "Git files",
      },
      {
        "<leader>fr",
        function()
          Snacks.picker.recent()
        end,
        desc = "Recent files",
      },
      {
        "<leader>fc",
        function()
          Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
        end,
        desc = "Config files",
      },
      {
        "<leader>fp",
        function()
          Snacks.picker.projects()
        end,
        desc = "Projects",
      },

      -- Code & LSP utilities
      {
        "<leader>cR",
        function()
          Snacks.rename.rename_file()
        end,
        desc = "Rename file (LSP)",
      },
      {
        "<leader>cl",
        function()
          Snacks.picker.lsp_config()
        end,
        desc = "LSP config (Picker)",
      },

      -- Search
      {
        "<leader>sw",
        function()
          Snacks.picker.grep_word()
        end,
        mode = { "n", "x" },
        desc = "Word or selection",
      },
      {
        "<leader>sb",
        function()
          Snacks.picker.lines()
        end,
        desc = "Buffer lines",
      },
      {
        "<leader>sk",
        function()
          Snacks.picker.keymaps()
        end,
        desc = "Keymaps",
      },
      {
        "<leader>sh",
        function()
          Snacks.picker.help()
        end,
        desc = "Help pages",
      },
      {
        "<leader>sd",
        function()
          Snacks.picker.diagnostics()
        end,
        desc = "Diagnostics (workspace)",
      },
      {
        "<leader>sD",
        function()
          Snacks.picker.diagnostics_buffer()
        end,
        desc = "Diagnostics (buffer)",
      },
      {
        "<leader>ss",
        function()
          Snacks.picker.lsp_symbols()
        end,
        desc = "Symbols (document)",
      },
      {
        "<leader>sS",
        function()
          Snacks.picker.lsp_workspace_symbols()
        end,
        desc = "Symbols (workspace)",
      },
      {
        "<leader>sR",
        function()
          Snacks.picker.resume()
        end,
        desc = "Resume picker",
      },
      {
        "<leader>sn",
        function()
          Snacks.notifier.show_history()
        end,
        desc = "Notifications",
      },
      {
        "<leader>su",
        function()
          Snacks.picker.undo()
        end,
        desc = "Undo history",
      },
      {
        '<leader>s"',
        function()
          Snacks.picker.registers()
        end,
        desc = "Registers",
      },
      {
        "<leader>sj",
        function()
          Snacks.picker.jumps()
        end,
        desc = "Jumps",
      },
      {
        "<leader>sm",
        function()
          Snacks.picker.marks()
        end,
        desc = "Marks",
      },

      -- Word / LSP reference jumps (Normal-only so terminal `[[` / `]]` work normally)
      {
        "]]",
        function()
          Snacks.words.jump(vim.v.count1)
        end,
        mode = "n",
        desc = "Next reference",
      },
      {
        "[[",
        function()
          Snacks.words.jump(-vim.v.count1)
        end,
        mode = "n",
        desc = "Prev reference",
      },

      -- Buffers & UI
      {
        "<leader>bd",
        function()
          Snacks.bufdelete()
        end,
        desc = "Delete buffer",
      },
      {
        "<leader>bD",
        function()
          Snacks.bufdelete({ force = true })
        end,
        desc = "Force delete buffer",
      },
      {
        "<leader>bo",
        function()
          Snacks.bufdelete.other()
        end,
        desc = "Delete others",
      },
      {
        "<leader>un",
        function()
          Snacks.notifier.hide()
        end,
        desc = "Dismiss notifications",
      },
      {
        "<leader>uz",
        function()
          Snacks.zen()
        end,
        desc = "Toggle zen mode",
      },

      -- Terminal & Windows
      {
        "<C-/>",
        function()
          Snacks.terminal()
        end,
        mode = { "n", "t" },
        desc = "Toggle terminal",
      },
      {
        "<C-_>",
        function()
          Snacks.terminal()
        end,
        mode = { "n", "t" },
        desc = "Toggle terminal",
      },
      {
        "<leader>wt",
        function()
          Snacks.terminal(nil, { win = { position = "float" } })
        end,
        desc = "Floating terminal",
      },
      {
        "<leader>wT",
        function()
          Snacks.terminal(nil, { win = { position = "bottom", height = 0.3 } })
        end,
        desc = "Split terminal (bottom)",
      },
      {
        "<leader>wV",
        function()
          Snacks.terminal(nil, { win = { position = "right", width = 0.4 } })
        end,
        desc = "Split terminal (right)",
      },
      {
        "<leader>wm",
        function()
          Snacks.zen.zoom()
        end,
        desc = "Zoom window",
      },

      -- Git & GitHub CLI (requires `gh` authenticated)
      {
        "<leader>gg",
        function()
          Snacks.lazygit()
        end,
        desc = "LazyGit",
      },
      {
        "<leader>gl",
        function()
          Snacks.picker.git_log()
        end,
        desc = "Log (repo)",
      },
      {
        "<leader>gf",
        function()
          Snacks.picker.git_log_file()
        end,
        desc = "Log (file)",
      },
      {
        "<leader>gb",
        function()
          Snacks.picker.git_branches()
        end,
        desc = "Branches",
      },
      {
        "<leader>gB",
        function()
          Snacks.gitbrowse()
        end,
        mode = { "n", "x" },
        desc = "Open in browser",
      },
      {
        "<leader>gs",
        function()
          Snacks.picker.git_status()
        end,
        desc = "Status",
      },
      {
        "<leader>gc",
        function()
          Snacks.picker.git_diff()
        end,
        desc = "Diff hunks (Picker)",
      },
      {
        "<leader>gi",
        function()
          Snacks.picker.gh_issue()
        end,
        desc = "GitHub issues (open)",
      },
      {
        "<leader>gI",
        function()
          Snacks.picker.gh_issue({ state = "all" })
        end,
        desc = "GitHub issues (all)",
      },
      {
        "<leader>gp",
        function()
          Snacks.picker.gh_pr()
        end,
        desc = "GitHub PRs (open)",
      },
      {
        "<leader>gP",
        function()
          Snacks.picker.gh_pr({ state = "all" })
        end,
        desc = "GitHub PRs (all)",
      },
      {
        "<leader>ga",
        function()
          Snacks.picker.gh_actions()
        end,
        desc = "GitHub PR actions",
      },
      {
        "<leader>gD",
        function()
          local pr = require("snacks.gh.api").current_pr()
          if pr and pr.number then
            Snacks.picker.gh_diff({ pr = pr.number })
          else
            Snacks.notify.warn("No active PR for current branch. Open a PR with <leader>gp first.", {
              title = "GitHub Diff",
            })
          end
        end,
        desc = "GitHub PR diff (current branch)",
      },
      {
        "<leader>gN",
        function()
          Snacks.terminal("gh pr create")
        end,
        desc = "GitHub create PR",
      },
      {
        "<leader>gC",
        function()
          Snacks.terminal("gh run list")
        end,
        desc = "GitHub CI runs",
      },
    },
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        callback = function()
          Snacks.toggle.option("wrap", { name = "wrap" }):map("<leader>uw")
          Snacks.toggle.option("spell", { name = "spelling" }):map("<leader>us")
          Snacks.toggle.line_number({ name = "line numbers" }):map("<leader>ul")
          Snacks.toggle.option("relativenumber", { name = "relative number" }):map("<leader>uL")
          Snacks.toggle.diagnostics({ name = "diagnostics" }):map("<leader>ud")
          Snacks.toggle.inlay_hints({ name = "inlay hints" }):map("<leader>uh")
          Snacks.toggle.dim({ name = "dimming" }):map("<leader>um")
        end,
      })
    end,
  },

  {
    "nvim-mini/mini.icons",
    lazy = true,
    opts = {},
    init = function()
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },
}

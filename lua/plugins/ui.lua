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
███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝]],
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
          { section = "recent_files", limit = 5, padding = 1 },
          { section = "projects", limit = 4, padding = 1 },
          { section = "startup" },
        },
      },
      dim = { enabled = true },
      explorer = {
        enabled = true,
        replace_netrw = true,
      },
      gh = { enabled = true },
      gitbrowse = { enabled = true },
      indent = {
        enabled = true,
        animate = { enabled = false },
        scope = { only_current = true },
      },
      input = { enabled = true },
      lazygit = { enabled = true },
      notifier = {
        enabled = true,
        timeout = 3000,
        style = "compact",
      },
      picker = {
        enabled = true,
        ui_select = true,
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
            auto_close = false,
            layout = {
              preset = "sidebar",
              preview = false,
            },
            actions = {
              explorer_gitbrowse = function(_, item)
                if not item or not item.file then
                  return
                end
                local path = vim.fs.normalize(item.file)
                local is_dir = (vim.uv.fs_stat(path) or {}).type == "directory"
                local cwd = is_dir and path or vim.fn.fnamemodify(path, ":h")
                local root = Snacks.git.get_root(cwd)
                if not root then
                  Snacks.notify.warn("Not inside a Git repository", { title = "Git Browse" })
                  return
                end
                local rel = path:sub(#root + 2)
                local branch = vim.trim(vim.fn.system({ "git", "-C", root, "rev-parse", "--abbrev-ref", "HEAD" }))
                local remote_raw = vim.trim(vim.fn.system({ "git", "-C", root, "remote", "get-url", "origin" }))
                if vim.v.shell_error ~= 0 or remote_raw == "" then
                  local remotes =
                    vim.split(vim.trim(vim.fn.system({ "git", "-C", root, "remote" })), "\n", { trimempty = true })
                  if remotes[1] then
                    remote_raw = vim.trim(vim.fn.system({ "git", "-C", root, "remote", "get-url", remotes[1] }))
                  end
                end
                if remote_raw == "" then
                  Snacks.notify.error("No git remote found", { title = "Git Browse" })
                  return
                end
                local repo = Snacks.gitbrowse.get_repo(remote_raw)
                local url = rel == "" and (repo .. "/tree/" .. branch)
                  or is_dir and (repo .. "/tree/" .. branch .. "/" .. rel)
                  or (repo .. "/blob/" .. branch .. "/" .. rel)
                Snacks.notify(("Opening %s"):format(url), { title = "Git Browse" })
                vim.ui.open(url)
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
            confirm = function(picker, item)
              picker:close()
              if not item then
                return
              end
              vim.schedule(function()
                for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
                  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
                    if vim.api.nvim_win_get_buf(win) == item.buf then
                      vim.api.nvim_set_current_tabpage(tab)
                      vim.api.nvim_set_current_win(win)
                      return
                    end
                  end
                end
                vim.api.nvim_set_current_buf(item.buf)
              end)
            end,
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
          local existing = Snacks.picker.get({ source = "explorer" })
          local was_float = false
          for _, p in ipairs(existing) do
            if p.opts and p.opts.auto_close then
              was_float = true
            end
            p:close()
          end
          if not was_float then
            Snacks.explorer({
              auto_close = true,
              jump = { close = true },
              layout = {
                preset = "default",
                preview = true,
              },
            })
          end
        end,
        desc = "File explorer (float)",
      },
      {
        "<leader>E",
        function()
          local existing = Snacks.picker.get({ source = "explorer" })
          local was_sidebar = false
          for _, p in ipairs(existing) do
            if not (p.opts and p.opts.auto_close) then
              was_sidebar = true
            end
            p:close()
          end
          if not was_sidebar then
            Snacks.explorer({
              auto_close = false,
              jump = { close = false },
              layout = {
                preset = "sidebar",
                preview = false,
              },
            })
          end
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

      -- Terminal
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
          Snacks.terminal()
        end,
        desc = "Floating terminal",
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
        desc = "Issues (open)",
      },
      {
        "<leader>gI",
        function()
          Snacks.picker.gh_issue({ state = "all" })
        end,
        desc = "Issues (all)",
      },
      {
        "<leader>gp",
        function()
          Snacks.picker.gh_pr()
        end,
        desc = "PRs (open)",
      },
      {
        "<leader>gP",
        function()
          Snacks.picker.gh_pr({ state = "all" })
        end,
        desc = "PRs (all)",
      },
      {
        "<leader>ga",
        function()
          Snacks.picker.gh_actions()
        end,
        desc = "PR actions",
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
        desc = "PR diff (current branch)",
      },
      {
        "<leader>gN",
        function()
          Snacks.terminal("gh pr create")
        end,
        desc = "Create PR (gh)",
      },
      {
        "<leader>gC",
        function()
          Snacks.terminal("gh run list")
        end,
        desc = "CI runs (gh)",
      },
    },
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        callback = function()
          Snacks.toggle.option("wrap", { name = "wrap" }):map("<leader>uw")
          Snacks.toggle.option("spell", { name = "spelling" }):map("<leader>us")
          Snacks.toggle.line_number():map("<leader>ul")
          Snacks.toggle.option("relativenumber", { name = "relative number" }):map("<leader>uL")
          Snacks.toggle.diagnostics():map("<leader>ud")
          Snacks.toggle.inlay_hints():map("<leader>uh")
          Snacks.toggle.dim():map("<leader>um")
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

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = function()
      local ok, colors_mod = pcall(require, "theme.cryptnight.colors")
      local c = ok and colors_mod.get_colors({ style = "neutral" }) or nil

      local lualine_ok, lualine_theme = pcall(require, "theme.cryptnight.lualine")
      local theme = lualine_ok and lualine_theme.get("neutral") or "auto"

      local function lsp_clients()
        local clients = vim.lsp.get_clients({ bufnr = 0 })
        if #clients == 0 then
          return ""
        end
        local names = {}
        for _, client in ipairs(clients) do
          table.insert(names, client.name)
        end
        return " " .. table.concat(names, ",")
      end

      local function macro_recording()
        local reg = vim.fn.reg_recording()
        if reg == "" then
          return ""
        end
        return "󰑋 @" .. reg
      end

      local function dap_status()
        local dap_ok, dap = pcall(require, "dap")
        if not dap_ok then
          return ""
        end
        local status = dap.status()
        return status ~= "" and (" " .. status) or ""
      end

      local function format_disabled()
        if vim.g.disable_autoformat or vim.b.disable_autoformat then
          return "󰉥 fmt:off"
        end
        return ""
      end

      local function indent_indicator()
        local sw = vim.bo.shiftwidth == 0 and vim.bo.tabstop or vim.bo.shiftwidth
        return vim.bo.expandtab and (sw .. "sp") or (sw .. "tab")
      end

      local function buffer_count()
        local count = #vim.fn.getbufinfo({ buflisted = 1 })
        return count > 1 and ("󰓩 " .. count) or ""
      end

      return {
        options = {
          theme = theme,
          globalstatus = true,
          component_separators = "",
          section_separators = "",
          disabled_filetypes = {
            statusline = { "snacks_dashboard" },
          },
          refresh = {
            events = {
              "WinEnter",
              "BufEnter",
              "BufWritePost",
              "SessionLoadPost",
              "FileChangedShellPost",
              "VimResized",
              "Filetype",
              "CursorMoved",
              "CursorMovedI",
              "ModeChanged",
              "RecordingEnter",
              "RecordingLeave",
            },
          },
        },
        sections = {
          lualine_a = {
            {
              "mode",
              fmt = function(s)
                return "▎ " .. s
              end,
              padding = { left = 0, right = 1 },
            },
          },
          lualine_b = {
            {
              "branch",
              icon = "",
              color = c and { fg = c.fg_dark } or nil,
            },
            {
              "diff",
              colored = true,
              symbols = { added = "+", modified = "~", removed = "-" },
            },
          },
          lualine_c = {
            { "filetype", icon_only = true, padding = { left = 1, right = 0 } },
            {
              "filename",
              path = 1,
              symbols = { modified = " ●", readonly = " 󰌾", unnamed = "[No Name]" },
              color = c and { fg = c.fg } or nil,
            },
          },
          lualine_x = {
            { "searchcount", color = c and { fg = c.yellow } or nil },
            { macro_recording, color = c and { fg = c.red, gui = "bold" } or "DiagnosticError" },
            { dap_status, color = c and { fg = c.orange } or "Debug" },
            { format_disabled, color = c and { fg = c.yellow } or "DiagnosticWarn" },
            {
              "diagnostics",
              symbols = { error = " ", warn = " ", info = " ", hint = " " },
            },
            { lsp_clients, color = c and { fg = c.comment } or nil },
            { indent_indicator, color = c and { fg = c.comment } or nil },
            { buffer_count, color = c and { fg = c.comment } or nil },
          },
          lualine_y = {
            { "progress", color = c and { fg = c.comment } or nil },
          },
          lualine_z = {
            {
              "location",
              color = c and { fg = c.fg_dark } or nil,
              padding = { left = 0, right = 1 },
            },
          },
        },
      }
    end,
  },

  {
    "Bekaboo/dropbar.nvim",
    event = { "BufReadPost", "BufNewFile" },
    keys = {
      {
        "<leader>wb",
        function()
          require("dropbar.api").pick()
        end,
        desc = "Pick breadcrumb",
      },
    },
    opts = function()
      local default_enable = require("dropbar.configs").opts.bar.enable
      return {
        bar = {
          enable = function(buf, win, info)
            if vim.bo[buf].buftype == "terminal" then
              return false
            end
            return default_enable(buf, win, info)
          end,
        },
      }
    end,
  },

  {
    "catgoose/nvim-colorizer.lua",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      filetypes = { "*" },
      options = {
        parsers = {
          css = true,
          css_fn = true,
          names = { enable = false },
          hex = { rrggbbaa = true },
          css_var = {
            enable = true,
            parsers = { css = true },
          },
          tailwind = {
            enable = true,
            lsp = {
              enable = false,
              disable_document_color = false,
            },
          },
        },
        display = {
          mode = "background",
          disable_document_color = false,
        },
      },
    },
  },

  {
    "uga-rosa/ccc.nvim",
    cmd = { "CccPick", "CccConvert" },
    keys = {
      { "<leader>cP", "<cmd>CccPick<cr>", desc = "Color picker" },
      { "<leader>cT", "<cmd>CccConvert<cr>", desc = "Convert color format" },
    },
    opts = {
      alpha_show = "auto",
      win_opts = {
        border = "single",
      },
    },
  },
}

return {
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = function()
      local ok, colors_mod = pcall(require, "theme.cryptnight.colors")
      local c = ok and colors_mod.get_colors({ style = "neutral" }) or nil

      local lualine_ok, lualine_theme = pcall(require, "theme.cryptnight.lualine")
      local theme = lualine_ok and function()
        return lualine_theme.get("neutral")
      end or "auto"
      local lazy_ok, lazy_status = pcall(require, "lazy.status")

      -- O(1) cached listed-buffer counter (avoids calling vim.fn.getbufinfo on CursorMoved)
      local listed_buffers = 0
      local function recount_buffers()
        local count = 0
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.bo[buf].buflisted then
            count = count + 1
          end
        end
        listed_buffers = count
      end
      recount_buffers()

      local bufcount_group = vim.api.nvim_create_augroup("nvim_cfg_lualine_bufcount", { clear = true })
      vim.api.nvim_create_autocmd({ "BufAdd", "BufDelete", "BufWipeout" }, {
        group = bufcount_group,
        callback = recount_buffers,
      })
      vim.api.nvim_create_autocmd("OptionSet", {
        group = bufcount_group,
        pattern = "buflisted",
        callback = recount_buffers,
      })

      -- Refresh statusline on macro recording changes without rewriting lualine's default refresh.events
      local recording_group = vim.api.nvim_create_augroup("nvim_cfg_lualine_recording", { clear = true })
      vim.api.nvim_create_autocmd("RecordingEnter", {
        group = recording_group,
        callback = function()
          require("lualine").refresh({ place = { "statusline" } })
        end,
      })
      vim.api.nvim_create_autocmd("RecordingLeave", {
        group = recording_group,
        callback = function()
          vim.schedule(function()
            require("lualine").refresh({ place = { "statusline" } })
          end)
        end,
      })

      local function macro_recording()
        local reg = vim.fn.reg_recording()
        if reg == "" then
          return ""
        end
        return "󰑋 @" .. reg
      end

      local function dap_status()
        if not package.loaded["dap"] then
          return ""
        end
        local status = require("dap").status()
        return status ~= "" and (" " .. status) or ""
      end

      local function overseer_running()
        if not package.loaded["overseer"] then
          return ""
        end
        local ok_tl, task_list = pcall(require, "overseer.task_list")
        local ok_const, constants = pcall(require, "overseer.constants")
        if not (ok_tl and ok_const) then
          return ""
        end
        local ok_tasks, tasks = pcall(task_list.list_tasks, { status = constants.STATUS.RUNNING })
        if ok_tasks and type(tasks) == "table" and #tasks > 0 then
          return "󰑮 " .. #tasks
        end
        return ""
      end

      local function python_venv()
        local venv
        if package.loaded["venv-selector"] then
          local ok_vs, vs = pcall(require, "venv-selector")
          if ok_vs and type(vs.venv) == "function" then
            venv = vs.venv()
          end
        end
        if not venv or venv == "" then
          venv = vim.env.VIRTUAL_ENV
        end
        if not venv or venv == "" then
          return ""
        end
        return "󰈺 " .. vim.fn.fnamemodify(venv, ":t")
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
        return listed_buffers > 1 and ("󰓩 " .. listed_buffers) or ""
      end

      return {
        options = {
          theme = theme,
          component_separators = "",
          section_separators = "",
          disabled_filetypes = {
            statusline = { "snacks_dashboard" },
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
              cond = function()
                return vim.o.columns > 80
              end,
              fmt = function(s)
                if #s > 24 then
                  return s:sub(1, 23) .. "…"
                end
                return s
              end,
            },
            {
              "diff",
              source = function()
                local gitsigns = vim.b.gitsigns_status_dict
                if gitsigns then
                  return {
                    added = gitsigns.added,
                    modified = gitsigns.changed,
                    removed = gitsigns.removed,
                  }
                end
              end,
            },
          },
          lualine_c = {
            { "filetype", icon_only = true, padding = { left = 1, right = 0 } },
            {
              "filename",
              path = 1,
              padding = { left = 0, right = 1 },
              symbols = { modified = "●", readonly = "󰌾" },
            },
          },
          lualine_x = {
            { "searchcount", color = c and { fg = c.yellow } or nil },
            { macro_recording, color = c and { fg = c.red, gui = "bold" } or "DiagnosticError" },
            { dap_status, color = c and { fg = c.orange } or "Debug" },
            { overseer_running, color = c and { fg = c.blue } or "Special" },
            { format_disabled, color = c and { fg = c.yellow } or "DiagnosticWarn" },
            {
              lazy_ok and lazy_status.updates or "",
              cond = lazy_ok and lazy_status.has_updates or function()
                return false
              end,
              color = c and { fg = c.orange } or "Special",
            },
            {
              "diagnostics",
              symbols = { error = " ", warn = " ", info = " ", hint = " " },
            },
            {
              python_venv,
              cond = function()
                return vim.bo.filetype == "python" and vim.o.columns > 90
              end,
              color = c and { fg = c.cyan } or "Identifier",
            },
            {
              "lsp_status",
              icon = "",
              symbols = { done = "", separator = "," },
              cond = function()
                return vim.o.columns > 100
              end,
              fmt = function(s)
                if s == "" then
                  return ""
                end
                local items = vim.split(s, ",", { plain = true })
                if #items <= 2 then
                  return s
                end
                -- Keep spinning clients first so active progress is never hidden
                local spinning, idle = {}, {}
                for _, item in ipairs(items) do
                  if item:find(" ", 1, true) then
                    table.insert(spinning, item)
                  else
                    table.insert(idle, item)
                  end
                end
                local shown = {}
                for _, item in ipairs(spinning) do
                  if #shown < 2 then
                    table.insert(shown, item)
                  end
                end
                for _, item in ipairs(idle) do
                  if #shown < 2 then
                    table.insert(shown, item)
                  end
                end
                return table.concat(shown, ",") .. ",+" .. (#items - #shown)
              end,
              color = c and { fg = c.comment } or nil,
            },
            {
              indent_indicator,
              cond = function()
                return vim.bo.buftype == "" and vim.o.columns > 90
              end,
              color = c and { fg = c.comment } or nil,
            },
            { buffer_count, color = c and { fg = c.comment } or nil },
          },
          lualine_y = {
            "progress",
          },
          lualine_z = {
            {
              "location",
              padding = { left = 0, right = 1 },
            },
          },
        },
      }
    end,
  },
}

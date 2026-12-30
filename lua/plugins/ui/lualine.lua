return {
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = function()
      local ok, colors_mod = pcall(require, "theme.cryptnight.colors")
      local c = ok and colors_mod.get_colors({ style = "neutral" }) or nil

      local lualine_ok, lualine_theme = pcall(require, "theme.cryptnight.lualine")
      local theme = lualine_ok and lualine_theme.get("neutral") or "auto"
      local lazy_ok, lazy_status = pcall(require, "lazy.status")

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
}

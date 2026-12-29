local M = {}

--- Build a lualine theme table dynamically for the active cryptnight style.
---@param style? "storm"|"neutral"
---@return table
function M.get(style)
    if not style then
        local name = vim.g.colors_name or ""
        style = name:match("^cryptnight%-(.+)$")
    end
    local config_ok, config = pcall(require, "theme.cryptnight.config")
    local opts = config_ok and vim.deepcopy(config.options or {}) or {}
    if style then
        opts.style = style
    end
    local c = require("theme.cryptnight.colors").get_colors(opts)

    local bg = c.bg_dark
    local function flat_mode(accent)
        return {
            a = { fg = accent, bg = bg, gui = "bold" },
            b = { fg = c.fg_dark, bg = bg },
            c = { fg = c.fg, bg = bg },
            x = { fg = c.fg_dark, bg = bg },
            y = { fg = c.comment, bg = bg },
            z = { fg = c.fg_dark, bg = bg },
        }
    end

    return {
        normal = flat_mode(c.blue),
        insert = flat_mode(c.green),
        visual = flat_mode(c.pink),
        replace = flat_mode(c.red),
        command = flat_mode(c.yellow),
        terminal = flat_mode(c.cyan),
        select = flat_mode(c.violet),
        inactive = flat_mode(c.comment),
    }
end

return M

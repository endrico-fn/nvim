local M = {}

function M.get(c, _)
    return {
        WhichKey = { fg = c.blue },
        WhichKeyDesc = { fg = c.fg_dark },
        WhichKeySeparator = { fg = c.comment, bg = c.bg_float },
        WhichKeyValue = { fg = c.fg, bg = c.bg_float },
    }
end

return M

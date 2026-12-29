local M = {}

function M.get(c, _)
    return {
        WhichKey = { fg = c.blue },
        WhichKeyDesc = { fg = c.fg_dark },
        WhichKeyIconAzure = { fg = c.blue_green },
        WhichKeyIconBlue = { fg = c.blue },
        WhichKeyIconGreen = { fg = c.light_green },
        WhichKeyIconGrey = { fg = c.gray },
        WhichKeyIconOrange = { fg = c.yellow_orange },
        WhichKeyIconPurple = { fg = c.pink },
        WhichKeyIconRed = { fg = c.red },
        WhichKeyIconYellow = { fg = c.yellow },
        WhichKeySeparator = { fg = c.comment, bg = c.bg_float },
        WhichKeyValue = { fg = c.fg, bg = c.bg_float },
        WhichKeyNormal = { fg = c.fg, bg = c.bg_float },
        WhichKeyBorder = { link = "FloatBorder" },
        WhichKeyTitle = { fg = c.accent_blue, bg = c.bg_float, bold = true },
    }
end

return M

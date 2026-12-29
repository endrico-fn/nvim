local M = {}

function M.get(c, _)
    local hl = {
        BlinkCmpMenu = { fg = c.fg, bg = c.bg_float },
        BlinkCmpMenuBorder = { link = "FloatBorder" },
        BlinkCmpMenuSelection = { link = "PmenuSel" },
        BlinkCmpScrollBarThumb = { link = "PmenuThumb" },
        BlinkCmpScrollBarGutter = { link = "PmenuSbar" },
        BlinkCmpLabel = { fg = c.fg },
        BlinkCmpLabelMatch = { fg = c.medium_blue, bold = true },
        BlinkCmpLabelDeprecated = { fg = c.suggestion, strikethrough = true },
        BlinkCmpLabelDetail = { fg = c.fg_dark },
        BlinkCmpLabelDescription = { fg = c.fg_dark },
        BlinkCmpSource = { fg = c.fg_dark },
        BlinkCmpGhostText = { fg = c.suggestion },
        BlinkCmpDoc = { fg = c.fg, bg = c.bg_float },
        BlinkCmpDocBorder = { link = "FloatBorder" },
        BlinkCmpDocSeparator = { fg = c.bg_search, bg = c.bg_float },
        BlinkCmpDocCursorLine = { link = "Visual" },
        BlinkCmpSignatureHelp = { fg = c.fg, bg = c.bg_float },
        BlinkCmpSignatureHelpBorder = { link = "FloatBorder" },
        BlinkCmpSignatureHelpActiveParameter = { fg = c.orange, bold = true, underline = true },
    }

    require("theme.cryptnight.groups.kinds").kinds(hl, "BlinkCmpKind%s")

    return hl
end

return M

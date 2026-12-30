local M = {}

function M.get(c, _)
    return {
        SnacksDashboardHeader = { fg = c.cyan, bold = true },
        SnacksDashboardIcon = { fg = c.medium_blue },
        SnacksDashboardDesc = { fg = c.fg },
        SnacksDashboardKey = { fg = c.orange, bold = true },
        SnacksDashboardFooter = { fg = c.suggestion, italic = true },
        SnacksDashboardSpecial = { fg = c.pink },
        SnacksDashboardDir = { fg = c.cyan },
        SnacksDashboardFile = { fg = c.fg },

        SnacksNotifierInfo = { link = "NormalFloat" },
        SnacksNotifierWarn = { link = "NormalFloat" },
        SnacksNotifierError = { link = "NormalFloat" },
        SnacksNotifierDebug = { link = "NormalFloat" },
        SnacksNotifierTrace = { link = "NormalFloat" },
        SnacksNotifierHistory = { link = "NormalFloat" },
        SnacksNotifierTitleInfo = { fg = c.cyan, bold = true },
        SnacksNotifierTitleWarn = { fg = c.orange, bold = true },
        SnacksNotifierTitleError = { fg = c.red, bold = true },
        SnacksNotifierTitleDebug = { fg = c.gray, bold = true },
        SnacksNotifierTitleTrace = { fg = c.violet, bold = true },
        SnacksNotifierIconInfo = { fg = c.cyan },
        SnacksNotifierIconWarn = { fg = c.orange },
        SnacksNotifierIconError = { fg = c.red },
        SnacksNotifierIconDebug = { fg = c.gray },
        SnacksNotifierIconTrace = { fg = c.violet },
        SnacksNotifierBorderInfo = { fg = c.cyan, bg = c.bg_float },
        SnacksNotifierBorderWarn = { fg = c.orange, bg = c.bg_float },
        SnacksNotifierBorderError = { fg = c.red, bg = c.bg_float },
        SnacksNotifierBorderDebug = { fg = c.gray, bg = c.bg_float },
        SnacksNotifierBorderTrace = { fg = c.violet, bg = c.bg_float },
        SnacksNotifierFooterInfo = { fg = c.comment },
        SnacksNotifierFooterWarn = { fg = c.comment },
        SnacksNotifierFooterError = { fg = c.comment },
        SnacksNotifierFooterDebug = { fg = c.comment },
        SnacksNotifierFooterTrace = { fg = c.comment },

        SnacksInputNormal = { link = "NormalFloat" },
        SnacksInputBorder = { link = "FloatBorder" },
        SnacksInputTitle = { link = "FloatTitle" },
        SnacksInputIcon = { fg = c.accent_blue },

        SnacksIndent = { fg = c.suggestion, nocombine = true },
        SnacksIndentScope = { fg = c.blue, nocombine = true },

        SnacksPickerGitStatusUntracked = { fg = c.cyan },
        SnacksPickerGitStatusModified = { fg = c.yellow_orange or c.orange },
        SnacksPickerGitStatusAdded = { fg = c.green },
        SnacksPickerGitStatusDeleted = { fg = c.red },
        SnacksPickerGitStatusStaged = { fg = c.accent_blue or c.blue },

        -- Snacks GitHub
        SnacksGhGreen = { fg = c.green },
        SnacksGhRed = { fg = c.red },
        SnacksGhPurple = { fg = c.pink },
        SnacksGhGray = { fg = c.comment },
        SnacksGhStat = { fg = c.comment },
        SnacksGhLabel = { fg = c.accent_blue, bg = c.bg_highlight },

        -- Snacks Float Windows & Backdrop
        SnacksBackdrop = { bg = c.none },
        SnacksWinSeparator = { fg = c.bg_search or c.border, bg = c.bg_float },
    }
end

return M

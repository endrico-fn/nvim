local M = {}

function M.get(c, _)
    return {
        NvimDapViewMissingData = { fg = c.error },
        NvimDapViewFileName = { fg = c.accent_blue },
        NvimDapViewLineNumber = { fg = c.line_number },
        NvimDapViewSeparator = { fg = c.comment },

        NvimDapViewThread = { fg = c.blue_green },
        NvimDapViewThreadStopped = { fg = c.pink, bold = true },
        NvimDapViewThreadError = { fg = c.error },

        NvimDapViewFrameCurrent = { bg = c.bg_highlight, fg = c.yellow_orange, bold = true },

        NvimDapViewExceptionFilterEnabled = { fg = c.light_green },
        NvimDapViewExceptionFilterDisabled = { fg = c.error },

        NvimDapViewTab = { fg = c.fg_dark, bg = c.bg_dark },
        NvimDapViewTabSelected = { fg = c.fg, bg = c.bg, bold = true },
        NvimDapViewTabSelectedSeparator = { link = "NvimDapViewTabSelected" },
        NvimDapViewTabFill = { bg = c.bg_dark },

        NvimDapViewControlPlay = { fg = c.light_green },
        NvimDapViewControlPause = { fg = c.yellow },
        NvimDapViewControlStepInto = { fg = c.blue },
        NvimDapViewControlStepOut = { fg = c.blue },
        NvimDapViewControlStepOver = { fg = c.blue },
        NvimDapViewControlStepBack = { fg = c.pink },
        NvimDapViewControlRunLast = { fg = c.cyan },
        NvimDapViewControlTerminate = { fg = c.error },
        NvimDapViewControlDisconnect = { fg = c.error },

        NvimDapViewWatchExpr = { fg = c.cyan },
        NvimDapViewWatchError = { fg = c.error },
        NvimDapViewWatchPending = { fg = c.accent_blue },
        NvimDapViewWatchUpdated = { fg = c.yellow_orange, bold = true },

        NvimDapViewVirtualText = { fg = c.comment },
        NvimDapViewVirtualTextUpdated = { fg = c.yellow_orange, italic = true },
    }
end

return M

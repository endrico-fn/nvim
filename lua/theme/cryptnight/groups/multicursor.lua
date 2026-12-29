local M = {}

function M.get(c, _)
    return {
        MultiCursorCursor = { link = "Cursor" },
        MultiCursorVisual = { link = "Visual" },
        MultiCursorSign = { fg = c.blue },
        MultiCursorMatchPreview = { link = "Search" },
        MultiCursorDisabledCursor = { link = "Comment" },
        MultiCursorDisabledVisual = { bg = c.bg_highlight },
        MultiCursorDisabledSign = { fg = c.comment },
    }
end

return M

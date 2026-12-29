local M = {}

function M.get(c, _)
    return {
        TreesitterContext = { bg = c.bg_highlight },
        TreesitterContextLineNumber = { fg = c.line_number, bg = c.bg_highlight },
        TreesitterContextBottom = { underline = true, sp = c.border },
    }
end

return M

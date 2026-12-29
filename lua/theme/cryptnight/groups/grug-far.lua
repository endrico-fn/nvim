local M = {}

function M.get(c, _)
    return {
        GrugFarHelpHeader = { fg = c.blue, bold = true },
        GrugFarInputLabel = { fg = c.cyan, bold = true },
        GrugFarResultsMatch = { bg = c.bg_search, fg = c.fg, bold = true },
        GrugFarResultsPath = { fg = c.accent_blue },
        GrugFarResultsLineNr = { fg = c.line_number },
    }
end

return M

local M = {}

function M.get(c, _)
    return {
        OverseerPENDING = { fg = c.comment },
        OverseerRUNNING = { fg = c.blue, bold = true },
        OverseerSUCCESS = { fg = c.light_green },
        OverseerCANCELED = { fg = c.yellow_orange },
        OverseerFAILURE = { fg = c.error },
        OverseerTask = { fg = c.accent_blue },
        OverseerTaskBorder = { link = "FloatBorder" },
        OverseerOutput = { link = "Normal" },
    }
end

return M

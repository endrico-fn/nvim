local M = {}

function M.get(_, _)
    return {
        CodeDiffLineInsert = { link = "DiffAdd" },
        CodeDiffLineDelete = { link = "DiffDelete" },
        CodeDiffCharInsert = { link = "DiffTextAdd" },
        CodeDiffCharDelete = { link = "DiffText" },
        CodeDiffExplorerNormal = { link = "NormalSB" },
        CodeDiffBorder = { link = "FloatBorder" },
    }
end

return M

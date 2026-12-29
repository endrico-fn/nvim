local M = {}

function M.get(c, _)
    return {
        LazyBackdrop = { bg = c.none },
        LazyNormal = { link = "NormalFloat" },
    }
end

return M

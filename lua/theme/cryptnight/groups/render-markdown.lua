local M = {}

function M.get(c, _)
    return {
        RenderMarkdownH1Bg = { bg = c.dim_highlight, bold = true },
        RenderMarkdownH2Bg = { bg = c.dim_highlight, bold = true },
        RenderMarkdownH3Bg = { bg = c.dim_highlight, bold = true },
        RenderMarkdownH4Bg = { bg = c.dim_highlight, bold = true },
        RenderMarkdownH5Bg = { bg = c.dim_highlight, bold = true },
        RenderMarkdownH6Bg = { bg = c.dim_highlight, bold = true },
    }
end

return M

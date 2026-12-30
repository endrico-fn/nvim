local M = {}

function M.get(c, _)
    return {
        DropBarIconUISeparator = { fg = c.comment },
        DropBarIconUIPickPivot = { fg = c.red, bold = true },
        DropBarCurrentContext = { fg = c.fg, bg = c.bg_highlight },
        DropBarIconKindEnumMember = { link = "@lsp.type.enumMember" },
        DropBarIconKindMarkdownH1 = { link = "@markup.heading.1.markdown" },
        DropBarIconKindMarkdownH2 = { link = "@markup.heading.2.markdown" },
        DropBarIconKindMarkdownH3 = { link = "@markup.heading.3.markdown" },
        DropBarIconKindMarkdownH4 = { link = "@markup.heading.4.markdown" },
        DropBarIconKindMarkdownH5 = { link = "@markup.heading.5.markdown" },
        DropBarIconKindMarkdownH6 = { link = "@markup.heading.6.markdown" },
    }
end

return M

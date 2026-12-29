local M = {}

function M.get(c, _)
  return {
    DropBarIconUISeparator = { fg = c.comment },
    DropBarCurrentContext = { fg = c.fg, bg = c.bg_highlight },
    DropBarMenuNormalFloat = { fg = c.fg, bg = c.bg_float },
    DropBarMenuFloatBorder = { link = "FloatBorder" },
  }
end

return M

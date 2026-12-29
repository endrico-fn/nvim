local M = {}

local KIND_HL_MAP = {
    Array = "Constant",
    Boolean = "Boolean",
    Class = "Type",
    Constant = "Constant",
    Constructor = "Function",
    Enum = "Type",
    EnumMember = "Constant",
    Event = "Exception",
    Field = "@variable.member",
    File = "Directory",
    Function = "Function",
    Interface = "Type",
    Key = "@variable.member",
    Method = "Function",
    Module = "@module",
    Namespace = "@module",
    Null = "Constant",
    Number = "Number",
    Object = "Type",
    Operator = "Operator",
    Package = "@module",
    Property = "@property",
    String = "String",
    Struct = "Structure",
    TypeParameter = "Typedef",
    Variable = "@variable",
}

function M.get(_, _)
    local hl = {
        AerialLine = { link = "Visual" },
        AerialCollapsed = { link = "Folded" },
        AerialGuide = { link = "NonText" },
    }
    for kind, target in pairs(KIND_HL_MAP) do
        hl["Aerial" .. kind .. "Icon"] = { link = target }
    end
    return hl
end

return M

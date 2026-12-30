local Config = require("theme.cryptnight.config")
local Util = require("theme.cryptnight.util")

local M = {}

M.plugins = {
    ["blink.cmp"] = "blink",
    ["crates.nvim"] = "crates",
    ["dropbar.nvim"] = "dropbar",
    ["flash.nvim"] = "flash",
    ["gitsigns.nvim"] = "gitsigns",
    ["grug-far.nvim"] = "grug-far",
    ["lazy.nvim"] = "lazy",
    ["mini.icons"] = "mini",
    ["neotest"] = "neotest",
    ["nvim-dap"] = "dap",
    ["overseer.nvim"] = "overseer",
    ["render-markdown.nvim"] = "render-markdown",
    ["snacks.nvim"] = "snacks",
    ["todo-comments.nvim"] = "todo-comments",
    ["trouble.nvim"] = "trouble",
    ["which-key.nvim"] = "which-key",
}

function M.get(name, colors, opts)
    local mod = require("theme.cryptnight.groups." .. name)
    return mod.get(colors, opts)
end

function M.setup(colors, opts)
    local groups = {
        base = true,
        kinds = true,
        semantic_tokens = true,
        treesitter = true,
    }

    if opts.plugins.all then
        for _, group in pairs(M.plugins) do
            groups[group] = true
        end
    elseif opts.plugins.auto and package.loaded.lazy then
        local plugins = require("lazy.core.config").plugins
        for plugin, group in pairs(M.plugins) do
            if plugins[plugin] then
                groups[group] = true
            end
        end
    end

    for plugin, group in pairs(M.plugins) do
        local use = opts.plugins[group]
        use = use == nil and opts.plugins[plugin] or use
        if use ~= nil then
            if type(use) == "table" then
                use = use.enabled
            end
            groups[group] = use or nil
        end
    end

    local names = vim.tbl_keys(groups)
    table.sort(names)

    local cache_key = opts.style
    local cache = opts.cache and Util.cache.read(cache_key)

    local groups_dir = vim.fn.stdpath("config") .. "/lua/theme/cryptnight/groups"
    local groups_mtime = 0
    for _, name in ipairs(names) do
        local stat = vim.uv.fs_stat(groups_dir .. "/" .. name .. ".lua")
        if stat and stat.mtime and stat.mtime.sec > groups_mtime then
            groups_mtime = stat.mtime.sec
        end
    end

    local inputs = {
        colors = colors,
        plugins = names,
        groups_mtime = groups_mtime,
        version = Config.version,
        opts = {
            transparent = opts.transparent,
            underline_links = opts.underline_links,
            group_overrides = opts.group_overrides,
            styles = opts.styles,
            dim_inactive = opts.dim_inactive,
        },
    }

    local ret = cache and vim.deep_equal(inputs, cache.inputs) and cache.groups

    if not ret then
        ret = {}
        for _, name in ipairs(names) do
            for k, v in pairs(M.get(name, colors, opts)) do
                ret[k] = v
            end
        end
        if type(opts.group_overrides) == "table" then
            for k, v in pairs(opts.group_overrides) do
                ret[k] = v
            end
        end
        Util.resolve(ret)
        if opts.cache then
            Util.cache.write(cache_key, { groups = ret, inputs = inputs })
        end
    end

    opts.on_highlights(ret, colors)

    return ret, groups
end

return M

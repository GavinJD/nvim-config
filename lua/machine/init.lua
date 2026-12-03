-- Machine-specific layer.
--
-- The shared config (plugins.lua, lsp.lua, opts.lua, mapping.lua) should work on every machine.
-- Anything that only makes sense in one environment lives in a layer file here, and each
-- layer is only loaded when its condition matches:
--
--   windows.lua  - the Windows desktop
--   ssh.lua      - linux boxes accessed over ssh (e.g. the rpi)
--
-- A layer is a table with optional fields:
--   ts_build_env  table of env vars to set while compiling treesitter parsers
--   setup()       called at the end of init.lua, after the shared options are set
local M = {}

local layers = {
    { module = "machine.windows", enabled = vim.fn.has("win32") == 1 },
    { module = "machine.ssh",     enabled = vim.env.SSH_CLIENT ~= nil or vim.env.SSH_TTY ~= nil },
}

M.active = {}
for _, layer in ipairs(layers) do
    if layer.enabled then
        table.insert(M.active, require(layer.module))
    end
end

-- Runs `fn` with the active layers' ts_build_env applied, then restores the previous values,
-- so build-only env vars never leak into anything else nvim spawns (cargo, rust-analyzer, ...).
function M.with_ts_build_env(fn)
    local env = {}
    for _, layer in ipairs(M.active) do
        env = vim.tbl_extend("force", env, layer.ts_build_env or {})
    end

    local saved = {}
    for k, v in pairs(env) do
        saved[k] = vim.env[k]
        vim.env[k] = v
    end
    local ok, err = pcall(fn)
    for k in pairs(env) do
        vim.env[k] = saved[k]
    end
    if not ok then error(err, 0) end
end

function M.setup()
    for _, layer in ipairs(M.active) do
        if layer.setup then layer.setup() end
    end
end

return M

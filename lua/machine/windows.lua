-- Windows desktop
local M = {}

-- The tree-sitter CLI can't find MSVC on this machine (it tries a bare `cl.exe`), so parsers
-- are compiled with zig, targeting the gnu ABI since zig doesn't bundle the MSVC headers.
if vim.fn.executable("zig") == 1 then
    M.ts_build_env = {
        CC = "zig cc",
        CFLAGS = "-target x86_64-windows-gnu",
    }
end

return M

-- A (2026-12-04): shortcuts while Options holds the set chooser open.
-- Logical DIKs from controller_transport: L2 87, L1 89 (R2 88 / R1 90 free
-- for later, e.g. R2 -> 'default', the JOB/SUB set).
local M={}
M.map={[87]='all-jobs-default',[89]='job-default'}

-- nil: not a jump button (let it through). false: a jump button whose set
-- this job lacks (claim the press, change nothing). Otherwise the set key.
function M.target(dik,hotbar)
    local key=M.map[dik]
    if not key then return nil end
    return (hotbar or {})[key] and key or false
end
return M

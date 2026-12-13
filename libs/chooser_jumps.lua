-- A (2026-12-04): shortcuts while Options holds the set chooser open.
-- A (2026-12-13): every trigger/shoulder jumps, and the order does not matter:
-- Options then L2, or L2 held then Options. Logical DIKs from controller_transport.
--   L2 87 -> ALL (all-jobs-default)   L1 89 -> JOB (job-default)
--   R2 88 -> JOB/SUB (default)        R1 90 -> last set in the chooser list ('@last')
local M={}
M.map={[87]='all-jobs-default',[89]='job-default',[88]='default',[90]='@last'}
M.buttons={87,88,89,90}
M.options=68

-- The last real set in the chooser's list (skips the "Add New Set" row).
-- list: env_chooser:get_player_environments(hotbar,'chooser'), entries {key=...}.
function M.last(list,hotbar)
    hotbar=hotbar or {}
    local n=list and (list.n or #list) or 0
    for i=n,1,-1 do
        local key=list[i] and list[i].key
        if key and hotbar[key] then return key end
    end
    return nil
end

-- nil: not a jump button (let it through). false: a jump button whose set
-- this job lacks (claim the press, change nothing). Otherwise the set key.
function M.target(dik,hotbar,list)
    local key=M.map[dik]
    if not key then return nil end
    if key=='@last' then return M.last(list,hotbar) or false end
    return (hotbar or {})[key] and key or false
end

-- Trigger-first order: the one jump button held when Options goes down,
-- or nil when none or more than one is held.
function M.held(down)
    local found
    for _,dik in ipairs(M.buttons) do
        if down[dik] then
            if found then return nil end
            found=dik
        end
    end
    return found
end
return M

-- A (2026-12-03): per-set visibility in the set chooser and L2>L1 / R2>R1 cycling.
--   shown   : everywhere (default for ordinary sets)
--   chooser : in the Options chooser (and its D-pad), skipped by trigger cycling
--   hidden  : in neither; Switch slots, avatar sets and //xb bar still reach it
--   summoned: like shown while the summon it is named for is out, else hidden
--             (A 2026-12-04: Garuda's set in the chooser and cycling only with Garuda out)
-- Auto-made ability sets (libs/job_crossbars, //xb jobsets) are hidden unless
-- HideAbilitySets is off or the set has its own entry.
-- Saved as one string, SetVisibility = "white-magic:shown,ifrit:chooser", so odd
-- set names never become config/XML keys.
local M={}
M.modes={shown=true,chooser=true,hidden=true,summoned=true}

function M.parse(text)
    local out={}
    for key,mode in tostring(text or ''):gmatch('([^,:]+):(%a+)') do
        if M.modes[mode] then out[key]=mode end
    end
    return out
end

function M.serialize(map)
    local keys={}
    for key in pairs(map) do keys[#keys+1]=key end
    table.sort(keys)
    local parts={}
    for _,key in ipairs(keys) do parts[#parts+1]=key..':'..map[key] end
    return table.concat(parts,',')
end

function M.mode(settings,key)
    local own=M.parse(settings.SetVisibility)[key]
    if own then return own,true end
    if settings.HideAbilitySets~=false and require('libs/job_crossbars').is_ability_set(key) then
        return 'hidden',false
    end
    return 'shown',false
end

-- purpose: 'chooser' (Options list and its D-pad) or 'cycle' (L2>L1 / R2>R1).
-- key/summon only matter for summoned: summon = key of the avatar or spirit out
-- now (libs/pet_actions.summon_key), nil when none.
function M.allowed(mode,purpose,key,summon)
    if mode=='summoned' then
        return summon~=nil and (tostring(key or ''):lower():gsub('[^%w]',''))==summon
    end
    if mode=='hidden' then return false end
    if mode=='chooser' then return purpose~='cycle' end
    return true
end

-- mode nil or 'default' clears the set's own entry.
function M.set(settings,key,mode)
    local map=M.parse(settings.SetVisibility)
    if mode=='default' then mode=nil end
    map[key]=mode
    settings.SetVisibility=M.serialize(map)
end

return M

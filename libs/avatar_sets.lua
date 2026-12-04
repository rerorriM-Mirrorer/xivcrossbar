-- A (2026-12-03): the crossbar set follows the summon that is actually out.
-- An avatar or spirit appearing switches to the set named for it (if one
-- exists). Its release or death returns to the return set (default
-- job-default), whether or not it had a set of its own. Switching waits for
-- the pet to be confirmed out, never for the cast, so an interrupted summon
-- leaves the bar alone. A Release-then-summon swap in progress holds the
-- return so Ifrit -> Garuda does not bounce through job-default.
local M={}

-- Tunables
M.return_delay=.3   -- s, pet must stay gone this long before the return (default .3)
M.return_set='job-default' -- set to return to on release/death (default job-default)

local function key(value) return tostring(value or ''):lower():gsub('[^%w]','') end
M.key=key

-- Set whose name matches the pet (case, spaces, dashes and apostrophes ignored).
function M.find_set(hotbar,pet_key)
    if not pet_key or pet_key=='' then return nil end
    for name in pairs(hotbar or {}) do
        if key(name)==pet_key then return name end
    end
end

-- Return target: the chosen return set, then the JOB/SUB set, if they exist.
function M.return_target(hotbar,preferred)
    hotbar=hotbar or {}
    for _,name in ipairs({preferred or M.return_set,'job-default','default'}) do
        if hotbar[name] then return name end
    end
end

function M.new(clock)
    local self={followed=nil,gone_at=nil,context=nil}
    -- input: summon = pet key ('' or nil when no avatar/spirit is out),
    -- hotbar, active set, context (player:job:sub), blocked (menu open),
    -- holding (summon swap pending), return_set.
    -- Returns the set to switch to and a reason, or nil.
    function self:step(input)
        local now=clock()
        local current=input.summon or ''
        if input.context~=self.context then
            -- New character or job: the old pet means nothing here.
            self.context,self.followed,self.gone_at=input.context,nil,nil
        end
        if current~='' then
            self.gone_at=nil
            if current==self.followed or input.blocked then return end
            self.followed=current
            local set=M.find_set(input.hotbar,current)
            if set and set~=input.active then return set,'summon '..current end
            return
        end
        if not self.followed then return end
        if input.holding then self.gone_at=nil;return end
        self.gone_at=self.gone_at or now
        if now-self.gone_at<M.return_delay or input.blocked then return end
        local gone=self.followed
        self.followed,self.gone_at=nil,nil
        local set=M.return_target(input.hotbar,input.return_set)
        if set and set~=input.active then return set,'released '..gone end
    end
    return self
end
return M

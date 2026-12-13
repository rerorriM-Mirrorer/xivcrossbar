-- A (2026-12-13): touchpad heal toggles (personal controls, //xb me heal on|off).
--   R1+touchpad     : /heal on this character (FFXI's own toggle)
--   L1+R1+touchpad  : every client through the Send addon. All go the same way:
--                     off if this character is resting (status 33), else on.
--                     /heal on|off (Inferred: FFXI accepts the on/off argument).
local M={}
M.RESTING=33
function M.command(group,player)
    if not group then return 'input /heal' end
    local resting=player and player.status==M.RESTING
    return 'send @all input /heal '..(resting and 'off' or 'on')
end
return M

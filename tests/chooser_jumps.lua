-- A (2026-12-04): Options held + L2 -> ALL, + L1 -> JOB; releases swallowed.
local jumps=require('libs/chooser_jumps')
local bars={['all-jobs-default']={},['job-default']={},default={},garuda={}}
assert(jumps.target(87,bars)=='all-jobs-default' and jumps.target(89,bars)=='job-default')
assert(jumps.target(63,bars)==nil,'face buttons are not jumps')
assert(jumps.target(87,{['job-default']={}})==false,'missing set: claimed, no change')

local presets=require('libs/settings_presets')
local settings=presets.values('me')
local f=assert(io.open('xivcrossbar.lua'));local source=f:read('*a');f:close()
local a=assert(source:find('local function route_controller_message(',1,true))
local b=assert(source:find('local message_session=',a,true))
local transport=require('controller_transport');transport:reset()
local context,chosen,handled='gameplay',{},{}
local showing,options_down=false,false
local player={hotbar=bars,hotbar_settings={active_environment='garuda'}}
local env=setmetatable({settings=settings,player=player,transport=transport,
    native_mode='guard',native_filtering=true,native_gamepad={personal_revision=1},
    gamepad_state={},gamepad=require('gamepad'),shoulder_banks=require('shoulder_banks'),
    chooser_jump_claimed={},
    input_context=function()return context end,
    env_chooser={is_showing=function()return showing end,get_player_environments=function()return {} end},
    select_chooser_environment=function(key)chosen[#chosen+1]=key;player.hotbar_settings.active_environment=key end,
    set_active_environment=function(key)player.hotbar_settings.active_environment=key end,
    ui={release_slot_pulse=function()end},
    windower={has_focus=function()return true end,send_command=function()end,
        ffxi={get_info=function()return {}end}},
    handle_controller_key=function(dik,pressed)handled[#handled+1]=dik end},{__index=_G})
-- set_chooser_button_down is an upvalue in the addon; expose it through env.
local chunk=source:sub(a,b-1):gsub('set_chooser_button_down','options_held()')
env.options_held=function()return options_down end
local route=assert(load(chunk..'\nreturn route_controller_message','actual route','t',env))()

-- Options not held: L2 is a normal trigger, no jump.
route(87,true);route(87,false)
assert(#chosen==0,'no jump without Options')
-- Options held, chooser up: L2 -> ALL, L1 -> JOB.
options_down,showing=true,true
local before=#handled
assert(route(87,true)=='chooser-jump' and chosen[1]=='all-jobs-default')
assert(route(87,false)=='chooser-jump-release','L2 release swallowed')
assert(route(89,true)=='chooser-jump' and chosen[2]=='job-default')
options_down,showing=false,false
assert(route(89,false)=='chooser-jump-release','L1 release swallowed even after Options let go')
assert(#handled==before,'claimed presses never reach the crossbar handler')
-- Off switch.
settings.ChooserJumps=false;options_down,showing=true,true
route(87,true);route(87,false)
assert(#chosen==2,'ChooserJumps off: no jump')
print('Chooser jumps: Options+L2 to ALL, Options+L1 to JOB, releases swallowed, nothing reaches the crossbar, off switch passed.')

-- A (2026-12-13): R2 -> JOB/SUB, R1 -> last chooser set; trigger-first order.
local list={{key='all-jobs-default'},{key='job-default'},{key='default'},{key='garuda'},{key='add-new-set'}}
assert(jumps.target(88,bars,list)=='default')
assert(jumps.target(90,bars,list)=='garuda','R1: last real set, Add New Set skipped')
assert(jumps.target(90,{},{{key='add-new-set'}})==false)
assert(jumps.held({[87]=true})==87 and jumps.held({[87]=true,[89]=true})==nil and jumps.held({})==nil)
settings.ChooserJumps=nil
env.env_chooser.get_player_environments=function()return list end
options_down,showing=false,false
player.hotbar_settings.active_environment='garuda'
transport:reset()
assert(route(88,true)~='chooser-jump','R2 alone is a normal trigger')
assert(transport.down[88],'R2 held')
assert(route(68,true)=='chooser-jump-held' and player.hotbar_settings.active_environment=='default','R2 then Options -> JOB/SUB')
assert(route(68,false)=='chooser-jump-release','Options release swallowed')
route(88,false)
route(90,true)
assert(route(68,true)=='chooser-jump-held' and player.hotbar_settings.active_environment=='garuda','R1 then Options -> last set')
route(68,false);route(90,false)
-- Options-first: R2 / R1 while the chooser is up.
options_down,showing=true,true
assert(route(88,true)=='chooser-jump' and chosen[#chosen]=='default')
route(88,false)
assert(route(90,true)=='chooser-jump' and chosen[#chosen]=='garuda')
route(90,false)
options_down,showing=false,false
print('Chooser jumps 2: R2 JOB/SUB, R1 last set, trigger-first order, Options release swallowed passed.')

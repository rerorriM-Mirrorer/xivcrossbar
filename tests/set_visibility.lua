-- A (2026-12-03): per-set visibility; ability sets hidden by default.
dofile('tests/compact.lua')
local vis = require('libs/set_visibility')
local jobs = require('libs/job_crossbars')
assert(jobs.is_ability_set('white-magic') and jobs.is_ability_set('blood-pact-rage') and not jobs.is_ability_set('ifrit'))

-- Saved string round trip; junk ignored.
local map = vis.parse('ifrit:chooser,white-magic:shown,bad:nope,,x')
assert(map.ifrit == 'chooser' and map['white-magic'] == 'shown' and map.bad == nil)
assert(vis.serialize(map) == 'ifrit:chooser,white-magic:shown')

local settings = {}
assert(vis.mode(settings, 'melee') == 'shown')
assert(vis.mode(settings, 'white-magic') == 'hidden', 'ability sets hidden by default')
settings.HideAbilitySets = false
assert(vis.mode(settings, 'white-magic') == 'shown', 'abilities off shows them')
settings.HideAbilitySets = nil
vis.set(settings, 'white-magic', 'chooser'); vis.set(settings, 'ifrit', 'hidden')
assert(vis.mode(settings, 'white-magic') == 'chooser', "a set's own entry beats the ability default")
vis.set(settings, 'white-magic', 'default')
assert(vis.mode(settings, 'white-magic') == 'hidden' and settings.SetVisibility == 'ifrit:hidden')

assert(vis.allowed('shown', 'cycle') and vis.allowed('shown', 'chooser'))
assert(vis.allowed('chooser', 'chooser') and not vis.allowed('chooser', 'cycle'))
assert(not vis.allowed('hidden', 'chooser') and not vis.allowed('hidden', 'cycle'))

-- Real chooser list.
local theme = require('theme')
local options = theme.apply(require('defaults'))
_libs=_libs or {}; _libs.tables=table; package.loaded.tables=package.loaded.tables or table
class=class or function(v) local mt=type(v)=='table' and getmetatable(v); return mt and mt.__class or type(v) end
dofile('tests/fixtures/windower_lists.lua')
package.loaded.lists=list
require('ui')
local chooser = require('environment_chooser')
chooser:setup(options)
local bars = {['job-default']={name='Job Default'}, melee={name='Melee'}, ifrit={name='Ifrit'},
    garuda={name='Garuda'}, ['white-magic']={name='White Magic'}, ['blood-pact-rage']={name='Rage'}}
local function keys(list) local out = {} for _, e in ipairs(list) do out[e.key] = true end return out end
assert(keys(chooser:get_player_environments(bars))['white-magic'], 'no visibility hook: everything listed')
local editing = false
vis.set(settings, 'garuda', 'chooser')
chooser.visible = function(key, purpose)
    if editing then return true end
    return vis.allowed(vis.mode(settings, key), purpose)
end
local list = keys(chooser:get_player_environments(bars))
assert(list.melee and list['job-default'] and list.garuda, 'shown and chooser-only listed in the chooser')
assert(not list.ifrit and not list['white-magic'] and not list['blood-pact-rage'], 'hidden and ability sets gone')
local cycle = keys(chooser:get_player_environments(bars, 'cycle'))
assert(cycle.melee and cycle['job-default'] and not cycle.garuda and not cycle.ifrit, 'cycling skips chooser-only')
-- D-pad in the chooser walks only the listed sets.
local seen, at = {}, 'job-default'
for _ = 1, 6 do at = chooser:get_next_environment(bars, at); seen[at] = true end
assert(not seen.ifrit and not seen['white-magic'], 'D-pad never lands on a hidden set')
-- Trigger cycling uses the cycle list.
local pc = require('libs/personal_controls')
local key = 'job-default'
for _ = 1, 6 do key = pc.cycle(chooser:get_player_environments(bars, 'cycle'), key, 1, bars); assert(key ~= 'garuda' and key ~= 'ifrit') end
-- Edit menu open: every set listed so hidden ones can be edited.
editing = true
list = keys(chooser:get_player_environments(bars))
assert(list.ifrit and list['white-magic'], 'edit menu lists hidden sets')
-- Summoned: listed and cycled only while that summon is out.
editing = false
assert(vis.allowed('summoned', 'chooser', 'garuda', 'garuda') and vis.allowed('summoned', 'cycle', 'garuda', 'garuda'))
assert(not vis.allowed('summoned', 'chooser', 'garuda', nil) and not vis.allowed('summoned', 'cycle', 'garuda', 'ifrit'))
assert(vis.allowed('summoned', 'cycle', 'cait-sith', 'caitsith'), 'dashed set names match')
vis.set(settings, 'garuda', 'summoned'); vis.set(settings, 'ifrit', 'summoned')
assert(vis.parse(settings.SetVisibility).garuda == 'summoned')
local out = nil
chooser.visible = function(key, purpose) return vis.allowed(vis.mode(settings, key), purpose, key, out) end
list = keys(chooser:get_player_environments(bars))
assert(not list.garuda and not list.ifrit, 'no summon out: both gone')
out = 'garuda'
list = keys(chooser:get_player_environments(bars)); cycle = keys(chooser:get_player_environments(bars, 'cycle'))
assert(list.garuda and cycle.garuda and not list.ifrit and not cycle.ifrit, 'Garuda out: only Garuda listed and cycled')
print('Set visibility: summoned mode;')
print('Set visibility: saved string, ability default, own entry wins, chooser/cycle filtering, D-pad and trigger cycling skip hidden sets, edit menu lists all.')

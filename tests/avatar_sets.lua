package.path='./?.lua;'..package.path
local AvatarSets=require('libs/avatar_sets')
local pets=require('libs/pet_actions')
local now=0
local w=AvatarSets.new(function() return now end)
local hotbar={['job-default']={},default={},ifrit={},['cait-sith']={},['fire-spirit']={},basic={}}
local active='job-default'
local function step(summon,extra)
    local input={summon=summon,hotbar=hotbar,active=active,context='p:15:5'}
    for k,v in pairs(extra or {}) do input[k]=v end
    local set,reason=w:step(input)
    if set then active=set end
    return set,reason
end
assert(pets.summon_key('Cait Sith')=='caitsith' and pets.summon_key('Fire Spirit')=='firespirit')
assert(pets.summon_key('FunguarFamiliar')==nil,'non-summon pets are ignored')
-- Nothing out: nothing happens.
assert(step('')==nil and active=='job-default')
-- Avatar confirmed out: its set.
assert(step('ifrit')=='ifrit')
assert(step('ifrit')==nil,'no repeat switch while it stays out')
-- Released: waits for the grace, then job-default.
now=1;assert(step('')==nil);now=1.2;assert(step('')==nil)
now=1.31;assert(step('')=='job-default')
-- Swap Ifrit -> Cait Sith: held while the swap is pending, no bounce.
now=2;step('ifrit');now=2.5;assert(step('',{holding=true})==nil)
now=3;assert(step('',{holding=true})==nil and active=='ifrit')
assert(step('caitsith')=='cait-sith','swap lands on the new avatar set')
-- Swap cancelled: return still happens after the grace.
now=4;step('',{holding=true});now=4.1;assert(step('')==nil);now=4.41;assert(step('')=='job-default')
-- Spirit with a set, then death (pet gone) returns too.
step('firespirit');assert(active=='fire-spirit');now=5;step('');now=5.4;assert(step('')=='job-default')
-- Avatar without a set: bar stays, but release still returns to job-default.
active='basic';assert(step('garuda')==nil and active=='basic')
now=6;step('');now=6.4;assert(step('')=='job-default','release always returns')
-- Menu open: wait, then act once it closes.
assert(step('ifrit',{blocked=true})==nil and active=='job-default')
assert(step('ifrit')=='ifrit')
now=7;step('');now=7.5;assert(step('',{blocked=true})==nil and active=='ifrit')
assert(step('')=='job-default')
-- A manual set change while the avatar is out still returns on release.
step('ifrit');active='basic';now=8;step('');now=8.4;assert(step('')=='job-default')
-- Return set setting, and fallback when it is missing.
step('ifrit');now=9;step('');now=9.4;assert(step('',{return_set='basic'})=='basic')
step('ifrit');now=10;step('');now=10.4;assert(step('',{return_set='nope'})=='job-default')
-- Job change forgets the old pet: no return.
step('ifrit');w:step({summon='',hotbar=hotbar,active=active,context='p:4:15'})
now=11;assert(w:step({summon='',hotbar=hotbar,active=active,context='p:4:15'})==nil)
print('Avatar sets: confirmed summon switch, release/death return with grace, swap hold, menu deferral, setless avatar return, return set fallback and job-change reset passed.')

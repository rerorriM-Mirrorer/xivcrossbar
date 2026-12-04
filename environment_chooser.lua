local config = require('libs/settings_config')
local ui_resources = require('ui/resources')
local env_chooser = {}
local geometry = require('ui_geometry').new()
local prim = geometry:prim()
local function new_text(options)
    return geometry:surface(ui_resources.text(options), 'text', options)
end
local defaults = require('defaults')
settings = config.load(defaults)

local text_setup = {
    flags = {
        draggable = false
    }
}

require('lists')

local default_hotbars = {
    ['default'] = true,
    ['job-default'] = true,
    ['all-jobs-default'] = true,
    ['shared'] = true
}

local ADD_NEW_SET = '+ Add New Set'

-- env_chooser metrics
env_chooser.hotbar_width = 0
env_chooser.hotbar_spacing = 0
env_chooser.slot_spacing = 0
env_chooser.pos_x = 0
env_chooser.pos_y = 0

-- env_chooser variables
env_chooser.feedback_icon = nil
env_chooser.hotbars = {}

-- env_chooser theme options
env_chooser.theme = {}

-- env_chooser control
env_chooser.feedback = {}
env_chooser.feedback.is_active = false
env_chooser.feedback.current_opacity = 0
env_chooser.feedback.max_opacity = 0
env_chooser.feedback.speed = 0

env_chooser.disabled_slots = {}
env_chooser.disabled_slots.actions = {}
env_chooser.disabled_slots.no_vitals = {}
env_chooser.disabled_slots.on_cooldown = {}
env_chooser.disabled_slots.on_warmup = {}

env_chooser.is_setup = false

env_chooser.is_shown = false
-----------------------------
-- Helpers
-----------------------------

-- setup text
function setup_text(text, theme_options)
    text:bg_alpha(0)
    text:bg_visible(false)
    text:font(theme_options.font)
    text:size(theme_options.font_size)
    text:color(theme_options.font_color_red, theme_options.font_color_green, theme_options.font_color_blue)
    text:stroke_alpha(theme_options.font_stroke_alpha)
    text:stroke_color(theme_options.font_stroke_color_red, theme_options.font_stroke_color_green, theme_options.font_stroke_color_blue)
    text:stroke_width(theme_options.font_stroke_width)
    text:show()
end

-- get x position for a given environment index
function env_chooser:get_name_x(i)
    local base = self.pos_x + 160
    return base
end

-- get y position for a given environment index
function env_chooser:get_name_y(i)
    local base = self.pos_y - (2.5 * self.hotbar_spacing)
    return base - (i * 15)
end

-----------------------------
-- Setup env_chooser
-----------------------------

-- setup env_chooser
function env_chooser:setup(theme_options, set_display_name)
    self.set_display_name = set_display_name
    self.theme.slot_opacity = theme_options.slot_opacity
    self.theme.disabled_slot_opacity = theme_options.disabled_slot_opacity
    self.theme.button_layout = theme_options.button_layout
    self.theme.use_shared_set = theme_options.UseSharedSet ~= false
    self.theme.use_basic_set = theme_options.UseBasicSet == true

    self:setup_metrics(theme_options)
    self:load(theme_options)

    self.is_setup = true
end

-- load the ui
function env_chooser:load(theme_options)
    geometry:dispose_surfaces()
    self.layer_theme = theme_options
    prim.create('menu_background')
    prim.set_color('menu_background', 235, 0, 0, 0)
    prim.set_position('menu_background', self:get_name_x(1) - 10, self:get_name_y(4) - 10)
    prim.set_size('menu_background', 290, 180)
    prim.set_visibility('menu_background', false)

    prim.create('menu_highlight')
    prim.set_color('menu_highlight', 170, 101, 70, 41)
    prim.set_position('menu_highlight', self:get_name_x(1) - 10, self:get_name_y(4) - 10)
    prim.set_size('menu_highlight', 290, 15)
    prim.set_visibility('menu_highlight', false)

    prim.create('tooltip_background')
    prim.set_color('tooltip_background', 150, 0, 0, 0)
    prim.set_position('tooltip_background', self:get_name_x(1) - 10, self:get_name_y(4) - 10)
    prim.set_size('tooltip_background', 290, 15)
    prim.set_visibility('tooltip_background', false)

    self.heading = new_text(text_setup)
    setup_text(self.heading,theme_options)
    self.heading:text('Choose Crossbar')
    self.heading:size(theme_options.font_size + 2) -- A: two points larger
    self.heading:color(255,216,112)
    self.heading:hide()

    self.environments = {}
    for i=1,30,1 do
        self.environments[i] = {}
        self.environments[i].name_text = new_text(text_setup)
        setup_text(self.environments[i].name_text, theme_options)
        self.environments[i].name_text:hide()
    end

    self.tooltip = {}
    self.tooltip = new_text(text_setup)
    setup_text(self.tooltip, theme_options)
    self.tooltip:hide()
end

-- Recreate only the chooser layer when opening, after current menu objects.
-- Dispose every prior object first; geometry's destroy unregisters its proxy.
function env_chooser:raise_layer()
    if not self.is_setup then return end
    for _,name in ipairs({'menu_background','menu_highlight','tooltip_background'}) do prim.delete(name) end
    self:load(self.layer_theme)
end

-- setup positions and dimensions for env_chooser
function env_chooser:setup_metrics(theme_options)
    self.hotbar_width = (400 + theme_options.slot_spacing * 9)
    self.pos_x = (windower.get_windower_settings().ui_x_res / 2) - (self.hotbar_width / 2) + theme_options.offset_x
    self.pos_y = (windower.get_windower_settings().ui_y_res - 120) + theme_options.offset_y

    self.slot_spacing = theme_options.slot_spacing

    if theme_options.hide_action_names == true then
        theme_options.hotbar_spacing = theme_options.hotbar_spacing - 10
        self.pos_y = self.pos_y + 10
    end

    self.hotbar_spacing = theme_options.hotbar_spacing
    geometry:set_origin(self.pos_x,self.pos_y,self.pos_x,self.pos_y)
end

-- The chooser and its tooltip move as one, including when already visible.
function env_chooser:move_by(dx,dy)
    if not self.is_setup then return end
    self.pos_x,self.pos_y=self.pos_x+dx,self.pos_y+dy
    geometry:set_origin(self.pos_x,self.pos_y,self.pos_x,self.pos_y,true)
end

function env_chooser:set_anchor(x,bottom)
    if not self.is_setup then return end
    local screen=windower.get_windower_settings()
    local height=39+(self.environment_count or 0)*15
    x=math.max(0,math.min(x,screen.ui_x_res-170))
    bottom=math.max(math.min(height,screen.ui_y_res),math.min(bottom,screen.ui_y_res))
    local next_x=x-150
    local next_y=bottom+2.5*self.hotbar_spacing-5
    self:move_by(next_x-self.pos_x,next_y-self.pos_y)
    self.anchor_x,self.anchor_bottom=x,bottom
    if self.tooltip_name then self:position_tooltip() end
end

function env_chooser:position_tooltip()
    local screen=windower.get_windower_settings()
    local left=self:get_name_x(1)-10
    local bottom=self:get_name_y(0)+5
    local x=left+170+12
    if x+400>screen.ui_x_res then x=left-400-12 end
    x=math.max(0,math.min(x,screen.ui_x_res-400))
    local y=math.max(0,math.min(bottom-218,screen.ui_y_res-218))
    prim.set_position('tooltip_background',x,y)
    prim.set_size('tooltip_background',400,218)
    self.tooltip:pos(x+10,y+5)
end

-- hide_basic: UseBasicSet is off, so Basic is never chosen as a fallback.
function env_chooser:get_default_active_environment(player_hotbar, startup, hide_basic)
    if startup=='job-sub' and player_hotbar.default then return 'default' end
    local names = L{}
    for environment_name, environment in pairs(player_hotbar) do
        names:append(environment_name)
    end
    names:sort()
    for i, name in ipairs(names) do
        local key = kebab_casify(name)
        if (not default_hotbars[key]) and not (hide_basic and key == 'basic') then
            return name
        end
    end
    -- A valid file can contain only fallback sets, without Basic or another
    -- named set. Those are usable too; never hand a nonexistent name to the UI.
    for _, name in ipairs({'default','job-default','all-jobs-default','shared'}) do
        if player_hotbar[name] then return name end
    end
end

-- purpose: 'chooser' (default; Options list and its D-pad) or 'cycle'
-- (L2>L1 / R2>R1). self.visible(key, purpose), set by xivcrossbar, applies
-- per-set visibility (libs/set_visibility); nil = every set listed.
function env_chooser:get_player_environments(player_hotbar, purpose)
    purpose = purpose or 'chooser'
    local environments = L{}
    local non_defaults = L{}
    local default = nil
    local job_default = nil
    local all_jobs_default = nil
    local shared = nil

    for environment_name, environment in pairs(player_hotbar) do
        local kebab_name = kebab_casify(environment_name)
        environment = {key=kebab_name, name=environment.name or environment_name}
        if (kebab_name == 'basic' and self.theme.use_basic_set == false) then
            -- hidden (UseBasicSet off)
        elseif self.visible and not self.visible(kebab_name, purpose) then
            -- hidden (//xb sethide)
        elseif (not default_hotbars[kebab_name]) then
            non_defaults:append(environment)
        elseif (kebab_name == 'default') then
            default = environment
        elseif (kebab_name == 'job-default') then
            job_default = environment
        elseif (kebab_name == 'all-jobs-default') then
            all_jobs_default = environment
        elseif (kebab_name == 'shared') then
            shared = environment
        end
    end

    non_defaults:sort(sortByName)

    if (all_jobs_default ~= nil) then
        environments:append(all_jobs_default)
    end
    if (job_default ~= nil) then
        environments:append(job_default)
    end
    if (default ~= nil) then
        environments:append(default)
    end
    if (shared ~= nil and self.theme.use_shared_set) then
        environments:append(shared)
    end

    for i, environment in ipairs(non_defaults) do
       environments:append(environment)
    end

    environments:append({key=kebab_casify(ADD_NEW_SET), name=ADD_NEW_SET})

    return environments
end

local HIDDEN_SPACE = "​" -- Invisible character for color formatting
local HAIRLINE = " "

function env_chooser:maybe_show_default_sets_tooltip(name, env_count)
    if (default_hotbars[kebab_casify(name)] and kebab_casify(name) ~= 'shared') then
        self.tooltip_name=name
        self:position_tooltip()
        prim.set_visibility('tooltip_background', true)
        local paragraph_1 = 'When an empty space is encountered, we check the same slot\nin the default sets and use the first non-empty action we find.\nWe search in the following order:'
        local paragraph_2 = '                  Default → Job Default → All Jobs Default'
        local paragraph_3 = ''
        local paragraph_4 = 'Defaults are useful for adding actions to multiple crossbar sets,\nbut you shouldn\'t use them directly in gameplay--only to add\nbindings.\\cs(0,255,128)' .. HIDDEN_SPACE .. ' This tip will hide when you change to a different set.'
        if (kebab_casify(name) == 'all-jobs-default') then
            paragraph_2 = '                  Default → Job Default → \\cs(0,128,255)' .. HIDDEN_SPACE .. 'All Jobs Default\\cs(255,255,255)' .. HIDDEN_SPACE
            paragraph_3 = '\\cs(0,128,255)' .. HIDDEN_SPACE .. 'All Jobs Default\\cs(255,255,255)' .. HIDDEN_SPACE .. ' applies to all jobs, and is mainly useful to call\nTrusts or Mounts, send commands to 2-boxed alts, and so\nforth.'
        elseif (kebab_casify(name) == 'job-default') then
            paragraph_2 = '                  Default → \\cs(0,128,255)' .. HIDDEN_SPACE .. 'Job Default\\cs(255,255,255)' .. HIDDEN_SPACE .. ' → All Jobs Default'
            paragraph_3 = '\\cs(0,128,255)' .. HIDDEN_SPACE .. 'Job Default\\cs(255,255,255)' .. HIDDEN_SPACE .. ' applies to your current job, regardless of subjob,\nand is useful for main job abilities you always want on that\njob\'s crossbars.'
        elseif (kebab_casify(name) == 'default') then
            paragraph_2 = '                  \\cs(0,128,255)' .. HIDDEN_SPACE .. 'Default\\cs(255,255,255)' .. HIDDEN_SPACE .. ' → Job Default → All Jobs Default'
            paragraph_3 = '\\cs(0,128,255)' .. HIDDEN_SPACE .. 'Default\\cs(255,255,255)' .. HIDDEN_SPACE .. ' only applies to your current job + subjob combination\nand is mainly useful if you want to have the same abilities in\nseveral crossbar sets for that job + subjob combination.'
        end

        self.tooltip:text(paragraph_1 .. '\n\n' .. paragraph_2 .. '\n\n' .. paragraph_3 .. '\n\n' .. paragraph_4)
        self.tooltip:size(10)
        self.tooltip:show()
    else
        self.tooltip_name=nil
        prim.set_visibility('tooltip_background', false)
        self.tooltip:hide()
    end
end

function env_chooser:temp_hide_default_sets_tooltip()
    prim.set_visibility('tooltip_background', false)
    self.tooltip:hide()
end

function env_chooser:maybe_unhide_default_sets_tooltip()
    -- A: the default-sets tooltip was retired (2026-11-16); nothing to unhide.
end

function env_chooser:show_player_environments(player_hotbar, current_environment, anchor_x, anchor_bottom)
    self.current_environment = current_environment
    self.is_shown = true
    self.should_close_at = os.time()

    local environments = self:get_player_environments(player_hotbar)
    self.environment_count=#environments
    if anchor_x then self:set_anchor(anchor_x,anchor_bottom) end

    for i, environment in ipairs(environments) do
        local index = (#environments - i) + 1 -- put first environment at the top instead of bottom
        local name = self.set_display_name and self.set_display_name(environment.key, environment.name) or environment.name
        if (default_hotbars[environment.key]) then
            -- A: default sets in amber (the set label's colour), not blue.
            -- ALL darker, JOB and JOB/SUB brighter (crossbar_destinations).
            local color = require('crossbar_destinations').cs_for(environment.key)
            self.environments[index].name_text:text(HAIRLINE .. color .. HIDDEN_SPACE .. name)
        elseif (environment.name == ADD_NEW_SET) then
            self.environments[index].name_text:text(HAIRLINE .. '\\cs(0,255,128)' .. HIDDEN_SPACE .. name)
            self.indexof_add_new_set = index
        else
            self.environments[index].name_text:text(HAIRLINE .. '\\cs(255,255,255)' .. HIDDEN_SPACE .. name)
        end
        self.environments[index].name_text:pos(self:get_name_x(index), self:get_name_y(index))
        self.environments[index].name_text:show()
        if (environment.key == current_environment) then
            -- A: no explanatory tooltip for the default sets any more.
            prim.set_position('menu_highlight', self:get_name_x(index) - 10, self:get_name_y(index) - 2)
        end
    end

    local count = #environments
    -- A: no "Choose Crossbar" heading; the background fits the set list.
    prim.set_position('menu_background', self:get_name_x(1) - 10, self:get_name_y(count) - 5)
    prim.set_size('menu_background', 170, 10 + self:get_name_y(0) - self:get_name_y(count))
    if self.heading then self.heading:hide() end
    prim.set_visibility('menu_background', true)

    prim.set_size('menu_highlight', 170, 16)
    prim.set_visibility('menu_highlight', true)
end

function env_chooser:hide_player_environments()
    if not self.is_shown then return end
    if (self.current_environment == kebab_casify(ADD_NEW_SET)) then
        self:accept_text_entry()
    else
        hide_me()
    end
end

function env_chooser:cancel_name_entry()
    self.capturing=false
    self.new_set_name=nil
    require('text_input_guard'):release(windower.send_command)
end

function env_chooser:close()
    hide_me()
end

function env_chooser:accept_text_entry()
    if not self.capturing then self.new_set_name='' end
    self.capturing = true
    require('text_input_guard'):update(true, windower.send_command)
    local index = self.indexof_add_new_set
    local label = HAIRLINE .. '\\cs(0,255,128)' .. HIDDEN_SPACE .. ADD_NEW_SET
    local text_prompt = HAIRLINE .. '\\cs(0,255,128)' .. HIDDEN_SPACE .. '<Enter Set Name>'
    if (self.environments[index].name_text:text() == label) then
        self.new_set_name = ''
        self.environments[index].name_text:text(text_prompt)
    end
end

function env_chooser:send_key(char)
    if (self.capturing) then
        self.new_set_name = self.new_set_name .. char

        local index = self.indexof_add_new_set
        local text_prompt = HAIRLINE .. '\\cs(0,255,128)' .. HIDDEN_SPACE .. self.new_set_name
        self.environments[index].name_text:text(text_prompt)
    end
end

function env_chooser:send_backspace()
    if (self.capturing) then
        self.new_set_name = self.new_set_name:sub(1, -2)

        local text_prompt = ''
        if (self.new_set_name == '') then
            text_prompt = HAIRLINE .. '\\cs(0,255,128)' .. HIDDEN_SPACE .. '<Enter Set Name>'
        else
            text_prompt = HAIRLINE .. '\\cs(0,255,128)' .. HIDDEN_SPACE .. self.new_set_name
        end

        local index = self.indexof_add_new_set
        self.environments[index].name_text:text(text_prompt)
    end
end

function env_chooser:send_escape()
    if (self.capturing) then
        self:clear()
    end
end

function env_chooser:validate_new_set_name()
    local new_name = kebab_casify(self.new_set_name)
    if (new_name == 'default' or new_name == 'job-default' or new_name == 'all-jobs-default' or new_name == 'shared'
        or new_name == 'basic' or new_name == 'main') then
        return false
    end

    for i, environment in pairs(env_chooser.environments) do
        if (new_name == kebab_casify(environment.name)) then
            return false
        end
    end

    return true
end

function env_chooser:get_new_set_name()
    return self.new_set_name
end


function env_chooser:clear()
    if (self.capturing) then
        self.new_set_name = nil
        hide_me()
    end
end

function maybe_hide_me()
    if (env_chooser.should_close_at < os.time()) then
        if (env_chooser.current_environment == kebab_casify(ADD_NEW_SET)) then
            env_chooser:accept_text_entry()
        else
            hide_me()
        end
    end
end

function hide_me()
    env_chooser:cancel_name_entry()
    env_chooser.is_shown = false
    env_chooser.tooltip_name=nil

    for i, environment in pairs(env_chooser.environments) do
        env_chooser.environments[i].name_text:hide()
    end

    prim.set_visibility('menu_background', false)
    prim.set_visibility('menu_highlight', false)
    prim.set_visibility('tooltip_background', false)
    env_chooser.tooltip:hide()
    if env_chooser.heading then env_chooser.heading:hide() end
end

function env_chooser:is_showing()
    return self.is_shown
end

function env_chooser:get_prev_environment(player_hotbar, current_environment)
    local last_was_current = false

    local environments = self:get_player_environments(player_hotbar)
    for i, environment in ipairs(environments) do
        if (last_was_current) then
            return environment.key
        end
        if (environment.key == current_environment) then
            last_was_current = true
        end
    end

    -- if we're here, the current environment is the last in the list so return the first
    return environments[1].key
end

function env_chooser:get_next_environment(player_hotbar, current_environment)
    local prev_name = nil
    local current_is_first = false
    local last_name = nil

    local environments = self:get_player_environments(player_hotbar)
    for i, environment in ipairs(environments) do
        if (environment.key == current_environment) then
            if (prev_name ~= nil) then
                return prev_name
            else
                current_is_first = true
            end
        else
            prev_name = environment.key
        end

        last_name = environment.key
    end

    -- if we're here, the current environment is the first in the last so return the last
    return last_name
end

-- HELPER FUNCTIONS
function sortByName(a, b)
    return a.name < b.name
end

function kebab_casify(str)
    if (str ~= nil) then
        if (type(str) == 'number') then
            return nil
        elseif (str.lower) then
            return str:lower():gsub(' ', '-'):gsub('\'', '')
        else
            return str
        end
    else
        return nil
    end
end

return env_chooser

BHelper.events = {}

local core = nil
local module = nil
local profile = nil
local keybinds = nil
local target = nil
local threat = nil
local timers = nil

local events = CreateFrame('Frame')

function BHelper.events:namespace_init()
    core = BHelper.core
    keybinds = BHelper.keybinds
    target = BHelper.target
    threat = BHelper.threat
    timers = BHelper.timers
end

function BHelper.events:reload()
    module = core.module:get()
    profile = core.profile:get()
end

function BHelper.events:PLAYER_ENTERING_WORLD()
    core:reload()

    timers:create(0.5, function() threat:update() end, 'threat_update', true)
    timers:create(core:get_update_time(), function() core:execute() end, 'main_execute', true)
end

function BHelper.events:SPELLS_CHANGED() timers:create(1, function() keybinds:bind_spells() end, 'spells_update') end

function BHelper.events:UPDATE_MACROS() timers:create(1, function() keybinds:bind_macros() end, 'macros_update') end

function BHelper.events:PLAYER_EQUIPMENT_CHANGED() timers:create(1, function() keybinds:bind_items() end, 'items_update') end

function BHelper.events:UNIT_INVENTORY_CHANGED(unit_id)
    if (unit_id ~= 'player') then return false end
    timers:create(1, function() keybinds:bind_items() end, 'items_update')
end

function BHelper.events:ACTIVE_TALENT_GROUP_CHANGED() timers:create(1, function() core:reload() end, 'reload') end

function BHelper.events:PLAYER_TARGET_CHANGED() target._name = (UnitName('target')) or '' end

function BHelper.events:PLAYER_REGEN_DISABLED() if (profile.combat_start) then profile:combat_start() end end

function BHelper.events:PLAYER_REGEN_ENABLED() if (profile.combat_stop) then profile:combat_stop() end end

function BHelper.events:UNIT_SPELLCAST_START(unit_id, spellName)
    if (unit_id ~= 'player') then return end
    if (profile.spell_cast_start) then profile:spell_cast_start(spellName) end
end

function BHelper.events:UNIT_SPELLCAST_SUCCEEDED(unit_id, spellName)
    if (unit_id ~= 'player') then return end
    if (profile.spell_cast_succeeded) then profile:spell_cast_succeeded(spellName) end
end

local function init()
    events:SetScript('OnEvent', function(_, event, ...) BHelper.events[event](BHelper.events, ...) end)

    events:RegisterEvent('PLAYER_ENTERING_WORLD')

    events:RegisterEvent('ACTIVE_TALENT_GROUP_CHANGED')
    events:RegisterEvent('PLAYER_TARGET_CHANGED')
    events:RegisterEvent('SPELLS_CHANGED')
    events:RegisterEvent('UPDATE_MACROS')
    events:RegisterEvent('PLAYER_EQUIPMENT_CHANGED')
    events:RegisterEvent('UNIT_INVENTORY_CHANGED')

    events:RegisterEvent('PLAYER_REGEN_DISABLED')
    events:RegisterEvent('PLAYER_REGEN_ENABLED')

    events:RegisterEvent('UNIT_SPELLCAST_START')
    events:RegisterEvent('UNIT_SPELLCAST_SUCCEEDED')
end
init()

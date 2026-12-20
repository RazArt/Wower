local _, BH = ...

local events = CreateFrame('Frame')

function BH.events:PLAYER_ENTERING_WORLD()
    BH.core:reload()

    BH.timers:create(0.5, function() BH.threat:update() end, 'threat_update', true)
    BH.timers:create(BH.core:get_update_time(), function() BH.core:execute() end, 'main_execute', true)
end

function BH.events:SPELLS_CHANGED() BH.timers:create(1, function() BH.keybinds:bind_spells() end, 'spells_update') end

function BH.events:UPDATE_MACROS() BH.timers:create(1, function() BH.keybinds:bind_macros() end, 'macros_update') end

function BH.events:PLAYER_EQUIPMENT_CHANGED()
    BH.timers:create(1, function() BH.keybinds:bind_items() end, 'items_update')
end

function BH.events:UNIT_INVENTORY_CHANGED(unit_id)
    if (unit_id ~= 'player') then return false end
    BH.timers:create(1, function() BH.keybinds:bind_items() end, 'items_update')
end

function BH.events:ACTIVE_TALENT_GROUP_CHANGED() BH.timers:create(1, function() BH.core:reload() end, 'reload') end

function BH.events:PLAYER_TARGET_CHANGED() BH.target._name = (UnitName('target')) or '' end

function BH.events:PLAYER_REGEN_DISABLED()
    if (BH.core.profile:get().combat_start) then BH.core.profile:get():combat_start() end
end

function BH.events:PLAYER_REGEN_ENABLED()
    if (BH.core.profile:get().combat_stop) then BH.core.profile:get():combat_stop() end
end

function BH.events:UNIT_SPELLCAST_START(unit_id, spellName)
    if (unit_id ~= 'player') then return end
    if (BH.core.profile:get().spell_cast_start) then BH.core.profile:get():spell_cast_start(spellName) end
end

function BH.events:UNIT_SPELLCAST_SUCCEEDED(unit_id, spellName)
    if (unit_id ~= 'player') then return end
    if (BH.core.profile:get().spell_cast_succeeded) then BH.core.profile:get():spell_cast_succeeded(spellName) end
end

local function init()
    events:SetScript('OnEvent', function(_, event, ...) BH.events[event](BH.events, ...) end)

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

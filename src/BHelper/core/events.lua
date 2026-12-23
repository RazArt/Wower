local _, BH = ...

local events = CreateFrame('Frame')

function BH.events:PLAYER_LOGIN()
    BH.core:reload()

    BH.timers:create(BH.UPDATE_TIME, function() BH.threat:update() end, 'threat_update', true)
    BH.timers:create(BH.UPDATE_TIME, function() BH.core:execute() end, 'main_execute', true)
end

function BH.events:test(name, time) print(name, time, 'TESTERasd') end

function BH.events:ACTIVE_TALENT_GROUP_CHANGED() BH.timers:create(1, function() BH.core:reload() end, 'reload') end

function BH.events:SPELLS_CHANGED() BH.timers:create(1, function() BH.keybinds:bind_spells() end, 'spells_update') end

function BH.events:UPDATE_MACROS() BH.timers:create(1, function() BH.keybinds:bind_macros() end, 'macros_update') end

function BH.events:PLAYER_EQUIPMENT_CHANGED()
    BH.timers:create(1, function() BH.keybinds:bind_items() end, 'items_update')
end

function BH.events:UNIT_INVENTORY_CHANGED(unit_id)
    if (unit_id ~= 'player') then return false end
    BH.timers:create(1, function() BH.keybinds:bind_items() end, 'items_update')
end

function BH.events:PLAYER_TARGET_CHANGED() BH.target:reload() end

function BH.events:PLAYER_REGEN_DISABLED() BH.core.action:execute('combat_start') end

function BH.events:PLAYER_REGEN_ENABLED() BH.core.action:execute('combat_stop') end

function BH.events:UNIT_SPELLCAST_START(unit_id, spellName)
    if (unit_id ~= 'player') then return end
    BH.core.action:execute('spell_cast_start', spellName)
end

function BH.events:UNIT_SPELLCAST_SUCCEEDED(unit_id, spellName)
    if (unit_id ~= 'player') then return end
    BH.core.action:execute('spell_cast_succeeded', spellName)
end

function BH.events:CHAT_MSG_ADDON(...)
    local addon, message = ...
    if (addon == 'DBMv4-Pizza') then
        local time, name = strsplit("\t", message)
        if (name == DBM_CORE_L.TIMER_PULL) then BH.timers:create(time, _, 'dbm_pull') end
    end
end

local function init()
    events:SetScript('OnEvent', function(_, event, ...) BH.events[event](BH.events, ...) end)

    events:RegisterEvent('PLAYER_LOGIN')

    events:RegisterEvent('ACTIVE_TALENT_GROUP_CHANGED')

    events:RegisterEvent('SPELLS_CHANGED')
    events:RegisterEvent('UPDATE_MACROS')
    events:RegisterEvent('PLAYER_EQUIPMENT_CHANGED')
    events:RegisterEvent('UNIT_INVENTORY_CHANGED')

    events:RegisterEvent('PLAYER_TARGET_CHANGED')

    events:RegisterEvent('PLAYER_REGEN_DISABLED')
    events:RegisterEvent('PLAYER_REGEN_ENABLED')

    events:RegisterEvent('UNIT_SPELLCAST_START')
    events:RegisterEvent('UNIT_SPELLCAST_SUCCEEDED')

    events:RegisterEvent('CHAT_MSG_ADDON')
end
init()

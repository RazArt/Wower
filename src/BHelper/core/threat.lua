local _, BH = ...

local threat_list = {}
local units_id = {{}, {}}

function BH.threat:count() return list_count end

function BH.threat:tank_guid() return (threat_list[1]) and threat_list[1].guid or '' end

function BH.threat:dd_guid() return (threat_list[2]) and threat_list[2].guid or '' end

function BH.threat:dd_threat_pct() return (threat_list[2]) and threat_list[2].threat_pct or 0 end

function BH.threat:threat_difference()
    if (not threat_list[1]) then return 0 end
    if (not threat_list[2]) then return threat_list[1].threat end

    return (threat_list[1].threat - threat_list[2].threat)
end

function BH.threat:update()
    if (#threat_list > 0) then
        for i = #threat_list, 1, -1 do BH.pool:release(threat_list[i], 'threat', true) end
        wipe(threat_list)
    end

    if (not BH.player:on_combat()) then return false end
    if (not BH.player:can_target_attack()) then return false end

    local is_party = GetNumPartyMembers() > 0
    local is_raid = GetNumRaidMembers() > 0
    if ((not is_party) and (not is_raid)) then return false end

    local units_id = (is_raid) and units_id[2] or units_id[1]
    for i = 1, #units_id do
        if (UnitExists(units_id[i])) then
            local _, _, threat_pct, _, threat = UnitDetailedThreatSituation(units_id[i], 'target')
            if ((threat_pct) and (threat)) then
                if threat < 0 then threat = threat + 410065408 end

                local unit_info = BH.pool:fetch('threat')
                unit_info.guid = UnitGUID(units_id[i])
                unit_info.threat_pct = threat_pct
                unit_info.threat = threat / 100
                threat_list[#threat_list + 1] = unit_info
            end
        end
    end

    if (#threat_list > 1) then table.sort(threat_list, function(a, b) return a.threat > b.threat end) end

    -- print('-------')
    -- for i = 1, #threat_list do
    --     if ((threat_list[i]) and (threat_list[i].guid) and (threat_list[i].threat)) then
    --         print(i, threat_list[i].guid, threat_list[i].threat,
    --               (threat_list[i].guid == BH.player.guid()) and '<<<<<<<<<<<< YOU' or '')
    --     end
    -- end
    -- print(BH.player:has_stable_threat())
end

local function init()
    table.insert(units_id[1], 'player')
    table.insert(units_id[1], 'pet')
    for i = 1, 4 do
        table.insert(units_id[1], format('party%d', (i <= 4) and i or (i - 4)))
        table.insert(units_id[1], format('partypet%d', (i <= 4) and i or (i - 4)))
    end

    for i = 1, 40 do
        table.insert(units_id[2], format('raid%d', (i <= 40) and i or (i - 40)))
        table.insert(units_id[2], format('raidpet%d', (i <= 40) and i or (i - 40)))
    end
end
init()

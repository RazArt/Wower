local _, BH = ...

local name, guid, class

function BH.player:name()
    if (name) then return name end
    name = UnitName('player')
    return name
end

function BH.player:guid()
    if (guid) then return guid end
    guid = UnitGUID('player')
    return guid
end

function BH.player:class()
    if (class) then return class end
    class = select(2, UnitClass('player')):lower()
    return class
end

function BH.player:spec() return (GetActiveTalentGroup()) or 1 end

function BH.player:level() return (UnitLevel('player')) or 1 end

function BH.player:alive() return (not UnitIsDeadOrGhost('player')) and true or false end

function BH.player:on_combat() return (UnitAffectingCombat('player')) and true or false end

function BH.player:moving() return (GetUnitSpeed('player') > 0) and true or false end

function BH.player:has_control() return (HasFullControl()) and true or false end

function BH.player:health() return UnitHealth('player') or 0 end

function BH.player:mana() return UnitMana('player') or 0 end

function BH.player:health_max() return UnitHealthMax('player') or 0 end

function BH.player:mana_max() return UnitManaMax('player') or 0 end

function BH.player:health_on_percent() return BH.player:health() / BH.player:health_max() * 100 end

function BH.player:mana_on_percent() return BH.player:mana() / BH.player:mana_max() * 100 end

function BH.player:power() return UnitPower('player') or 0 end

function BH.player:power_max() return UnitPowerMax('player') or 0 end

function BH.player:has_combo_points(count) return (GetComboPoints('player', 'target') >= count) end

function BH.player:aura(aura, cast_by_player) return BH.auras:get('player', aura, cast_by_player) end

function BH.player:aura_count(aura, cast_by_player) return select(2, BH.auras:get('player', aura, cast_by_player)) end

function BH.player:knows_spell(spellname) return (GetSpellInfo(spellname)) and true or false end

function BH.player:form(required_form)
    required_form = ((required_form) and (type(required_form) == 'string')) and required_form:lower() or ''

    local index = GetShapeshiftForm()
    if (index == 0) then return false end
    local player_form = select(2, GetShapeshiftFormInfo(index))
    player_form = (player_form) and player_form:lower() or ''

    return (required_form == player_form)
end

function BH.player:can_target_attack()
    if (not BH.player:alive()) then return false end
    if (not BH.target:exist()) then return false end
    if (not BH.target:alive()) then return false end
    if (not BH.target:is_enemy()) then return false end

    if (BH.target:aura('Спячка') > 0) then return false end
    if (BH.target:aura('Смерч') > 0) then return false end
    if (BH.target:aura('Превращение') > 0) then return false end
    if (BH.target:aura('Страх') > 0) then return false end
    if (BH.target:aura('Ослепление') > 0) then return false end

    if (BH.target:name() == 'Малый слизнюк') then return false end
    -- if (BH.target:name() == 'Дарнаван') then return false end
    -- if (BH.target:name() == 'Большой слизнюк') then return false end
    -- if (BH.target:name() == 'Темное ядро') then return false end
    -- if (((BH.target:name() == 'Принц Валанар') or
    --     (BH.target:name() == 'Принц Келесет') or
    --     (BH.target:name() == 'Принц Талдарам')) and (BH.target:health() == 1) and
    --     (player:aura('Перенаправление') == 0)) then return false end

    return true
end

function BH.player:can_cast(spellname, melee_only, check_time)
    if (not BH.player:alive()) then return false end
    if (not IsUsableSpell(spellname)) then return false end
    if (BH.player:spell_is_targeting()) then return false end
    if ((melee_only) and (not BH.player:check_melee_range())) then return false end
    if (BH.player:check_cast()) then return false end
    if (BH.player:check_spell_cooldown(spellname, check_time)) then return false end
    if ((BH.player:moving()) and (BH.player:spell_casttime(spellname) > 0)) then return false end
    return true
end

function BH.player:can_cast_on_enemy(spellname, check_time)
    if (not BH.player:can_cast(spellname, false, check_time)) then return false end
    if (not BH.player:can_target_attack()) then return false end
    if (not BH.player:check_spell_range(spellname)) then return false end
    return true
end

-- function BH.player:can_cast_on_friend(spellname, unit_id, check_time)
--     unit_id = unit_id or 'target'
--     if (not player:can_cast(spellname, false, check_time)) then return false end
--     if (not UnitExists(unit_id)) then return false end
--     if (UnitIsDeadOrGhost(unit_id)) then return false end
--     if (not UnitCanAssist('player', unit_id)) then return false end
--     if (not player:check_spell_range(spellname, unit_id)) then return false end
--     return true
-- end

function BH.player:can_cast_on_point(spellname, check_time)
    if (not BH.player:can_cast(spellname, false, check_time)) then return false end
    if (not UnitExists('mouseover')) then return false end
    if (BH.player:moving()) then return false end
    if (IsMouseButtonDown('RightButton')) then return false end
    if (IsMouseButtonDown('LeftButton')) then return false end
    if (IsMouseButtonDown('MiddleButton')) then return false end
    return true
end

function BH.player:spell_is_targeting() return (SpellIsTargeting()) and true or false end

function BH.player:check_spell_range(spellname, unit_id)
    unit_id = unit_id or 'target'
    return (IsSpellInRange(spellname, unit_id) == 1) and true or false
end

local melee_spells = {}
melee_spells['deathknight'] = 'Удар чумы'
melee_spells['druid'] = 'Цапнуть'
melee_spells['hunter'] = 'Укус мангуста'
melee_spells['mage'] = ''
melee_spells['paladin'] = ''
melee_spells['priest'] = ''
melee_spells['rogue'] = 'Коварный удар'
melee_spells['shaman'] = ''
melee_spells['warlock'] = ''
melee_spells['warrior'] = 'Раскол брони'
function BH.player:check_melee_range() return BH.player:check_spell_range(melee_spells[BH.player:class()]) end

function BH.player:spell_casttime(spellname)
    local castTime = select(7, GetSpellInfo(spellname))
    return (castTime > 0) and (castTime / 1000) or 0
end

function BH.player:spell_cooldown(spellname)
    local start, duration = GetSpellCooldown(spellname)
    if (not start) or (start == 0) then return 0 end
    return start + duration - GetTime() - 0.2
end

function BH.player:check_spell_cooldown(spellname, check_time)
    check_time = check_time or 0
    return (BH.player:spell_cooldown(spellname) > check_time) and true or false
end

function BH.player:check_cast()
    local time = select(6, UnitCastingInfo('player'))
    if (time) then return (time / 1000 - GetTime() - 0.2 > 0) and true or false end
    local time = select(6, UnitChannelInfo('player'))
    if (time) then return (time / 1000 - GetTime() - 0.2 > 0) and true or false end
    return false
end

function BH.player:check_glyph(glyph_name)
    for i = 1, GetNumGlyphSockets() do
        local spell = select(3, GetGlyphSocketInfo(i))
        if ((spell) and (GetSpellInfo(spell) == glyph_name)) then return true end
    end
    return false
end

function BH.player:can_use_item(item)
    if (BH.player:item_count(item) == 0) then return false end
    if (BH.player:check_item_cooldown(item)) then return false end
    if (not GetItemSpell(item)) then return false end
    return true
end

function BH.player:item_count(item) return GetItemCount(item) end

function BH.player:item_name(slot)
    -- INVSLOT_AMMO
    -- INVSLOT_HEAD
    -- INVSLOT_NECK
    -- INVSLOT_SHOULDER
    -- INVSLOT_BODY
    -- INVSLOT_CHEST
    -- INVSLOT_WAIST
    -- INVSLOT_LEGS
    -- INVSLOT_FEET
    -- INVSLOT_WRIST
    -- INVSLOT_HAND
    -- INVSLOT_FINGER1
    -- INVSLOT_FINGER2
    -- INVSLOT_TRINKET1
    -- INVSLOT_TRINKET2
    -- INVSLOT_BACK
    -- INVSLOT_MAINHAND
    -- INVSLOT_OFFHAND
    -- INVSLOT_RANGED
    -- INVSLOT_TABARD

    local item = GetInventoryItemID('player', slot)
    if (not item) then return '' end
    return GetItemInfo(item)
end

function BH.player:check_item_cooldown(item)
    local start, duration = GetItemCooldown(item)
    if ((not start) or (start == 0)) then return false end
    return (start + duration - GetTime() - 0.2 > 0) and true or false
end

function BH.player:is_equipped_item(item) return (IsEquippedItem(item)) and true or false end

function BH.player:is_equipped_type(type) return (IsEquippedItemType(type)) and true or false end

function BH.player:equip_set(equip_name) return UseEquipmentSet(equip_name) end

function BH.player:has_safety_threat(limit)
    limit = limit or 85

    if (not BH.target:exist()) then return true end
    if (not BH.player:in_party_or_raid()) then return true end
    if (not BH.target:should_evade()) then return true end
    if (BH.threat:tank_guid() == BH.player:guid()) then return false end
    if ((BH.threat:dd_guid() == BH.player:guid()) and (BH.threat:dd_threat_pct() >= limit)) then return false end
    if (BH.threat:threat_difference() <= 100000) then return false end
    return true
end

function BH.player:has_stable_threat(limit)
    limit = limit or 80

    if (not BH.target:exist()) then return true end
    if (not BH.player:in_party_or_raid()) then return true end
    if (BH.threat:tank_guid() ~= BH.player:guid()) then return false end
    if (BH.threat:dd_threat_pct() >= limit) then return false end
    if (BH.threat:threat_difference() <= 300000) then return false end
    return true
end

function BH.player:has_heroism_buff()
    return ((BH.player:aura('Героизм') > 0) or (BH.player:aura('Жажда крови') > 0)) and true or false
end

function BH.player:is_burst() return ((BH.player:has_heroism_buff()) or (BH.target:is_boss())) and true or false end

function BH.player:is_mounted() return IsMounted() end

function BH.player:location_is_icc() return (GetCurrentMapAreaID() == 605) and true or false end

function BH.player:in_party_or_raid() return ((GetNumPartyMembers() > 0) or (GetNumRaidMembers() > 0)) and true or false end

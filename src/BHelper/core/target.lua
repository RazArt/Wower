local _, BH = ...

local exists, name, guid, id, is_player, is_boss, should_evade

function BH.target:reload()
    exists = (UnitExists('target')) and true or false

    name = (UnitName('target')) and (UnitName('target'):lower()) or ''

    guid = (UnitGUID('target')) or ''

    id = 0
    if ((guid ~= '') and (tonumber(guid:sub(5, 5), 16) % 8 == 3)) then id = tonumber(guid:sub(-10, -7), 16) end

    is_player = (UnitIsPlayer('target')) and true or false

    is_boss = ((UnitClassification('target') == 'worldboss') or (UnitLevel('target') == -1)) and true or false

    should_evade = true
    if (string.find(name, 'манекен')) then should_evade = false end
    if (name == 'Кровавая королева Лана\'тель') then should_evade = false end
    if (name == 'Леди Смертный Шепот') then should_evade = false end
end

function BH.target:exist() return exists end

function BH.target:name() return name end

function BH.target:guid() return guid end

function BH.target:id() return id end

function BH.target:alive() return (not UnitIsDeadOrGhost('target')) and true or false end

function BH.target:on_combat() return (UnitAffectingCombat('target')) and true or false end

function BH.target:moving() return (GetUnitSpeed('target') > 0) and true or false end

function BH.target:health() return UnitHealth('target') or 0 end

function BH.target:mana() return UnitMana('target') or 0 end

function BH.target:health_max() return UnitHealthMax('target') or 0 end

function BH.target:mana_max() return UnitManaMax('target') or 0 end

function BH.target:health_on_percent() return UnitHealth('target') / UnitHealthMax('target') * 100 end

function BH.target:mana_on_percent() return UnitMana('target') / UnitManaMax('target') * 100 end

function BH.target:power() return UnitPower('target') or 0 end

function BH.target:power_max() return UnitPowerMax('target') or 0 end

function BH.target:aura(aura, cast_by_player) return BH.auras:get('target', aura, cast_by_player) end

function BH.target:aura_count(aura, cast_by_player) return select(2, BH.auras:get('target', aura, cast_by_player)) end

function BH.target:is_enemy() return (UnitCanAttack('player', 'target')) and true or false end

function BH.target:is_friend() return (UnitCanAssist('player', 'target')) and true or false end

function BH.target:is_player() return is_player end

function BH.target:is_boss() return is_boss end

function BH.target:should_evade() return should_evade end

function BH.target:me_on_target()
    if (not BH.target:is_enemy()) then return false end
    return UnitIsUnit('targettarget', 'player')
end

function BH.target:check_cast(spellname)
    if (spellname) then
        return ((spellname == UnitCastingInfo('target')) or (spellname == UnitChannelInfo('target'))) and true or false
    else
        return ((UnitCastingInfo('target')) or (UnitChannelInfo('target'))) and true or false
    end
end

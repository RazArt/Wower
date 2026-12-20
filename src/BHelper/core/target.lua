local _, BH = ...

function BH.target:exist() return (UnitExists('target')) and true or false end

function BH.target:name() return BH.target._name end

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

function BH.target:is_player() return (UnitIsPlayer('target')) and true or false end

function BH.target:is_boss()
    return ((UnitClassification('target') == 'worldboss') or (UnitLevel('target') == -1)) and true or false
end

function BH.target:should_evade()
    if (string.find(BH.target:name():lower(), 'манекен')) then return false end
    if (BH.target:name() == 'Кровавая королева Лана\'тель') then return false end
    if (BH.target:name() == 'Леди Смертный Шепот') then return false end
    return true
end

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

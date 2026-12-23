local _, BH = ...
local vars = nil

local multiple_attack = false

function BH.modules.warrior:init() end

function BH.modules.warrior:macros()
    BH.macros:create('Деморализующий крик',
                     '#showtooltip Деморализующий крик\n/bh tv demoralizing_shout')
    BH.keybinds:place_macro('Деморализующий крик', 41)

    BH.macros:create('Боевой крик', '#showtooltip Боевой крик\n/bh tv battle_shout')
    BH.keybinds:place_macro('Боевой крик', 42)

    BH.macros:create('Командирский крик',
                     '#showtooltip Командирский крик\n/bh tv commanding_shout')
    BH.keybinds:place_macro('Командирский крик', 43)

    BH.macros:create('Возмездие',
                     '#showtooltip Возмездие\n/cast [stance:2/3] Боевая стойка\n/cast [stance:1] Возмездие') -- 96 24
end

function BH.modules.warrior:execute()
    if (not multiple_attack) then
        if (BH.player:can_cast('Удар героя')) then BH.keybinds:show_attack('Удар героя') end
    else
        if (BH.player:can_cast('Рассекающий удар')) then
            BH.keybinds:show_attack('Рассекающий удар')
        end
    end

    if ((BH.target:check_cast()) and (vars.silence)) then
        if (BH.player:can_cast_on_enemy('Зуботычина')) then
            return BH.keybinds:show_spell('Зуботычина')
        end
        if (BH.player:can_cast_on_enemy('Удар щитом')) then
            return BH.keybinds:show_spell('Удар щитом')
        end
    end
end

function BH.modules.warrior.default:init()
    vars = self.vars

    self.settings.usable_equip = 'DPS'

    if (not vars.battle_shout) then vars.battle_shout = false end
    if (not vars.commanding_shout) then vars.commanding_shout = false end
    if (not vars.demoralizing_shout) then vars.demoralizing_shout = false end
end

function BH.modules.warrior.default:macros()
    BH.macros:create('Рывок',
                     '#showtooltip\n/cast [noharm]Вмешательство;[stance:2]Рывок;Перехват')
    BH.macros:create('Глухая оборона',
                     '#showtooltip Глухая оборона\n/cast [stance:1/3] Оборонительная стойка\n/cast Глухая оборона')
end

function BH.modules.warrior.default:place()
    BH.keybinds:place_spell('Устрашающий крик', 85)
    BH.keybinds:place_spell('Деморализующий крик', 86)
    BH.keybinds:place_spell('Вихрь', 87)
    BH.keybinds:place_spell('Кровожадность', 88)
    BH.keybinds:place_spell('Мощный удар', 89)
    BH.keybinds:place_spell('Казнь', 90)
    BH.keybinds:place_spell('Кровавая ярость', 91)
    BH.keybinds:place_spell('Ярость берсерка', 92)
    if (BH.player:knows_spell('Берсерк(Расовая)')) then
        BH.keybinds:place_spell('Берсерк(Расовая)', 93)
    end
    if (BH.player:knows_spell('Кровавое неистовство(Расовая)')) then
        BH.keybinds:place_spell('Кровавое неистовство(Расовая)', 93)
    end
    BH.keybinds:place_spell('Жажда смерти', 94)
    BH.keybinds:place_spell('Безрассудство', 95)
    BH.keybinds:place_macro('Рывок', 15)
    BH.keybinds:place_spell('Раскол брони', 16)
    BH.keybinds:place_spell('Зуботычина', 17)
    BH.keybinds:place_spell('Сокрушительный бросок', 18)
    BH.keybinds:place_spell('Безудержное восстановление', 19)
    BH.keybinds:place_spell('Боевой крик', 20)
    BH.keybinds:place_spell('Командирский крик', 21)
    BH.keybinds:place_macro('Глухая оборона', 23)
    BH.keybinds:place_macro('Возмездие', 24)
end

function BH.modules.warrior.default:rotation_single()
    multiple_attack = false
    return self:rotation()
end

function BH.modules.warrior.default:rotation_multiple()
    multiple_attack = true
    return self:rotation()
end

function BH.modules.warrior.default:rotation()
    if ((BH.player:health_on_percent() < 40) and (BH.player:spell_cooldown('Глухая оборона') == 0)) then
        if ((not BH.player:form('Оборонительная стойка')) and
            (BH.player:can_cast('Оборонительная стойка'))) then
            return BH.keybinds:show_additional_spell('Оборонительная стойка')
        end
        if (not BH.player:is_equipped_type('Щиты')) then BH.player:equip_set('TANK') end
        return BH.keybinds:show_spell('Глухая оборона')
    end

    if ((BH.target:me_on_target()) and (BH.player:spell_cooldown('Возмездие') == 0)) then
        if ((not BH.player:form('Боевая стойка')) and (BH.player:can_cast('Боевая стойка'))) then
            return BH.keybinds:show_additional_spell('Боевая стойка')
        end
        return BH.keybinds:show_spell('Возмездие')
    end

    if (BH.player:is_equipped_type('Щиты')) then BH.player:equip_set('DPS') end

    -- if (BH.player:check_glyph('Символ сокрушительного броска') and (BH.target:is_boss()) and
    --     (BH.target:aura('Сокрушительный бросок') == 0) and
    --     (BH.player:can_cast_on_enemy('Сокрушительный бросок'))) then
    --     return BH.keybinds:show_spell('Сокрушительный бросок')
    -- end

    if ((not BH.player:form('Стойка берсерка')) and (BH.player:can_cast('Стойка берсерка'))) then
        return BH.keybinds:show_spell('Стойка берсерка')
    end

    if ((BH.player:health_on_percent() < 30) and
        (BH.player:can_cast('Безудержное восстановление'))) then
        return BH.keybinds:show_spell('Безудержное восстановление')
    end

    if ((BH.target:aura('Раскол брони') > 0) and (BH.target:aura('Раскол брони') <= 2) and
        (BH.player:can_cast_on_enemy('Раскол брони'))) then
        return BH.keybinds:show_spell('Раскол брони')
    end

    if (BH.player:power() <= 30) then
        if (BH.player:can_cast('Ярость берсерка')) then
            return BH.keybinds:show_spell('Ярость берсерка')
        end
        if (BH.player:can_cast('Кровавая ярость')) then
            return BH.keybinds:show_spell('Кровавая ярость')
        end
    end

    if ((BH.player:is_burst()) and (not self.burst_cooldown)) then
        local item = BH.player:item_name(INVSLOT_HAND)
        if ((BH.player:is_equipped_item(item)) and (BH.player:can_use_item(item))) then
            BH.keybinds:show_item(item)
        end

        local item = BH.player:item_name(INVSLOT_TRINKET1)
        if ((BH.player:is_equipped_item(item)) and (BH.player:can_use_item(item))) then
            BH.keybinds:show_item(item)
        end

        local item = BH.player:item_name(INVSLOT_TRINKET2)
        if ((BH.player:is_equipped_item(item)) and (BH.player:can_use_item(item))) then
            BH.keybinds:show_item(item)
        end

        if ((BH.player:can_cast('Безрассудство'))) then
            return BH.keybinds:show_spell('Безрассудство')
        end

        if ((BH.player:can_cast('Жажда смерти'))) then
            return BH.keybinds:show_spell('Жажда смерти')
        end

        if (BH.player:can_cast('Берсерк(Расовая)')) then
            return BH.keybinds:show_spell('Берсерк(Расовая)')
        end

        if (BH.player:can_cast('Кровавое неистовство(Расовая)')) then
            return BH.keybinds:show_spell('Кровавое неистовство(Расовая)')
        end
    end

    if (BH.player:can_cast_on_enemy('Кровожадность')) then
        return BH.keybinds:show_spell('Кровожадность')
    end

    if ((not BH.player:can_cast_on_enemy('Кровожадность', 1.5)) and
        (BH.player:aura('Сокрушить!') > 0) and (BH.player:can_cast_on_enemy('Мощный удар'))) then
        return BH.keybinds:show_spell('Мощный удар')
    end

    if ((BH.target:name() ~= 'Принц Келесет') and (BH.player:can_cast('Вихрь', true))) then
        return BH.keybinds:show_spell('Вихрь')
    end

    if ((BH.target:aura('Деморализующий крик') < 2) and (vars.demoralizing_shout) and
        (BH.player:can_cast('Деморализующий крик', true))) then
        return BH.keybinds:show_spell('Деморализующий крик')
    end

    if ((BH.player:aura('Боевой крик') == 0) and
        (BH.player:aura('Благословение могущества') == 0) and
        (BH.player:aura('Великое благословение могущества') == 0) and (vars.battle_shout) and
        (BH.player:can_cast('Боевой крик'))) then return BH.keybinds:show_spell('Боевой крик') end

    if ((BH.player:aura('Командирский крик') == 0) and (vars.commanding_shout) and
        (BH.player:can_cast('Командирский крик'))) then
        return BH.keybinds:show_spell('Командирский крик')
    end

    if ((not BH.player:can_cast_on_enemy('Кровожадность', 1.5)) and
        (not BH.player:can_cast('Вихрь', true, 1.5)) and (BH.player:can_cast_on_enemy('Казнь'))) then
        return BH.keybinds:show_spell('Казнь')
    end

    if ((not BH.player:can_cast_on_enemy('Кровожадность', 1)) and
        (not BH.player:can_cast('Вихрь', true, 1)) and -- (BH.target:aura_count('Раскол брони') < 5) and
    (BH.player:can_cast_on_enemy('Раскол брони'))) then
        return BH.keybinds:show_spell('Раскол брони')
    end
end

function BH.modules.warrior.proto:init()
    vars = self.vars

    self.settings.usable_equip = 'TANK'

    if (not vars.battle_shout) then vars.battle_shout = false end
    if (not vars.commanding_shout) then vars.commanding_shout = false end
    if (not vars.demoralizing_shout) then vars.demoralizing_shout = false end
end

function BH.modules.warrior.proto:macros()
    -- BH.macros:create('Рывок',
    --               '#showtooltip\n/cast [stance:2] Боевая стойка\n/cast [noharm]Вмешательство; Рывок; Перехват\n/cast [stance:1] Оборонительная стойка')
    BH.macros:create('Рывок',
                     '#showtooltip\n/cast [noharm]Вмешательство; Рывок; Перехват', 15)
    BH.macros:create('Провокация',
                     '#showtooltip\n/cast [stance:1/3] Оборонительная стойка\n/cast Провокация\n/cast Дразнящий удар')
end

function BH.modules.warrior.proto:place()
    -- BH.keybinds:place_spell('Дразнящий удар', 97)
    BH.keybinds:place_spell('Вызывающий крик', 97)
    BH.keybinds:place_spell('Удар грома', 98)
    BH.keybinds:place_spell('Мощный удар щитом', 99)
    BH.keybinds:place_spell('Реванш', 100)
    BH.keybinds:place_spell('Сокрушение', 101)
    BH.keybinds:place_spell('Ударная волна', 102)
    BH.keybinds:place_spell('Деморализующий крик', 103)
    BH.keybinds:place_spell('Глухая оборона', 105)
    BH.keybinds:place_spell('Ни шагу назад', 106)
    BH.keybinds:place_spell('Блок щитом', 107)
    BH.keybinds:place_spell('Отражение заклинания', 108)
    BH.keybinds:place_macro('Рывок', 15)
    BH.keybinds:place_spell('Провокация', 16)
    BH.keybinds:place_spell('Удар щитом', 17)
    BH.keybinds:place_spell('Героический бросок', 18)
    BH.keybinds:place_spell('Бдительность', 19)
    BH.keybinds:place_spell('Безудержное восстановление', 20)
    BH.keybinds:place_spell('Боевой крик', 21)
    BH.keybinds:place_spell('Командирский крик', 22)
    BH.keybinds:place_spell('Кровавая ярость', 23)
    BH.keybinds:place_macro('Возмездие', 24)
end

function BH.modules.warrior.proto:rotation_single()
    multiple_attack = false
    return self:rotation()
end

function BH.modules.warrior.proto:rotation_multiple()
    multiple_attack = true
    return self:rotation()
end

function BH.modules.warrior.proto:rotation()
    if (not BH.player:is_equipped_type('Щиты')) then BH.player:equip_set('TANK') end

    if ((not BH.player:form('Оборонительная стойка')) and
        (BH.player:can_cast('Оборонительная стойка'))) then
        return BH.keybinds:show_additional_spell('Оборонительная стойка')
    end

    if ((BH.player:health_on_percent() < 10) and BH.player:can_cast('Глухая оборона')) then
        return BH.keybinds:show_spell('Глухая оборона')
    end

    if ((BH.player:health_on_percent() < 20) and BH.player:can_cast('Ни шагу назад')) then
        return BH.keybinds:show_spell('Ни шагу назад')
    end

    if ((BH.player:health_on_percent() < 20) and
        BH.player:can_cast('Безудержное восстановление')) then
        return BH.keybinds:show_spell('Безудержное восстановление')
    end

    if ((BH.target:aura('Раскол брони') > 0) and (BH.target:aura('Раскол брони') <= 2) and
        (BH.player:can_cast_on_enemy('Сокрушение'))) then
        return BH.keybinds:show_spell('Сокрушение')
    end

    if (BH.player:power() <= 30) then
        if (BH.player:can_cast('Ярость берсерка')) then
            return BH.keybinds:show_spell('Ярость берсерка')
        end
        if (BH.player:can_cast('Кровавая ярость')) then
            return BH.keybinds:show_spell('Кровавая ярость')
        end
    end

    if (BH.player:has_stable_threat()) then
        if ((BH.target:aura('Удар грома', true) < 2) and (BH.player:can_cast('Удар грома', true))) then
            return BH.keybinds:show_spell('Удар грома')
        end

        if ((BH.target:aura('Деморализующий крик') < 2) and (vars.demoralizing_shout) and
            (BH.player:can_cast('Деморализующий крик', true))) then
            return BH.keybinds:show_spell('Деморализующий крик')
        end

        if ((BH.player:aura('Боевой крик') == 0) and
            (BH.player:aura('Благословение могущества') == 0) and
            (BH.player:aura('Великое благословение могущества') == 0) and
            (vars.battle_shout) and (BH.player:can_cast('Боевой крик'))) then
            return BH.keybinds:show_spell('Боевой крик')
        end

        if ((BH.player:aura('Командирский крик') == 0) and (vars.commanding_shout) and
            (BH.player:can_cast('Командирский крик'))) then
            return BH.keybinds:show_spell('Командирский крик')
        end
    end

    if (((multiple_attack) or (not BH.player:has_stable_threat())) and (BH.player:can_cast('Блок щитом'))) then
        return BH.keybinds:show_spell('Блок щитом')
    end

    -- if (BH.player:check_glyph('Символ сокрушительного броска') and (BH.target:is_boss()) and
    --     (BH.target:aura('Сокрушительный бросок') == 0) and
    --     (BH.player:can_cast_on_enemy('Сокрушительный бросок'))) then
    --     return BH.keybinds:show_spell('Сокрушительный бросок')
    -- end

    if ((BH.target:is_boss()) and (BH.player:can_cast_on_enemy('Героический бросок'))) then
        return BH.keybinds:show_spell('Героический бросок')
    end

    -- if ((not multiple_attack) and (BH.target:aura('Кровопускание', true) == 0) and
    --     (BH.player:can_cast_on_enemy('Кровопускание'))) then
    --     return BH.keybinds:show_spell('Кровопускание')
    -- end

    if ((multiple_attack) and (BH.player:can_cast('Удар грома', true))) then
        return BH.keybinds:show_spell('Удар грома')
    end

    if ((multiple_attack) and (BH.player:can_cast_on_enemy('Реванш'))) then
        return BH.keybinds:show_spell('Реванш')
    end

    if (BH.player:can_cast_on_enemy('Мощный удар щитом')) then
        return BH.keybinds:show_spell('Мощный удар щитом')
    end

    if (BH.player:can_cast_on_enemy('Реванш')) then return BH.keybinds:show_spell('Реванш') end

    if ((not BH.player:can_cast_on_enemy('Мощный удар щитом', 1.5)) and
        (not BH.player:can_cast_on_enemy('Реванш', 1.5)) and (BH.target:is_boss()) and
        (BH.player:can_cast('Ударная волна', true))) then
        return BH.keybinds:show_spell('Ударная волна')
    end

    if ((not BH.player:can_cast_on_enemy('Мощный удар щитом', 1.5)) and
        (not BH.player:can_cast_on_enemy('Реванш', 1.5)) and (BH.player:can_cast_on_enemy('Сокрушение'))) then
        return BH.keybinds:show_spell('Сокрушение')
    end
end

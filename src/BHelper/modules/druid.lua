local _, BH = ...
local vars = nil

local behind_of_target = true
local opener = true

function BH.modules.druid.default:init()
    vars = self.vars

    if (BH.player:spec() == 1) then self.settings.usable_equip = 'DPS' end
    if (BH.player:spec() == 2) then self.settings.usable_equip = 'TANK' end

    BH.keybinds:bind_macro('Reform', 'BUTTON5')

    self:register_event('UI_ERROR_MESSAGE')
end

function BH.modules.druid.default:macros()
    BH.macros:create('Чардж',
                     '#showtooltip\n/cast [form:1] Звериная атака - медведь\n/cast [form:3] Звериная атака - кошка')
    BH.macros:create('Волшебный огонь',
                     '#showtooltip\n/startattack\n/cast [form:0/2/4/5/6] !Облик кошки(Смена облика)\n/cast Волшебный огонь (зверь)')
    BH.macros:create('Reform',
                     '/bh c\n/cast [form:0/1/2/4/5/6] !Облик кошки(Смена облика)\n/cast [form:3] !Облик лютого медведя(Смена облика)\n')
    BH.macros:create('Калечение',
                     '#showtooltip\n/cast [form:1/2] Оглушить\n/cast [form:3] Калечение')
    BH.macros:create('Озарение',
                     '#showtooltip Озарение\n/cast [@focus,help,nodead] Озарение\n/cast [@target,help,nodead] Озарение\n/cast [@mouseover,help,nodead] Озарение')
    BH.macros:create('Крадущийся зверь',
                     '#showtooltip Крадущийся зверь\n/bh stop\n/cast [form:0/1/2/4/5/6] !Облик кошки(Смена облика)\n/cast [form:3] Крадущийся зверь')
end

function BH.modules.druid.default:place()
    BH.keybinds:place_spell('Размах (кошка)', 73)
    BH.keybinds:place_spell('Увечье (кошка)', 74)
    BH.keybinds:place_spell('Глубокая рана', 75)
    BH.keybinds:place_spell('Полоснуть', 76)
    BH.keybinds:place_spell('Разорвать', 77)
    BH.keybinds:place_spell('Свирепый укус', 78)
    BH.keybinds:place_spell('Дикий рев', 79)
    BH.keybinds:place_spell('Тигриное неистовство', 80)
    BH.keybinds:place_spell('Берсерк', 81)
    BH.keybinds:place_spell('Берсерк(Расовая)', 82)
    BH.keybinds:place_spell('Порыв', 83)
    BH.keybinds:place_spell('Попятиться', 84)
    BH.keybinds:place_spell('Рык', 61)
    BH.keybinds:place_spell('Устрашающий рев', 62)
    BH.keybinds:place_spell('Размах (медведь)', 63)
    BH.keybinds:place_spell('Увечье (медведь)', 64)
    BH.keybinds:place_spell('Растерзать', 65)
    BH.keybinds:place_spell('Вызывающий рев', 66)
    BH.keybinds:place_spell('Берсерк', 69)
    BH.keybinds:place_spell('Берсерк(Расовая)', 70)
    BH.keybinds:place_spell('Неистовое восстановление', 71)
    BH.keybinds:place_spell('Исступление', 72)
    BH.keybinds:place_macro('Чардж', 15)
    BH.keybinds:place_macro('Волшебный огонь', 16)
    BH.keybinds:place_macro('Калечение', 17)
    BH.keybinds:place_spell('Возрождение', 19)
    BH.keybinds:place_spell('Дубовая кожа', 20)
    BH.keybinds:place_spell('Смерч', 21)
    BH.keybinds:place_macro('Озарение', 22)
    BH.keybinds:place_spell('Инстинкты выживания', 23)
    BH.keybinds:place_macro('Крадущийся зверь', 24)
    BH.keybinds:place_spell('Снятие проклятия', 27)
    BH.keybinds:place_spell('Устранение яда', 28)
    BH.keybinds:place_spell('Омоложение', 29)
    BH.keybinds:place_spell('Целительное прикосновение', 30)
    BH.keybinds:place_spell('Спячка', 35)
    BH.keybinds:place_spell('Гнев деревьев', 36)
    BH.keybinds:place_spell('Оживление', 47)
    BH.keybinds:place_spell('Шипы', 47)
    BH.keybinds:place_spell('Дар дикой природы', 47)
end

function BH.modules.druid.default:execute()
    if ((BH.player:health_on_percent() < 30) and (BH.player:can_cast('Инстинкты выживания'))) then
        return BH.keybinds:show_spell('Инстинкты выживания')
    end

    if ((BH.player:health_on_percent() < 30) and (BH.player:can_cast('Неистовое восстановление'))) then
        return BH.keybinds:show_spell('Неистовое восстановление')
    end

    if ((BH.player:health_on_percent() < 40) and (BH.player:can_cast('Дубовая кожа'))) then
        return BH.keybinds:show_spell('Дубовая кожа')
    end

    if ((BH.player:health_on_percent() < 60) and (BH.player:can_cast('Исступление'))) then
        return BH.keybinds:show_spell('Исступление')
    end

    if ((BH.player:location_is_icc()) and (not BH.player:form('Облик лютого медведя'))) then
        if ((BH.target:is_player()) and (BH.player:can_cast_on_enemy('Смерч'))) then
            return BH.keybinds:show_spell('Смерч')
        end
        if ((BH.target:name() == 'Имирьярская охотница') and
            (BH.target:check_cast('Быстрострел')) and (BH.player:can_cast_on_enemy('Смерч'))) then
            return BH.keybinds:show_spell('Смерч')
        end
    end

    if ((not BH.player:form('Облик кошки')) and (not BH.player:form('Облик лютого медведя'))) then
        return BH.keybinds:show_macro('Reform')
    end

    if ((not BH.player:has_safety_threat()) and (not BH.target:is_player()) and
        (BH.player:can_cast('Попятиться'))) then return BH.keybinds:show_spell('Попятиться') end

    if (BH.player:is_burst() and (not self.burst_cooldown)) then
        if ((BH.player:form('Облик лютого медведя')) and (BH.player:can_cast('Берсерк'))) then
            return BH.keybinds:show_spell('Берсерк')
        end

        if ((BH.player:form('Облик кошки')) and (not opener) and (BH.player:can_cast('Берсерк'))) then
            if ((BH.player:can_cast('Тигриное неистовство'))) then
                return BH.keybinds:show_spell('Тигриное неистовство')
            end

            return BH.keybinds:show_spell('Берсерк')
        end

        if (BH.player:aura(50334) > 0) then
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

            if (BH.player:can_cast('Берсерк(Расовая)')) then
                return BH.keybinds:show_spell('Берсерк(Расовая)')
            end
        end
    end

    if ((BH.target:check_cast()) and (vars.silence) and (BH.player:can_cast_on_enemy('Калечение'))) then
        return BH.keybinds:show_spell('Калечение')
    end

    if ((BH.target:check_cast()) and (vars.silence) and (BH.player:can_cast_on_enemy('Оглушить'))) then
        return BH.keybinds:show_spell('Оглушить')
    end

    if (BH.player:can_cast('Трепка')) then BH.keybinds:show_attack('Трепка') end

    if ((BH.target:aura('Волшебный огонь') == 0) and
        (BH.target:aura('Волшебный огонь (зверь)') == 0) and
        (BH.player:aura('Ясность мысли') == 0) and
        (BH.player:can_cast_on_enemy('Волшебный огонь (зверь)'))) then
        return BH.keybinds:show_spell('Волшебный огонь (зверь)')
    end
end

function BH.modules.druid.default:rotation_single()
    if (BH.player:form('Облик кошки')) then return self:cat_single() end
    if (BH.player:form('Облик лютого медведя')) then return self:bear_single() end
end

function BH.modules.druid.default:rotation_multiple()
    if (BH.player:form('Облик кошки')) then return self:cat_multiple() end
    if (BH.player:form('Облик лютого медведя')) then return self:bear_multiple() end
end

function BH.modules.druid.default:cat_single()
    if ((BH.player:power() <= 40) and (BH.player:can_cast('Тигриное неистовство'))) then
        return BH.keybinds:show_spell('Тигриное неистовство')
    end

    if (opener) then
        if ((BH.player:aura('Дикий рев') == 0) and (BH.player:has_combo_points(4)) and
            (BH.player:can_cast('Дикий рев'))) then return BH.keybinds:show_spell('Дикий рев') end
    else
        if ((BH.player:aura('Дикий рев') == 0) and (BH.player:can_cast('Дикий рев'))) then
            return BH.keybinds:show_spell('Дикий рев')
        end

        if ((BH.player:aura('Дикий рев') <= 2) and (BH.player:can_cast('Дикий рев')) and
            (BH.player:has_combo_points(4))) then return BH.keybinds:show_spell('Дикий рев') end

        if ((BH.player:aura('Дикий рев') <= 4) and
            (math.abs(BH.target:aura('Разорвать') - BH.player:aura('Дикий рев')) <= 1) and
            (BH.player:has_combo_points(3)) and (BH.player:can_cast('Дикий рев'))) then
            return BH.keybinds:show_spell('Дикий рев')
        end
    end

    if ((BH.target:aura('Увечье (кошка)') == 0) and (BH.target:aura('Увечье (медведь)') == 0) and
        (BH.target:aura('Травма') == 0) and (BH.player:can_cast_on_enemy('Увечье (кошка)'))) then
        return BH.keybinds:show_spell('Увечье (кошка)')
    end

    if ((BH.target:aura('Глубокая рана', true) == 0) and
        (BH.player:can_cast_on_enemy('Глубокая рана'))) then
        return BH.keybinds:show_spell('Глубокая рана')
    end

    -- if (BH.player:aura('Ясность мысли') > 0) then
    --     if ((behind_of_target) and (BH.player:can_cast_on_enemy('Полоснуть'))) then
    --         return BH.keybinds:show_spell('Полоснуть')
    --     elseif ((not behind_of_target) and (BH.player:can_cast_on_enemy('Увечье (кошка)'))) then
    --         return BH.keybinds:show_spell('Увечье (кошка)')
    --     end
    -- end

    if ((BH.target:aura('Разорвать', true) == 0) and (BH.player:has_combo_points(5)) and
        (BH.player:can_cast_on_enemy('Разорвать'))) then return BH.keybinds:show_spell('Разорвать') end

    if ((BH.player:aura(50334) == 0) and (BH.player:has_combo_points(5)) and
        (BH.player:can_cast_on_enemy('Свирепый укус'))) then
        return BH.keybinds:show_spell('Свирепый укус')
    end

    if ((BH.player:aura('Дикий рев') >= 4) and (BH.target:aura('Разорвать', true) >= 4) and
        (BH.player:power() <= 55) and (BH.player:has_combo_points(5)) and
        (BH.player:can_cast_on_enemy('Свирепый укус'))) then
        return BH.keybinds:show_spell('Свирепый укус')
    end

    if ((BH.player:check_glyph('Символ знамения ясности')) and
        (BH.player:aura('Ясность мысли') == 0) and (BH.player:aura(50334) == 0) and
        (BH.player:can_cast_on_enemy('Волшебный огонь (зверь)'))) then
        return BH.keybinds:show_spell('Волшебный огонь (зверь)')
    end

    if ((behind_of_target) and (BH.player:can_cast_on_enemy('Полоснуть'))) then
        return BH.keybinds:show_spell('Полоснуть')
    elseif ((not behind_of_target) and (BH.player:can_cast_on_enemy('Увечье (кошка)'))) then
        return BH.keybinds:show_spell('Увечье (кошка)')
    end

    if ((BH.player:can_cast_on_enemy('Волшебный огонь (зверь)'))) then
        return BH.keybinds:show_spell('Волшебный огонь (зверь)')
    end

    -- if ((BH.player:can_cast('Хватка природы'))) then
    --     return BH.keybinds:show_spell('Хватка природы')
    -- end
end

function BH.modules.druid.default:cat_multiple()
    if ((BH.player:power() <= 30) and (BH.player:can_cast('Тигриное неистовство'))) then
        return BH.keybinds:show_spell('Тигриное неистовство')
    end

    if ((BH.player:aura('Дикий рев') == 0)) then
        if (BH.player:can_cast('Дикий рев')) then return BH.keybinds:show_spell('Дикий рев') end
        if (BH.player:can_cast_on_enemy('Глубокая рана')) then
            return BH.keybinds:show_spell('Глубокая рана')
        end
    end

    if (BH.player:check_glyph('Символ знамения ясности') and
        (BH.player:aura('Ясность мысли') == 0) and
        (BH.player:can_cast_on_enemy('Волшебный огонь (зверь)'))) then
        return BH.keybinds:show_spell('Волшебный огонь (зверь)')
    end

    if (BH.player:can_cast_on_enemy('Размах (кошка)')) then
        return BH.keybinds:show_spell('Размах (кошка)')
    end
end

function BH.modules.druid.default:bear_single()
    if ((BH.target:aura('Растерзать', true) > 0) and (BH.target:aura('Растерзать', true) <= 2) and
        (BH.player:can_cast_on_enemy('Растерзать'))) then
        return BH.keybinds:show_spell('Растерзать')
    end

    if (BH.player:can_cast_on_enemy('Увечье (медведь)')) then
        return BH.keybinds:show_spell('Увечье (медведь)')
    end

    if ((BH.target:aura('Устрашающий рев') == 0) and (BH.player:can_cast('Устрашающий рев'))) then
        return BH.keybinds:show_spell('Устрашающий рев')
    end

    if (((BH.target:aura('Растерзать', true) <= 2) or (BH.target:aura_count('Растерзать', true) < 5)) and
        (BH.player:can_cast_on_enemy('Растерзать'))) then
        return BH.keybinds:show_spell('Растерзать')
    end

    if (BH.player:can_cast('Размах (медведь)', true)) then
        return BH.keybinds:show_spell('Размах (медведь)')
    end
end

function BH.modules.druid.default:bear_multiple()
    if ((BH.player:has_stable_threat()) and (BH.player:can_cast_on_enemy('Увечье (медведь)'))) then
        return BH.keybinds:show_spell('Увечье (медведь)')
    end

    if ((BH.player:has_stable_threat()) and (BH.target:aura('Устрашающий рев') == 0) and
        (BH.player:can_cast('Устрашающий рев'))) then
        return BH.keybinds:show_spell('Устрашающий рев')
    end

    if (BH.player:can_cast('Размах (медведь)', true)) then
        return BH.keybinds:show_spell('Размах (медведь)')
    end
end

function BH.modules.druid.default:combat_start() opener = true end

function BH.modules.druid.default:UI_ERROR_MESSAGE(message)
    if (message == SPELL_FAILED_NOT_BEHIND) then
        behind_of_target = false
        BH.timers:create(0.5, function() behind_of_target = true end, 'behind_of_target')
    end
end

function BH.modules.druid.default:spell_cast_succeeded(spellName)
    if (spellName == 'Дикий рев') then opener = false end
end

function BH.modules.druid.default:pull(time)
    if (time == 10) then return BH.keybinds:show_assist_spell('Дар дикой природы') end
    if (time == 6) then return BH.keybinds:show_assist_spell('Омоложение') end
    if (time == 4) then return BH.keybinds:show_assist_spell('Облик кошки') end
    if (time == 3) then return BH.keybinds:show_assist_macro('Target') end
    if (time == 0) then return BH.keybinds:show_assist_spell('Волшебный огонь (зверь)') end
end

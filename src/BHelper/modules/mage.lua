local _, BH = ...
local vars = nil

local cooldown = {}

function BH.modules.mage.default:init() vars = self.vars end

function BH.modules.mage.default:macros()
    BH.macros:create('Ожог', '#showtooltip\n/bh tv scorch', 40)
    BH.macros:create('Антимагия', '#showtooltip\n/bh tv silence', 41)
    BH.macros:create('Щит маны', '#showtooltip\n/stopcasting\n/cast Щит маны')
    BH.macros:create('Скачок', '#showtooltip\n/stopcasting\n/cast Скачок')
    BH.macros:create('Антимагия', '#showtooltip\n/stopcasting\n/cast Антимагия')
    BH.macros:create('Превращение', '#showtooltip\n/stopcasting\n/cast Превращение')
    BH.macros:create('Возгорание', '#showtooltip\n/stopcasting\n/cast Возгорание')
    BH.macros:create('Зеркальное изображение',
                     '#showtooltip\n/stopcasting\n/cast Зеркальное изображение')
    BH.macros:create('Ледяная глыба',
                     '#showtooltip\n/stopcasting\n/cancelaura Ледяная глыба\n/cast Ледяная глыба')
    BH.macros:create('Невидимость',
                     '#showtooltip\n/stopcasting\n/cancelaura Невидимость\n/cast Невидимость')
end

function BH.modules.mage.default:place()
    BH.keybinds:place_macro('Щит маны', 2)
    BH.keybinds:place_spell('Ожог', 3)
    BH.keybinds:place_spell('Огненный шар', 4)
    BH.keybinds:place_spell('Огненная глыба', 5)
    BH.keybinds:place_spell('Огненный взрыв', 6)
    BH.keybinds:place_macro('Возгорание', 7)
    BH.keybinds:place_macro('Зеркальное изображение', 8)
    BH.keybinds:place_spell('Берсерк(Расовая)', 9)
    BH.keybinds:place_macro('Ледяная глыба', 10)
    BH.keybinds:place_macro('Невидимость', 11)
    BH.keybinds:place_spell('Прилив сил', 12)
    BH.keybinds:place_macro('Скачок', 15)
    BH.keybinds:place_spell('Огненный столб', 16)
    BH.keybinds:place_macro('Антимагия', 17)
    BH.keybinds:place_item('Сера Сульфурона', 32)
    BH.keybinds:place_item('Сапфир маны', 33)
    BH.keybinds:place_spell('Снятие проклятия', 34)
    BH.keybinds:place_spell('Защита от магии льда', 35)
    BH.keybinds:place_spell('Обряд сотворения яств', 36)
    BH.keybinds:place_spell('Замедленное падение', 42)
    BH.keybinds:place_spell('Сотворение самоцвета маны', 43)
    BH.keybinds:place_spell('Магическая концентрация', 44)
    BH.keybinds:place_spell('Усиление магии', 45)
    BH.keybinds:place_spell('Раскаленный доспех', 46)
    BH.keybinds:place_spell('Чародейская гениальность', 47)
end

function BH.modules.mage.default:execute()
    if ((BH.player:health_on_percent() < 20) and (BH.player:can_cast('Ледяная глыба'))) then
        return BH.keybinds:show_spell('Ледяная глыба')
    end

    if (BH.player:aura('Невидимость') > 0) then return true end

    if ((not BH.player:has_safety_threat(95)) and (BH.player:can_cast('Невидимость')) and
        (not BH.target:is_player())) then return BH.keybinds:show_macro('Невидимость') end

    if ((BH.player:mana_on_percent() < 80) and (BH.player:can_use_item('Сапфир маны'))) then
        return BH.keybinds:show_item('Сапфир маны')
    end

    if (BH.player:location_is_icc()) then
        if ((BH.target:is_player()) and (BH.player:can_cast_on_enemy('Превращение'))) then
            return BH.keybinds:show_spell('Превращение')
        end
        if ((BH.target:name() == 'Имирьярская охотница') and
            (BH.target:check_cast('Быстрострел')) and (BH.player:can_cast_on_enemy('Превращение'))) then
            return BH.keybinds:show_spell('Превращение')
        end
    end

    if ((BH.target:check_cast()) and (vars.silence) and (BH.player:can_cast_on_enemy('Антимагия'))) then
        return BH.keybinds:show_spell('Антимагия')
    end
end

function BH.modules.mage.default:rotation_single()
    if ((not BH.player:is_equipped_item('Трупное окоченение')) and
        (BH.player:aura('Черная магия') > 0)) then return BH.player:equip_set('DPS') end

    if ((BH.player:aura('Путь огня') > 0) and (BH.player:can_cast_on_enemy('Огненная глыба'))) then
        return BH.keybinds:show_spell('Огненная глыба')
    end

    if ((BH.target:aura('Живая бомба', true) < 2) and (not BH.player:has_heroism_buff()) and
        ((BH.target:name() ~= 'Принц Келесет')) and (BH.player:can_cast_on_enemy('Живая бомба'))) then
        return BH.keybinds:show_spell('Живая бомба')
    end

    if ((BH.target:aura('Улучшенный ожог') < 3) and
        (BH.target:aura('Власть над Тенями') == 0) and (not cooldown.scorch) and
        (BH.player:can_cast_on_enemy('Ожог'))) then return BH.keybinds:show_spell('Ожог') end

    if ((BH.player:is_burst()) and (not self.burst_cooldown)) then
        if (BH.player:can_cast('Зеркальное изображение')) then
            return BH.keybinds:show_spell('Зеркальное изображение')
        end

        if ((BH.player:aura('Возгорание') == 0) and (BH.player:can_cast('Возгорание'))) then
            return BH.keybinds:show_spell('Возгорание')
        end

        if (BH.player:can_cast('Берсерк(Расовая)')) then
            return BH.keybinds:show_spell('Берсерк(Расовая)')
        end
    end

    local item_hand = BH.player:item_name(INVSLOT_HAND)
    if ((BH.player:is_equipped_item(item_hand)) and (BH.player:can_use_item(item_hand))) then
        BH.keybinds:show_item(item_hand)
    end

    if (BH.player:can_cast_on_enemy('Огненный шар')) then
        return BH.keybinds:show_spell('Огненный шар')
    end

    if (BH.player:can_cast_on_enemy('Огненный взрыв')) then
        return BH.keybinds:show_spell('Огненный взрыв')
    end
end

function BH.modules.mage.default:rotation_multiple()
    if ((BH.target:aura('Живая бомба', true) == 0) and (not BH.player:has_heroism_buff()) and
        ((BH.target:name() ~= 'Принц Келесет')) and (BH.player:can_cast_on_enemy('Живая бомба'))) then
        return BH.keybinds:show_spell('Живая бомба')
    end

    if (BH.player:can_cast_on_point('Огненный столб')) then
        return BH.keybinds:show_spell('Огненный столб')
    end
end

function BH.modules.mage.default:spell_cast_start(spellName)
    if (spellName == 'Ожог') then
        cooldown.scorch = true
        BH.timers:create(2, function() cooldown.scorch = false end, 'scorch')
    end
end

function BH.modules.mage.default:combat_stop() BH.player:equip_set('BM') end

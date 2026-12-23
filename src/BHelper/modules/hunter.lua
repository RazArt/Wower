local _, BH = ...
local vars = nil

local function mana_regeneration() return
    ((vars.mana_regeneration) or (vars.manual_mana_regeneration)) and true or false end

function BH.modules.hunter.default:init()
    vars = self.vars

    if (not vars.mana_regeneration) then vars.mana_regeneration = false end
    if (not vars.manual_mana_regeneration) then vars.manual_mana_regeneration = false end

    BH.keybinds:bind_macro('Mana', 'BUTTON5')
end

function BH.modules.hunter.default:macros()
    BH.macros:create('Отрыв', '#showtooltip\n/stopcasting\n/cast Отрыв')
    BH.macros:create('Быстрая стрельба',
                     '#showtooltip Быстрая стрельба\n/use Зов берсерка\n/cast Зов дикой природы\n/stopcasting\n/cast Быстрая стрельба\n')
    BH.macros:create('Готовность',
                     '#showtooltip Готовность\n/stopcasting\n/cast Готовность')
    BH.macros:create('Притвориться мертвым',
                     '#showtooltip Притвориться мертвым\n/bh stop\n/stopcasting\n/cast Притвориться мертвым')
    BH.macros:create('Перенаправление',
                     '#showtooltip Перенаправление\n/stopcasting\n/cast [@focus,help,nodead] Перенаправление\n/cast [@target,help,nodead] Перенаправление\n/cast [@targettarget,help,nodead] Перенаправление')
    BH.macros:create('Глушащий выстрел',
                     '#showtooltip\n/stopcasting\n/cast Глушащий выстрел')
    BH.macros:create('Усмиряющий выстрел',
                     '#showtooltip\n/stopcasting\n/cast Усмиряющий выстрел')
    BH.macros:create('Сдерживание',
                     '#showtooltip Сдерживание\n/bh stop\n/stopcasting\n/cancelaura Сдерживание\n/cast Сдерживание')
    BH.macros:create('Mana', '/bh tv manual_mana_regeneration', 'Spell_Arcane_ManaTap')
end

function BH.modules.hunter.default:place()
    BH.keybinds:place_macro('Отрыв', 1)
    BH.keybinds:place_spell('Укус змеи', 2)
    BH.keybinds:place_spell('Прицельный выстрел', 3)
    BH.keybinds:place_spell('Верный выстрел', 4)
    BH.keybinds:place_spell('Выстрел химеры', 5)
    BH.keybinds:place_spell('Бросок ловушки: взрывная ловушка', 6)
    BH.keybinds:place_spell('Убийственный выстрел', 7)
    BH.keybinds:place_spell('Укус гадюки', 8)
    BH.keybinds:place_macro('Быстрая стрельба', 9)
    BH.keybinds:place_spell('Берсерк(Расовая)', 10)
    BH.keybinds:place_macro('Готовность', 11)
    BH.keybinds:place_macro('Притвориться мертвым', 12)
    BH.keybinds:place_macro('Перенаправление', 15)
    BH.keybinds:place_spell('Град стрел', 16)
    BH.keybinds:place_macro('Глушащий выстрел', 17)
    BH.keybinds:place_macro('Усмиряющий выстрел', 18)
    BH.keybinds:place_spell('Метка охотника', 21)
    BH.keybinds:place_spell('Ледяная ловушка', 22)
    BH.keybinds:place_macro('Сдерживание', 24)
    BH.keybinds:place_spell('Отвлекающий выстрел', 30)
    BH.keybinds:place_spell('Дух дикой природы', 31)
    BH.keybinds:place_spell('Дух дракондора', 32)
    BH.keybinds:place_spell('Дух гадюки', 33)
    BH.keybinds:place_spell('Дух стаи', 34)
    BH.keybinds:place_spell('Замораживающая стрела', 35)
    BH.keybinds:place_spell('Приказ хозяина', 36)
    BH.keybinds:place_spell('Призыв питомца', 44)
    BH.keybinds:place_spell('Лечение питомца', 45)
    BH.keybinds:place_spell('Воскрешение питомца', 46)
    BH.keybinds:place_spell('Звериный глаз', 47)
    BH.keybinds:place_macro('PetControl', 41)
    BH.keybinds:place_macro('Mana', 42)
end

function BH.modules.hunter.default:execute()
    if (BH.player:mana_on_percent() >= 95) then vars.manual_mana_regeneration = false end

    if ((BH.player:mana() < 500)) then vars.mana_regeneration = true end
    if ((BH.player:mana() > 3000)) then vars.mana_regeneration = false end

    if ((not mana_regeneration()) and (BH.player:aura('Дух дракондора') == 0) and
        (BH.player:aura('Дух дикой природы') == 0) and
        (BH.player:can_cast('Дух дракондора'))) then
        return BH.keybinds:show_spell('Дух дракондора')
    end

    if ((mana_regeneration()) and (BH.player:aura('Дух гадюки') == 0) and
        (BH.player:aura('Дух дикой природы') == 0) and (BH.player:can_cast('Дух гадюки'))) then
        return BH.keybinds:show_spell('Дух гадюки')
    end

    if (BH.player:can_cast_on_enemy('Глушащий выстрел')) then
        return BH.keybinds:show_attack('Глушащий выстрел')
    end

    if ((BH.target:aura('Исступление') > 0) and
        BH.player:can_cast_on_enemy('Усмиряющий выстрел')) then
        return BH.keybinds:show_spell('Усмиряющий выстрел')
    end

    if (BH.player:can_cast('Команда "Взять!"')) then
        return BH.keybinds:show_additional_spell('Команда "Взять!"')
    end
end

function BH.modules.hunter.default:rotation_single()
    if (mana_regeneration()) then return self:rotation_mana() end

    if ((BH.player:can_cast_on_enemy('Убийственный выстрел'))) then
        return BH.keybinds:show_spell('Убийственный выстрел')
    end

    if ((BH.player:is_burst()) and (not self.burst_cooldown)) then
        local item = BH.player:item_name(INVSLOT_TRINKET1)
        if ((BH.player:is_equipped_item(item)) and (BH.player:can_use_item(item))) then
            BH.keybinds:show_item(item)
        end

        local item = BH.player:item_name(INVSLOT_TRINKET2)
        if ((BH.player:is_equipped_item(item)) and (BH.player:can_use_item(item))) then
            BH.keybinds:show_item(item)
        end

        if ((BH.player:aura('Зов дикой природы') == 0) and
            (BH.player:can_cast('Зов дикой природы'))) then
            return BH.keybinds:show_spell('Зов дикой природы')
        end

        if ((BH.player:aura('Быстрая стрельба') == 0) and
            (BH.player:can_cast('Быстрая стрельба'))) then
            return BH.keybinds:show_spell('Быстрая стрельба')
        end

        if (BH.player:can_cast('Берсерк(Расовая)')) then
            return BH.keybinds:show_spell('Берсерк(Расовая)')
        end

        if ((BH.player:spell_cooldown('Быстрая стрельба') > 30) and
            (BH.player:spell_cooldown('Выстрел химеры') > 2) and
            (BH.player:spell_cooldown('Прицельный выстрел') > 2) and
            (BH.player:spell_cooldown('Бросок ловушки: взрывная ловушка') > 2) and
            (BH.player:can_cast('Готовность'))) then
            return BH.keybinds:show_spell('Готовность')
        end
    end

    if (BH.player:aura('Перенаправление') == 0) then
        if ((BH.target:aura('Эффект взрывной ловушки', true) == 0) and
            (BH.player:can_cast_on_point('Бросок ловушки: взрывная ловушка'))) then
            return BH.keybinds:show_spell('Бросок ловушки: взрывная ловушка')
        end

        if ((BH.target:aura('Укус змеи', true) < 3) and (BH.target:aura('Укус гадюки', true) == 0) and
            (BH.player:can_cast_on_enemy('Укус змеи'))) then
            return BH.keybinds:show_spell('Укус змеи')
        end
    end

    if ((not BH.player:can_cast_on_enemy('Убийственный выстрел', 1)) and
        BH.player:can_cast_on_enemy('Выстрел химеры')) then
        return BH.keybinds:show_spell('Выстрел химеры')
    end

    if ((not BH.player:can_cast_on_enemy('Убийственный выстрел', 1)) and
        (not BH.player:can_cast_on_enemy('Выстрел химеры', 1)) and
        BH.player:can_cast_on_enemy('Прицельный выстрел')) then
        return BH.keybinds:show_spell('Прицельный выстрел')
    end

    local ss_cast_time = BH.player:spell_casttime('Верный выстрел') - 0.5
    ss_cast_time = (ss_cast_time < 1) and 1 or ss_cast_time

    if ((not BH.player:can_cast_on_enemy('Убийственный выстрел', ss_cast_time)) and
        (not BH.player:can_cast_on_enemy('Выстрел химеры', ss_cast_time)) and
        (not BH.player:can_cast_on_enemy('Прицельный выстрел', ss_cast_time)) and
        (BH.player:can_cast_on_enemy('Верный выстрел'))) then
        return BH.keybinds:show_spell('Верный выстрел')
    end
end

function BH.modules.hunter.default:rotation_multiple()
    if (mana_regeneration()) then return self:rotation_mana() end

    if (BH.player:aura('Перенаправление') == 0) then
        if (BH.player:can_cast_on_enemy('Залп')) then return BH.keybinds:show_spell('Залп') end

        if (BH.player:can_cast_on_point('Бросок ловушки: взрывная ловушка')) then
            return BH.keybinds:show_spell('Бросок ловушки: взрывная ловушка')
        end
    end

    if (BH.player:can_cast_on_point('Град стрел')) then return BH.keybinds:show_spell('Град стрел') end
end

function BH.modules.hunter.default:rotation_mana()
    if ((BH.target:mana_max() > 1) and (BH.target:aura('Укус гадюки', true) < 3) and
        (BH.player:can_cast_on_enemy('Укус гадюки'))) then
        return BH.keybinds:show_spell('Укус гадюки')
    end

    if ((BH.target:mana_max() == 0) and (BH.target:aura('Укус змеи', true) < 3) and
        (BH.player:can_cast_on_enemy('Укус змеи'))) then return BH.keybinds:show_spell('Укус змеи') end

    if ((BH.target:aura('Укус гадюки', true) > 0) and
        BH.player:can_cast_on_enemy('Выстрел химеры')) then
        return BH.keybinds:show_spell('Выстрел химеры')
    end

    if (BH.player:can_cast_on_enemy('Верный выстрел')) then
        return BH.keybinds:show_spell('Верный выстрел')
    end
end

function BH.modules.hunter.default:stop() vars.manual_mana_regeneration = false end

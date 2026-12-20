local _, BH = ...
local vars = nil

function BH.modules.paladin.default:init()
    vars = self.vars

    if (not vars.JoW) then vars.JoW = true end
    if (not vars.JoL) then vars.JoL = false end
end

function BH.modules.paladin.default:macros()
    BH.macros:create('JoW', '#showtooltip Правосудие мудрости\n/bh tv JoL\n/bh tv JoW')
end

function BH.modules.paladin.default:execute()
    if ((BH.player:aura('Печать повиновения') == 0) and
        (BH.player:can_cast('Печать повиновения'))) then
        return BH.keybinds:show_spell('Печать повиновения')
    end

    if ((BH.player:aura('Боевой крик') == 0) and
        (BH.player:aura('Благословение могущества') == 0) and
        (BH.player:aura('Великое благословение могущества') == 0) and
        (BH.player:can_cast('Благословение могущества'))) then
        return BH.keybinds:show_spell('Благословение могущества')
    end

    if ((BH.player:health_on_percent() < 20) and BH.player:can_cast('Вспышка Света')) then
        return BH.keybinds:show_spell('Вспышка Света')
    end

    if ((BH.player:health_on_percent() < 40) and BH.player:can_cast('Свет небес')) then
        return BH.keybinds:show_spell('Свет небес')
    end
end

function BH.modules.paladin.default:rotation_single()
    if (BH.player:can_cast_on_enemy('Правосудие мудрости') and (vars.JoW)) then
        return BH.keybinds:show_spell('Правосудие мудрости')
    end

    if (BH.player:can_cast_on_enemy('Правосудие света') and (vars.JoL)) then
        return BH.keybinds:show_spell('Правосудие света')
    end

    if (BH.player:can_cast('Божественная буря')) then
        return BH.keybinds:show_spell('Божественная буря')
    end

    if (BH.player:can_cast_on_enemy('Удар воина света')) then
        return BH.keybinds:show_spell('Удар воина света')
    end

    if (BH.player:can_cast_on_enemy('Молот гнева')) then
        return BH.keybinds:show_spell('Молот гнева')
    end

    -- if (BH.player:can_cast('Освящение', true)) then
    --     return BH.keybinds:show_spell('Освящение')
    -- end

    if ((BH.player:aura('Искусство войны') > 0) and (BH.player:can_cast_on_enemy('Экзорцизм'))) then
        return BH.keybinds:show_spell('Экзорцизм')
    end

    -- if (BH.player:can_cast('Гнев небес')) then
    --     return BH.keybinds:show_spell('Гнев небес')
    -- end
end

function BH.modules.paladin.default:rotation_multiple()
    if (BH.player:can_cast('Освящение', true)) then return BH.keybinds:show_spell('Освящение') end

    return BH.modules.paladin.default:rotation_single()
end

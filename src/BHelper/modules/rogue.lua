local _, BH = ...
local vars = nil

function BH.modules.rogue.default:init()
    vars = self.vars

    if (not vars.sunder) then vars.sunder = false end
end

function BH.modules.rogue.default:macros()
    BH.macros:create('Ослабление доспеха',
                     '#showtooltip Ослабление доспеха\n/bh tv sunder', 41)
    BH.macros:create('Маленькие хитрости',
                     '#showtooltip Маленькие хитрости\n/cancelaura Маленькие хитрости\n/cast [@focus,help,nodead] Маленькие хитрости\n/cast [@target,help,nodead] Маленькие хитрости\n/cast [@mouseover,help,nodead] Маленькие хитрости',
                     15)
    BH.macros:create('Берсерк(Расовая)', '#showtooltip\n/cast Берсерк(Расовая)', 9)
    BH.macros:create('Шквал клинков', '#showtooltip\n/cast Шквал клинков', 10)
    BH.macros:create('Выброс адреналина', '#showtooltip\n/cast Выброс адреналина', 11)
    BH.macros:create('Череда убийств', '#showtooltip\n/cast Череда убийств', 12)
end

function BH.modules.rogue.default:rotation_single()
    if (BH.target:check_cast() and BH.player:can_cast_on_enemy('Пинок')) then
        return BH.keybinds:show_spell('Пинок')
    end

    if (BH.player:is_burst() and (not self.burst_cooldown)) then
        local item = BH.player:item_name(INVSLOT_TRINKET1)
        if ((BH.player:is_equipped_item(item)) and (BH.player:can_use_item(item))) then
            BH.keybinds:show_item(item)
        end

        local item = BH.player:item_name(INVSLOT_TRINKET2)
        if ((BH.player:is_equipped_item(item)) and (BH.player:can_use_item(item))) then
            BH.keybinds:show_item(item)
        end

        if (BH.player:can_cast('Шквал клинков')) then
            return BH.keybinds:show_spell('Шквал клинков')
        end

        if (BH.player:can_cast('Выброс адреналина')) then
            return BH.keybinds:show_spell('Выброс адреналина')
        end

        if (BH.player:can_cast('Берсерк(Расовая)')) then
            return BH.keybinds:show_spell('Берсерк(Расовая)')
        end
    end

    if ((vars.sunder) and (not BH.BH.player:has_heroism_buff())) then
        if ((BH.target:aura('Ослабление доспеха') == 0) and
            (BH.player:can_cast_on_enemy('Ослабление доспеха'))) then
            return BH.keybinds:show_spell('Ослабление доспеха')
        end

        if ((BH.target:aura('Ослабление доспеха') <= 3) and
            (BH.player:can_cast_on_enemy('Ослабление доспеха')) and (BH.player:has_combo_points(4))) then
            return BH.keybinds:show_spell('Ослабление доспеха')
        end
    end

    if ((BH.player:aura('Мясорубка') == 0) and (BH.player:can_cast('Мясорубка'))) then
        return BH.keybinds:show_spell('Мясорубка')
    end

    if ((BH.player:aura('Мясорубка') <= 3) and (BH.player:can_cast('Мясорубка')) and
        (BH.player:has_combo_points(5))) then return BH.keybinds:show_spell('Мясорубка') end

    if ((BH.player:can_cast_on_enemy('Потрошение')) and (BH.player:has_combo_points(4))) then
        return BH.keybinds:show_spell('Потрошение')
    end

    if (BH.player:can_cast_on_enemy('Коварный удар')) then
        return BH.keybinds:show_spell('Коварный удар')
    end
end

function BH.modules.rogue.default:rotation_multiple()
    if ((BH.target:check_cast()) and (BH.player:can_cast_on_enemy('Пинок'))) then
        return BH.keybinds:show_spell('Пинок')
    end

    if (BH.player:can_cast('Веер клинков')) then return BH.keybinds:show_spell('Веер клинков') end
end

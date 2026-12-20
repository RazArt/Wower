local _, BH = ...

-- добавить во все макросы
-- -- 41510 Рулон ледяной ткани
-- -- 41512 Ледотканые напульсники
-- -- 34054 Абсолютная пыль
-- -- 34056 Малая космическая субстанция
-- -- 34055 Великая космическая субстанция
-- -- 34053 Маленький осколок грез
-- -- 34052 Осколок грез
-- -- 34057 Кристалл пропасти
-- -- 38426 Этерниевая нить
-- -- 33470 Ледяная ткань
-- function BH:get_bag_free_slots()
--     local free_slots_count = 0
--     for bag_num = 0, 4 do free_slots_count = free_slots_count + GetContainerNumFreeSlots(bag_num) end
--     return free_slots_count
-- end
function BH.modules.crafting.default:init()
    self.settings.type = 'craft'

    BH.core.action:set('step_1')
end

-- function BH.modules.crafting.default:macros()
--     BH.macros:create('Субстанция',
--                           '#showtooltip\n/use Малая космическая субстанция')
--     BH.macros:create('Распыление',
--                           '#showtooltip\n/cast Распыление\n/use Ледотканые напульсники')
--     BH.macros:create('Брасы',
--                           '/run CloseTradeSkill()\n/cast Портняжное дело\n/run BH.modules.crafting.default:craft_item(\'Ледотканые напульсники\')')
--     BH.macros:create('Рулоны',
--                           '/run CloseTradeSkill()\n/cast Портняжное дело\n/run BH.modules.crafting.default:craft_item(\'Рулон ледяной ткани\')')
--     BH.macros:create('Купить', '/run HelloWorld.craft.auction:buy_click()')
--     BH.macros:create('Открыть Аукцион',
--                           '/run HelloWorld.craft.auction:open_click()')
--     BH.macros:create('Открыть Почта', '/run HelloWorld.craft.mailbox:open_click()')
--     BH.macros:create('Нитки', '/run BuyMerchantItem(6, 20)')

--     BH.macros:create('Start', '/bh', 13, false, 1263)
-- end

function BH.modules.crafting.default:execute()
    if ((GetItemCount(34056) > 2) and (self.player:can_cast())) then
        BH.keybinds:show_macro('Субстанция')
        BH.core:add_cooldown(0.2)
    end
end

function BH.modules.crafting.default:step_1()
    if (GetItemCount(41512) > 0) then
        if (self.player:can_cast()) then BH.keybinds:show_macro('Распыление') end
    else
        BH.core.action:set('step_2')
    end
end

function BH.modules.crafting.default:step_2()
    if ((GetItemCount(41510) > 2) and (GetItemCount(38426) > 0) and (BH:get_bag_free_slots() > 1)) then
        if (self.player:can_cast()) then BH.keybinds:show_macro('Брасы') end
    else
        if (GetItemCount(41512) > 0) then
            BH.core.action:set('step_1')
        else
            BH.core.action:set('step_3')
        end
    end
end

function BH.modules.crafting.default:step_3()
    if (BH:get_bag_free_slots() <= 2) then BH.core:stop() end

    if (GetItemCount(33470) > 4) then
        if (self:can_cast()) then BH.keybinds:show_macro('Рулоны') end
    else
        if (GetItemCount(41510) > 2 and (GetItemCount(38426) > 0)) then
            BH.core.action:set('step_2')
        else
            -- BH.core.action:set('auction', self)
        end
    end
end

function BH.modules.crafting.default:can_cast()
    if (UnitCastingInfo('player')) then return false end
    if (UnitChannelInfo('player')) then return false end
    return true
end

function BH.modules.crafting.default:craft_item(name)
    for i = GetNumTradeSkills(), 1, -1 do
        if (select(2, GetTradeSkillInfo(i)) == 'header') then ExpandTradeSkillSubClass(i) end
    end
    for i = 1, GetNumTradeSkills() do if (GetTradeSkillInfo(i) == name) then index = i end end
    if (index > 0) then if (select(3, GetTradeSkillInfo(index)) > 0) then DoTradeSkill(index) end end
end

local _, BH = ...

local module = nil
local profile = nil
local action = nil

local execution = false
local cooldown = false

function BH.core:start()
    profile.burst_cooldown = true
    BH.timers:create(2, function() profile.burst_cooldown = false end, 'burst_cooldown')

    execution = true
    if (profile.start) then profile:start() end
end

function BH.core:stop()
    execution = false
    cooldown = false
    if (profile.stop) then profile:stop() end
end

function BH.core:reload()
    if (BH.core:combat()) then
        BH.timers:create(1, function() BH.core:reload() end, 'reload')
        return false
    end

    BH.db:recache()

    module = nil
    profile = nil
    action = nil

    if (not BH.core.module:get()) then
        BH.core.module:set()
        return false
    end

    if (not BH.core.profile:get()) then
        BH.core.profile:set()
        return false
    end

    profile.settings = BH.db:profile_settings()
    profile.vars = BH.db:profile_vars()

    BH.keybinds:rebind()
    BH.macros:clear()
    BH.core:create_general_macros()

    if (module.init) then module:init() end
    if (module.macros) then module:macros() end
    if (module.place) then module:place() end

    if (profile.init) then profile:init() end
    if (profile.macros) then profile:macros() end
    if (profile.place) then profile:place() end

    BH.macros:icons_clear()

    if (profile.pull) then BH.timers:register_callback('dbm_pull', function(_, time) profile:pull(time) end) end

    if (not profile.settings.type) then profile.settings.type = 'battle' end
    if ((profile.settings.type == 'battle') and (not profile.vars.silence)) then profile.vars.silence = false end
    if (profile.settings.usable_equip) then BH.player:equip_set(profile.settings.usable_equip) end

    if (not profile.vars.pet_control) then profile.vars.pet_control = true end
end

function BH.core:execute()
    if ((not module) or (not profile) or (not action)) then return false end
    if (not BH.core:execution()) then return false end
    if (BH.core:cooldown()) then return false end
    if (BH.player:is_mounted()) then return false end
    if (not BH.player:has_control()) then return false end

    if ((BH.pet:can_control()) and (profile.vars.pet_control)) then
        BH.keybinds:show_pet((BH.pet:can_target_attack()) and 1 or 0)
    end

    if (BH.player:spell_is_targeting()) then BH.keybinds:show_click() end

    local stop_flag = false

    if ((not stop_flag) and (profile.settings.type == 'battle') and (not BH.player:can_target_attack())) then
        stop_flag = BH.keybinds:show_macro('Target')
    end
    if ((not stop_flag) and (module.execute)) then stop_flag = module:execute() end
    if ((not stop_flag) and (profile.execute)) then stop_flag = profile:execute() end
    if ((not stop_flag) and (action)) then action(profile) end
end

function BH.core:set_var(var, value)
    local vars = profile.vars
    if (vars[var] == nil) then return false end

    if (value == 'true') then value = true end
    if (value == 'false') then value = false end

    BH.core:print('var set <', var, '>', value)
    vars[var] = value
end

function BH.core:toggle_var(var)
    local vars = profile.vars
    if (vars[var] == nil) then return false end

    if (vars[var]) then
        BH.core:print('var toggle <', var, '>', false)
        vars[var] = false
    else
        BH.core:print('var toggle <', var, '>', true)
        vars[var] = true
    end
end

function BH.core:add_cooldown(count)
    cooldown = true
    BH.timers:create(count, function() cooldown = false end, 'cooldown')
end

function BH.core:execution() return execution end

function BH.core:cooldown() return cooldown end

function BH.core:combat() return (UnitAffectingCombat('player')) and true or false end

function BH.core:print(...) if (BH.DEBUG) then print('\124cffff00ffBHelper\124r', '->', ...) end end

function BH.core.module:get()
    if (module) then return module end
    local name = BH.db:module_name()
    if (BH.core.module:exist(name)) then
        BH.core:print('load module -> ', name)
        module = BH.modules[name]
    end
    return module
end

function BH.core.module:set(name)
    name = (name) and name:lower() or BH.player:class()
    if (BH.core.module:exist(name)) then
        BH.core:print('set module -> ', name)
        BH.db:module_name(name)
        BH.core:reload()
        return true
    end
    return false
end

function BH.core.module:exist(name)
    name = (name) and name:lower() or ''
    if (rawget(BH.modules, name)) then return true end
    return false
end

function BH.core.profile:get()
    if (profile) then return profile end
    local name = BH.db:profile_name()
    if (BH.core.profile:exist(name)) then
        BH.core:print('load profile -> ', name)
        profile = module[name]
    end
    return profile
end

function BH.core.profile:set(name)
    name = (name) and name:lower() or 'default'
    if (BH.core.profile:exist(name)) then
        BH.core:print('set profile -> ', name)
        BH.db:profile_name(name)
        BH.core:reload()
        return true
    end
    return false
end

function BH.core.profile:exist(name)
    name = (name) and name:lower() or ''
    if ((module) and (rawget(module, name))) then return true end
    return false
end

function BH.core.action:get() return action end

function BH.core.action:set(name)
    name = (name) and name:lower() or 'default'
    if ((profile) and (rawget(profile, name)) and (action ~= profile[name])) then
        action = profile[name]
        return true
    end
    return false
end

function BH.core.action:execute(name, ...)
    name = (name) and name:lower() or ''
    if ((profile) and (rawget(profile, name))) then
        profile[name](profile, ...)
        return true
    end
    return false
end

function BH.core:create_general_macros()
    BH.macros:create('Start', '/targetlastenemy\n/startattack\n/bh start')
    BH.keybinds:bind_macro('Start', 'INSERT')

    BH.macros:create('Stop', '/bh stop\n/stopcasting\n/stopattack')
    BH.keybinds:bind_macro('Stop', 'DELETE')

    if ((BH.player:class() == 'hunter') or (BH.player:class() == 'warlock') or (BH.player:class() == 'deathknight')) then
        BH.macros:create('PetAttack', '/petattack [@target]', 'Ability_Vehicle_PlayerLoaded')
        BH.keybinds:bind_macro('PetAttack', 'HOME')
        BH.keybinds:place_macro('PetAttack', 19)

        BH.macros:create('PetFollow', '/petfollow', 'Ability_Vehicle_LoadSelfCatapult')
        BH.keybinds:bind_macro('PetFollow', 'END')
        BH.keybinds:place_macro('PetFollow', 20)

        BH.macros:create('PetControl', '/bh tv pet_control', 'Spell_Magic_PolymorphPig')
    end

    BH.macros:create('Target', '/targetenemy\n/startattack')

    BH.macros:create('Silence', '/bh tv silence', 'Spell_Shadow_SoothingKiss')
    BH.keybinds:place_macro('Silence', 40)

    BH.macros:create('Reload', '/reload', 'Spell_Shadow_SoulLeech_2')
    BH.keybinds:place_macro('Reload', 49)

    BH.macros:create('Roll', '/roll', 'Spell_Shadow_SoulLeech')
    BH.keybinds:place_macro('Roll', 52)

    BH.macros:create('Focus', '/focus', 'Ability_Spy')
    BH.keybinds:place_macro('Focus', 53)

    BH.macros:create('Макросы', '/macro', 'Spell_Arcane_Rune')
    BH.keybinds:place_macro('Макросы', 55)

    if (GetRealmName() == 'WoW Circle 3.3.5a x1') then
        BH.macros:create('Домой', '/s .vip home', 'Spell_Arcane_PortalDalaran')
        BH.keybinds:place_macro('Домой', 56)

        BH.macros:create('ГХ', '/s .gh tele', 'Spell_Arcane_TeleportShattrath')
        BH.keybinds:place_macro('ГХ', 57)

        BH.macros:create('Тренер', '/s .vip class', 'Spell_Arcane_FocusedPower')
        BH.keybinds:place_macro('Тренер', 58)

        BH.macros:create('Почта', '/s .vip mail', 'Ability_Hunter_MarkedForDeath')
        BH.keybinds:place_macro('Почта', 59)

        BH.macros:create('Банк', '/s .vip bank', 'Spell_Shadow_GhostKey')
        BH.keybinds:place_macro('Банк', 60)
    end

    if (GetRealmName() == 'Isengard Tirion x2') then
        BH.macros:create('Воскрешение', '/s .i massrevive', 'spell_yorsahj_bloodboil_black')
        BH.keybinds:place_macro('Воскрешение', 56)

        BH.macros:create('Магазин', '/s .i v', 'spell_yorsahj_bloodboil_blue')
        BH.keybinds:place_macro('Магазин', 57)

        BH.macros:create('Почта', '/s .i m', 'spell_yorsahj_bloodboil_green')
        BH.keybinds:place_macro('Почта', 58)

        BH.macros:create('Банк', '/s .i b', 'spell_yorsahj_bloodboil_orange')
        BH.keybinds:place_macro('Банк', 59)

        BH.macros:create('Аук', '/s .i au', 'spell_yorsahj_bloodboil_purple')
        BH.keybinds:place_macro('Аук', 60)

        BH.macros:create('Тренер', '/s .i t', 'Spell_Arcane_FocusedPower')
    end

    BH.macros:create('S', '/bh sa rotation_single', 'Spell_Fire_FelPyroblast')
    BH.keybinds:place_macro('S', 13)

    BH.macros:create('M', '/bh sa rotation_multiple', 'Spell_Fire_FelRainOfFire')
    BH.keybinds:place_macro('M', 14)

    BH.macros:create('LADY', '/cleartarget\n/equipset [noequipped:Оружие] pve; LADY',
                     'Spell_Magic_PolymorphRabbit')
    BH.keybinds:place_macro('LADY', 26)

    BH.macros:create('Баджи',
                     '/script local function buy (n,q) for i=1,100 do if n==GetMerchantItemInfo(i) then BuyMerchantItem(i,q) end end end buy (\'Эмблема героизма\',80)',
                     'Spell_Holy_EmpowerChampion')

    BH.keybinds:place_item('Камень возвращения', 48)
end

local _, BH = ...

BH.UPDATE_TIME = 0.1
BH.DEBUG = true

BH.core = {module = {}, profile = {}, action = {}}
BH.auras = {}
BH.db = {}
BH.debug = {}
BH.events = {}
BH.icons = {}
BH.keybinds = {}
BH.macros = {}
BH.modules = {}
BH.pet = {}
BH.player = {}
BH.pool = {}
BH.target = {}
BH.threat = {}
BH.timers = {}

function BH:commands(msg)
    msg = msg .. '\n'
    local args = {}

    for arg in string.gmatch(msg, '([^%s]+)') do table.insert(args, arg) end

    if (args[1] == 'start') then
        BH.core:start()
    elseif (args[1] == 'stop') then
        BH.core:stop()
    elseif (args[1] == 'tv') then
        BH.core:toggle_var(args[2])
    elseif (args[1] == 'sv') then
        BH.core:set_var(args[2], args[3])
    elseif (args[1] == 'sm') then
        BH.core.module:set(args[2])
    elseif (args[1] == 'sp') then
        BH.core.profile:set(args[2])
    elseif (args[1] == 'sa') then
        BH.core.action:set(args[2])
    elseif (args[1] == 'r') then
        BH.core:reload()
    elseif (args[1] == 'l') then
        BH.core:locked_toggle()
    elseif (args[1] == 'c') then
        if (not args[2]) then args[2] = 0.2 end
        BH.core:add_cooldown(tonumber(args[2]))
    else
        BH.core:print('Неизвестная команда')
    end
end

SLASH_BHELPER1, SLASH_BHELPER2 = '/bhelper', '/bh'
SlashCmdList['BHELPER'] = function(message) BH:commands(message) end

BHelper = {}

function BHelper:commands(msg)
    msg = msg .. '\n'
    local args = {}

    for arg in string.gmatch(msg, '([^%s]+)') do table.insert(args, arg) end

    if (args[1] == 'start') then
        BHelper.core:start()
    elseif (args[1] == 'stop') then
        BHelper.core:stop()
    elseif (args[1] == 'tv') then
        BHelper.core:toggle_var(args[2])
    elseif (args[1] == 'sv') then
        BHelper.core:set_var(args[2], args[3])
    elseif (args[1] == 'sm') then
        BHelper.core.module:set(args[2])
    elseif (args[1] == 'sp') then
        BHelper.core.profile:set(args[2])
    elseif (args[1] == 'sa') then
        BHelper.core.action:set(args[2])
    elseif (args[1] == 'r') then
        BHelper.core:reload()
    elseif (args[1] == 'l') then
        BHelper.core:locked_toggle()
    elseif (args[1] == 'c') then
        if (not args[2]) then args[2] = 0.2 end
        BHelper.core:add_cooldown(tonumber(args[2]))
    else
        BHelper.core:print('Неизвестная команда')
    end
end

SLASH_BHELPER1, SLASH_BHELPER2 = '/bhelper', '/bh'
SlashCmdList['BHELPER'] = function(message) BHelper:commands(message) end

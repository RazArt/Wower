local _, BH = ...

local timers = {}
local callbacks = {}

local function fire_events(timer, time) for i = #callbacks[timer], 1, -1 do pcall(callbacks[timer][i], timer, time) end end

function BH.timers:is_callback_registered(timer, func)
    timer = timer:lower()

    if (not callbacks[timer]) then return false end
    for i = #callbacks[timer], 1, -1 do if (callbacks[timer][i] == func) then return true end end
    return false
end

function BH.timers:register_callback(timer, func)
    timer = timer:lower()

    callbacks[timer] = callbacks[timer] or {}
    table.insert(callbacks[timer], func)

    return true
end

function BH.timers:unregister_callback(timer, func)
    timer = timer:lower()

    if (not callbacks[timer]) then return false end
    for i = #callbacks[timer], 1, -1 do
        if (callbacks[timer][i] == func) then
            table.remove(callbacks[timer], i)
            return true
        end
    end
    return false
end

local function update(elapsed)
    for i = #timers, 1, -1 do
        local previous_time = math.floor(timers[i].time)
        timers[i].time = timers[i].time - elapsed

        if ((previous_time ~= math.floor(timers[i].time) and (callbacks[timers[i].name]))) then
            fire_events(timers[i].name, previous_time)
        end

        if timers[i].time <= 0 then
            local func = timers[i].func
            if (not timers[i].repeating) then
                BH.timers:delete(i)
            else
                timers[i].time = timers[i].count
            end
            if (func) then func() end
        end
    end
end

function BH.timers:create(count, func, name, repeating)
    if (name) then BH.timers:delete(name) end

    local timer = BH.pool:fetch('timer')
    timer.name = name:lower()
    timer.time = count
    timer.count = count
    if ((func) and (type(func) == 'function')) then timer.func = func end
    timer.repeating = repeating
    timers[#timers + 1] = timer
end

function BH.timers:delete(timer)
    local index

    if (type(timer) == 'string') then
        timer = timer:lower()
        for i = #timers, 1, -1 do if (timers[i].name == timer) then index = i end end
    elseif (type(timer) == 'number') then
        index = timer
    end

    if (not index) then return false end
    if (not timers[index]) then return false end

    BH.pool:release(timers[index], 'timer')
    table.remove(timers, index)
    return true
end

local function init()
    local update_time = 0

    CreateFrame('Frame'):SetScript('OnUpdate', function(_, elapsed)
        update_time = update_time + elapsed
        if (update_time >= 0.05) then
            update(update_time)
            update_time = 0
        end
    end)
end
init()

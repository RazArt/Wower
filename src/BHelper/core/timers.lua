local _, BH = ...

local timers = {}
local callbacks = {}

local function fire_events(name, time) for i = #callbacks[name], 1, -1 do pcall(callbacks[name][i], name, time) end end

function BH.timers:register_callback(name, func)
    name = ((name) and (type(name) == 'string')) and name:lower() or ''
    if ((not name) or (type(func) ~= 'function')) then return false end

    callbacks[name] = callbacks[name] or {}
    table.insert(callbacks[name], func)
    return true
end

local function update(elapsed)
    for i = #timers, 1, -1 do
        local previous_time = math.floor(timers[i].time)
        timers[i].time = timers[i].time - elapsed

        -- print(#callbacks[timers[i].name])
        -- if (callbacks[timers[i].name]) then
        --     print((previous_time ~= math.floor(timers[i].time)), (previous_time ~= timers[i].count))
        -- end

        if ((callbacks[timers[i].name]) and (previous_time ~= math.floor(timers[i].time)) and
            (previous_time ~= timers[i].count)) then fire_events(timers[i].name, previous_time) end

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

function BH.timers:delete(timer)
    local index = nil

    if (not timer) then return false end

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
end

function BH.timers:create(count, func, name, repeating)
    name = ((name) and (type(name) == 'string')) and name:lower()

    if (name) then BH.timers:delete(name) end

    local timer = BH.pool:fetch('timer')
    timer.name = name
    timer.time = count
    timer.count = count
    if ((func) and (type(func) == 'function')) then timer.func = func end
    timer.repeating = repeating
    timers[#timers + 1] = timer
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

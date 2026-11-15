BHelper.timers = {}

local pool = {}
local ZHOPA = 'ZHOPA'

function BHelper.timers:namespace_init() pool = BHelper.pool end

local timers = {}

local function update(elapsed)
    for i = #timers, 1, -1 do
        timers[i].time = timers[i].time + elapsed
        if timers[i].time >= timers[i].count then
            local func = timers[i].func
            if (not timers[i].repeating) then
                pool:release(timers[i], 'timer', true)
                table.remove(timers, i)
            else
                timers[i].time = 0
            end
            func()
        end
    end
end

function BHelper.timers:delete(name)
    name = (name) and name:lower() or ''
    for i = #timers, 1, -1 do if (timers[i].name == name) then table.remove(timers, i) end end
end

function BHelper.timers:create(count, func, name, repeating)
    name = (name) and name:lower() or ''

    if (name ~= '') then for i = #timers, 1, -1 do if (timers[i].name == name) then table.remove(timers, i) end end end

    local timer = pool:fetch('timer')
    timer.time = 0
    timer.count = count
    timer.func = func
    timer.repeating = repeating
    timer.name = name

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

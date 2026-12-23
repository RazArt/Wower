local _, BH = ...

local memory, cpu_usage

function BH.events:update()
    UpdateAddOnMemoryUsage()
    memory = GetAddOnMemoryUsage('BHelper')

    UpdateAddOnCPUUsage()
    cpu_usage = GetAddOnCPUUsage('BHelper')
end

-- local beginTime = debugprofilestop()
-- local timeUsed = debugprofilestop() - beginTime
-- print('Я потратил ' .. timeUsed .. ' милисекунд!')

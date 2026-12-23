local _, BH = ...

local MAX_POOL_SIZE = 200
local DEFAULT_TAG = 'default'

local pools = {}

local function get_pool(tag)
    if (not pools[tag]) then
        pools[tag] = {}
        pools[tag][0] = 0
    end
    return pools[tag]
end

function BH.pool:fetch(tag)
    tag = tag or DEFAULT_TAG

    local pool = get_pool(tag)

    local length = pool[0]
    if length > 0 then
        local obj = pool[length]
        pool[length] = nil
        pool[0] = length - 1
        return obj
    end

    return {}
end

function BH.pool:release(obj, tag, no_clear)
    tag = tag or DEFAULT_TAG

    local pool = get_pool(tag)

    local length = pool[0] + 1
    if length > MAX_POOL_SIZE then return false end

    if (not no_clear) then
        setmetatable(obj, nil)
        wipe(obj)
    end

    pool[length] = obj
    pool[0] = length
    return true
end

function BH.pool:print(obj, sep)
    sep = sep or ''
    for k, v in pairs(obj) do
        print(sep, '"', type(v), '"', k, '=>', v)
        if (type(v) == 'table') then BH.pool:print(v, sep .. '   ') end
    end
end

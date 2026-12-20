local _, BH = ...

local function module_init(profiles)
    profiles = profiles or {'default'}
    local obj = {}

    for i = 1, #profiles do
        obj[profiles[i]] = {}
        local profile = obj[profiles[i]]

        profile._event_frame = CreateFrame('Frame')
        profile._event_frame:SetScript('OnEvent', function(_, event, ...) profile[event](profile, ...) end)
        function profile:register_event(event) profile._event_frame:RegisterEvent(event) end
    end

    return obj
end

local function init()
    BH.modules.deathknight = module_init({'default', 'damage'})
    BH.modules.druid = module_init({'default', 'balance'})
    BH.modules.hunter = module_init()
    BH.modules.mage = module_init()
    BH.modules.paladin = module_init({'default', 'proto'})
    BH.modules.priest = module_init()
    BH.modules.rogue = module_init()
    BH.modules.shaman = module_init()
    BH.modules.warlock = module_init()
    BH.modules.warrior = module_init({'default', 'proto'})

    BH.modules.auction = module_init()
    BH.modules.crafting = module_init()
    BH.modules.mailbox = module_init()
end
init()

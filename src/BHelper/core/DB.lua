local _, BH = ...

local db = nil
local talent_group = 1
local module_name = nil
local profile_name = nil
local profile = nil
local profile_settings = nil
local profile_vars = nil

function BH.db:recache()
    db = nil
    talent_group = GetActiveTalentGroup() or 1
    module_name = nil
    profile_name = nil
    profile = nil
    profile_settings = nil
    profile_vars = nil
end

local function correct_name(name)
    return ((name) and (type(name) == 'string') and (string.match(name, "%a+") == name) and (string.len(name) <= 20))
end

local function table_check(obj) return ((obj) and (type(obj) == 'table')) end

local function get_db()
    if (db) then return db end

    if (not table_check(BHelperDB)) then BHelperDB = {} end
    if (not table_check(BHelperDB[talent_group])) then BHelperDB[talent_group] = {} end

    db = BHelperDB[talent_group]
    return db
end

function BH.db:module_name(name)
    local db = get_db()

    if ((name) and (correct_name(name))) then
        name = name:lower()
        db.module_name = name
        module_name = name
    end

    if (module_name) then return module_name end
    if ((db.module_name) and (correct_name(db.module_name))) then module_name = db.module_name:lower() end
    return module_name
end

function BH.db:profile_name(name)
    local db = get_db()

    if ((name) and (correct_name(name))) then
        name = name:lower()
        db.profile_name = name
        profile_name = name
    end

    if (profile_name) then return profile_name end
    if ((db.profile_name) and (correct_name(db.profile_name))) then profile_name = db.profile_name:lower() end
    return profile_name
end

local function get_profile()
    if (profile) then return profile end

    local db = get_db()
    local module_name = BH.db:module_name(name)
    local profile_name = BH.db:profile_name(name)
    if ((not module_name) or (not profile_name)) then return nil end

    if (not table_check(db.modules)) then db.modules = {} end
    if (not table_check(db.modules[module_name])) then db.modules[module_name] = {} end
    if (not table_check(db.modules[module_name][profile_name])) then db.modules[module_name][profile_name] = {} end

    profile = db.modules[module_name][profile_name]
    return profile
end

function BH.db:profile_settings()
    if (profile_settings) then return profile_settings end

    local profile = get_profile()
    if (not table_check(profile.settings)) then profile.settings = {} end
    profile_settings = profile.settings
    return profile_settings
end

function BH.db:profile_vars()
    if (profile_vars) then return profile_vars end

    local profile = get_profile()
    if (not table_check(profile.vars)) then profile.vars = {} end
    profile_vars = profile.vars
    return profile_vars
end

local _, BH = ...

local icons = {}

local function icon_index(name)
    name = ((name) and (type(name) == 'string')) and ('Interface\\Icons\\' .. name) or ''
    if (#icons == 0) then BH.macros:icons_add() end
    for i = 1, #icons do if (icons[i] == name) then return i end end
end

function BH.macros:create(name, command, icon)
    name = ((name) and (type(name) == 'string')) and name:lower() or ''
    icon = (icon) and icon_index(icon) or 1

    DeleteMacro(GetMacroIndexByName(name))
    CreateMacro(name, icon, command, (GetNumMacros() == 36))
end

function BH.macros:clear() for i = 54, 1, -1 do DeleteMacro(i) end end

function BH.macros:icons_add() for i = 1, GetNumMacroIcons() do icons[i] = GetMacroIconInfo(i) end end
function BH.macros:icons_clear() for i = #icons, 1, -1 do icons[i] = nil end end

local function init() BH.macros:icons_add() end
init()

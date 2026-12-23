local _, BH = ...

local binds = {}
local base_frame = CreateFrame('Frame')

local function get_bind_index(group, name)
    for i = 1, #binds do if ((binds[i].group == group) and (binds[i].name == name:lower())) then return i end end
    return 0
end

local function get_bind_string(key, modifier)
    key = key:upper()

    if (modifier == 1) then return 'ALT-' .. key end
    if (modifier == 2) then return 'ALT-CTRL-' .. key end
    if (modifier == 3) then return 'ALT-SHIFT-' .. key end
    if (modifier == 4) then return 'CTRL-' .. key end
    if (modifier == 5) then return 'CTRL-SHIFT-' .. key end
    if (modifier == 6) then return 'SHIFT-' .. key end
    if (modifier == 7) then return 'ALT-CTRL-SHIFT-' .. key end
end

local function bind(group, name, key)
    if (BH.core:combat()) then
        BH.timers:create(1, function() bind(group, name, key) end)
        return false
    end

    name = name:lower()
    command = group .. ' ' .. name

    if (key) then return SetOverrideBinding(base_frame, true, key:upper(), command) end

    for i = 1, #binds do
        if ((binds[i].group == group) and (binds[i].name == name)) then return true end
        if (not binds[i].name) then
            SetOverrideBinding(base_frame, true, binds[i].bind_string, command)
            binds[i].group = group
            binds[i].name = name
            return true
        end
    end
    return false
end

local function place(group, name, slot)
    if (BH.core:combat()) then
        BH.timers:create(1, function() place(group, name, slot) end)
        return false
    end

    name = name:lower()

    if (group == 'macro') then PickupMacro(name) end
    if (group == 'spell') then PickupSpell(name) end
    if (group == 'item') then PickupItem(name) end
    PlaceAction(slot)
    ClearCursor()
    return true
end

local function show(num, r, g, b, duration)
    base_frame.frame[num].texture:SetTexture((r or 0) / 255, (g or 0) / 255, (b or 0) / 255)
    base_frame.frame[num]:Show()

    duration = duration or BH.UPDATE_TIME
    BH.timers:create(duration, function() base_frame.frame[num]:Hide() end, 'keybinds_hide_' .. num)
    return true
end

local function show_bind(num, group, name, duration)
    if (GetCurrentKeyBoardFocus()) then return false end

    local index = get_bind_index(group, name)
    if (index == 0) then return false end

    return show(num, 44, binds[index].key, binds[index].modifier, duration)
end

function BH.keybinds:bind_spell(name, key) return bind('spell', name, key) end

function BH.keybinds:bind_spells()
    for _, spellbook in pairs({BOOKTYPE_SPELL, BOOKTYPE_PET}) do
        for i = 1, 255 do
            local name, rank = GetSpellName(i, spellbook)
            if (not name) then break end
            if rank == 'Расовая' then name = name .. '(Расовая)' end
            bind('spell', name)
        end
    end
end

function BH.keybinds:bind_macro(name, key) return bind('macro', name, key) end

function BH.keybinds:bind_macros()
    for i = 54, 1, -1 do
        local name = GetMacroInfo(i)
        if (name) then bind('macro', name) end
    end
end

function BH.keybinds:bind_item(name, key) return bind('item', name, key) end

function BH.keybinds:bind_items()
    for i = 1, 20 do
        local item_id = GetInventoryItemID('player', i)
        if ((item_id) and (GetItemSpell(item_id))) then bind('item', GetItemInfo(item_id)) end
    end
    for bag = 0, 4 do
        for i = 1, GetContainerNumSlots(bag) do
            local item_id = GetContainerItemID(bag, i)
            if ((item_id) and (GetItemSpell(item_id))) then bind('item', GetItemInfo(item_id)) end
        end
    end
end

function BH.keybinds:rebind()
    ClearOverrideBindings(base_frame)
    for i = 1, #binds do
        binds[i].name = nil
        binds[i].group = nil
    end

    BH.keybinds:bind_spells()
    BH.keybinds:bind_macros()
    BH.keybinds:bind_items()
end

function BH.keybinds:place_spell(name, slot) return place('spell', name, slot) end
function BH.keybinds:place_macro(name, slot) return place('macro', name, slot) end
function BH.keybinds:place_item(name, slot) return place('item', name, slot) end

function BH.keybinds:show_assist_spell(name) return show_bind(1, 'spell', name, 0.4) end
function BH.keybinds:show_assist_macro(name) return show_bind(1, 'macro', name, 0.4) end
function BH.keybinds:show_assist_item(name) return show_bind(1, 'item', name, 0.4) end

function BH.keybinds:show_pet(can_attack) return show(2, 56, can_attack) end

function BH.keybinds:show_click() return show(3, 56) end

function BH.keybinds:show_spell(name) return show_bind(4, 'spell', name) end
function BH.keybinds:show_macro(name) return show_bind(4, 'macro', name) end
function BH.keybinds:show_item(name) return show_bind(4, 'item', name) end

function BH.keybinds:show_additional_spell(name) return show_bind(5, 'spell', name) end
function BH.keybinds:show_additional_macro(name) return show_bind(5, 'macro', name) end
function BH.keybinds:show_additional_macro(name) return show_bind(5, 'macro', name) end

function BH.keybinds:show_attack(name) return show_bind(6, 'spell', name) end

local function init()
    local count = 1
    local keys = {
        ['B'] = 66,
        ['C'] = 67,
        ['F'] = 70,
        ['G'] = 71,
        ['H'] = 72,
        ['I'] = 73,
        ['J'] = 74,
        ['K'] = 75,
        ['L'] = 76,
        ['M'] = 77,
        ['N'] = 78,
        ['O'] = 79,
        ['P'] = 80,
        ['T'] = 84,
        ['U'] = 85,
        ['V'] = 86,
        ['X'] = 88,
        ['Y'] = 89,
        ['Z'] = 90,
        ['F1'] = 112,
        ['F2'] = 113,
        ['F3'] = 114,
        ['F4'] = 115,
        ['F5'] = 116,
        ['F6'] = 117,
        ['F7'] = 118,
        ['F8'] = 119,
        ['F9'] = 120,
        ['F10'] = 121,
        ['F11'] = 122,
        ['F12'] = 123,
        ['INSERT'] = 45,
        ['DELETE'] = 46,
        ['HOME'] = 36,
        ['END'] = 35,
        ['PAGEUP'] = 33,
        ['PAGEDOWN'] = 34,
        ['LEFT'] = 37,
        ['UP'] = 38,
        ['DOWN'] = 40,
        ['RIGHT'] = 39
    }
    for key, code in pairs(keys) do
        for m = 1, 7 do
            binds[count] = {}
            binds[count].key = code
            binds[count].modifier = m
            binds[count].bind_string = get_bind_string(key, m)
            count = count + 1
        end
    end

    base_frame.width = 1
    base_frame:SetScale(0.71)
    base_frame:SetFrameStrata('tooltip')
    base_frame:SetPoint('topleft', UIParent, 0, 0)
    base_frame.texture = base_frame:CreateTexture(nil, 'tooltip')
    base_frame.texture:SetAllPoints(base_frame)
    base_frame.texture:SetTexture(31 / 255, 11 / 255, 12 / 255)
    base_frame.frame = {}

    for i = 1, 6 do
        base_frame.width = base_frame.width + 1
        base_frame:SetSize(base_frame.width, 1)

        base_frame.frame[i] = CreateFrame('Frame', nil, base_frame)
        base_frame.frame[i]:SetSize(1, 1)
        base_frame.frame[i]:SetPoint('topleft', base_frame, i, 0)
        base_frame.frame[i].texture = base_frame.frame[i]:CreateTexture(nil, 'tooltip')
        base_frame.frame[i].texture:SetAllPoints(base_frame.frame[i])
        base_frame.frame[i]:Hide()
    end
end
init()

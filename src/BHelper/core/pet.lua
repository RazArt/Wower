local _, BH = ...

function BH.pet:GUID() return UnitGUID('pet') or nil end

function BH.pet:exist() return (UnitExists('pet')) and true or false end

function BH.pet:name() return UnitName('pet') or '' end

function BH.pet:alive() return (not UnitIsDeadOrGhost('pet')) and true or false end

function BH.pet:can_target_attack()
    if (not BH.player:can_target_attack()) then return false end
    if (UnitIsUnit('pettarget', 'target')) then return false end

    if (BH.target:name() == 'Ледяная сфера') then return false end
    if (BH.target:name() == 'Ледяной шар') then return false end
    if (BH.target:name() == 'Зловещий дух') then return false end
    if (BH.target:name() == 'Волдырный зомби') then return false end
    if ((BH.target:name() == 'Имирьярская повелительница льда') and
        (BH.target:aura('Арктический холод') > 0)) then return false end
    if ((BH.target:name() == 'Король-лич') and (BH.target:aura('Беспощадность зимы') > 0)) then
        return false
    end

    return true
end

function BH.pet:can_control()
    if (not BH.pet:exist()) then return false end
    if (not BH.pet:alive()) then return false end
    if (BH.pet:name() == 'Вепрь') then return false end
    return true
end

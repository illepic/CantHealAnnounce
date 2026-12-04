-- Your heals, and where they sit on your action bars.
--
-- You can't heal when none of your heals can be cast. The game tells addons
-- that per action bar button (the dark sweep a stun or a silence puts on a
-- button, the blue tint of a spell you can't afford), so the heals have to be
-- on a bar. Any bar counts, shown or hidden, and so does a macro that casts one.

-- ADDON: this addon's folder name. ns: the table shared by this addon's files.
local ADDON, ns = ...
-- All player-facing text (Locales\enUS.lua).
local L = LibStub("AceLocale-3.0"):GetLocale(ADDON)

local Heals = {}
ns.Heals = Heals

-- Each healing class's heals, by the spell ID of their first rank. A heal is
-- matched by its name, so every rank counts.
Heals.SPELLS = {
    PALADIN = { 635, 19750 },             -- Holy Light, Flash of Light
    PRIEST  = { 2050, 2054, 2060, 2061 }, -- Lesser Heal, Heal, Greater Heal, Flash Heal
    DRUID   = { 5185, 8936 },             -- Healing Touch, Regrowth
    SHAMAN  = { 331, 8004, 1064 },        -- Healing Wave, Lesser Healing Wave, Chain Heal
}

-- Every action slot the game has.
local SLOTS = 180

-- Your class's heals by name: [name] = true.
local names = {}

-- The action slots holding one of your heals.
Heals.slots = {}
-- The heal in each of those slots: [slot] = its name.
local nameIn = {}

-- Reads your class's heal names. Called once, at login.
function Heals.Load()
    local _, class = UnitClass("player")   -- "PALADIN", "DRUID"... in every language
    for _, id in ipairs(Heals.SPELLS[class] or {}) do
        names[C_Spell.GetSpellName(id)] = true
    end
end

-- Whether your class has heals this addon knows.
function Heals.Any()
    return next(names) ~= nil
end

-- Your class's heal names, in the game's language, for the options page.
function Heals.Names()
    local list = {}
    for name in pairs(names) do list[#list + 1] = name end
    table.sort(list)
    return list
end

-- Looks through every action slot for your heals. A macro slot names the
-- spell it would cast now, so a macro'd heal is found too.
function Heals.Scan()
    wipe(Heals.slots)
    wipe(nameIn)
    for slot = 1, SLOTS do
        local kind, id, sub = GetActionInfo(slot)
        if kind == "spell" or (kind == "macro" and sub == "spell") then
            local name = C_Spell.GetSpellName(id)
            if names[name] then
                Heals.slots[#Heals.slots + 1] = slot
                nameIn[slot] = name
            end
        end
    end
end

-- The slots found as text ("Holy Light (slot 1)"), for /cha status.
function Heals.Found()
    local list = {}
    for _, slot in ipairs(Heals.slots) do
        list[#list + 1] = L["%s (slot %d)"]:format(nameIn[slot], slot)
    end
    return list
end

-- Your heals, and where they sit on your action bars.
--
-- CantHealAnnounce asks the game one thing: can any of your heals be cast right
-- now? The game answers that per action bar button (the dark sweep a stun or
-- a silence puts on a button, the blue tint of a spell you can't afford), so
-- the heals have to be on a bar. Any bar counts, shown or hidden, and so does
-- a macro that casts one.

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
-- The same slots as text ("Holy Light (slot 1)"), for /cha status.
Heals.found = {}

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
    wipe(Heals.found)
    for slot = 1, SLOTS do
        local kind, id, sub = GetActionInfo(slot)
        if kind == "spell" or (kind == "macro" and sub == "spell") then
            local name = C_Spell.GetSpellName(id)
            if names[name] then
                Heals.slots[#Heals.slots + 1] = slot
                Heals.found[#Heals.found + 1] = L["%s (slot %d)"]:format(name, slot)
            end
        end
    end
end

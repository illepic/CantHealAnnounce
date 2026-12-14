-- CantHealAnnounce, for healers: tells your party or raid when you can't heal,
-- and when you can again.
--
-- You can't heal when none of the heals on your action bars can be cast. Three
-- causes are announced:
--   * crowd control: a stun, a fear, a silence, an interrupt that locks the
--     school. The game puts a "loss of control" lock on every spell the effect
--     blocks, so a root or a disarm, which leave your heals alone, say nothing;
--   * no mana: you can't afford any of your heals;
--   * death.
-- So there's no list of effects to keep up to date: whatever locks your heals
-- counts.
--
-- The game's rules shape the rest:
--   * In boss fights and some other places the game hides values from addons
--     (they're "secret"): which effect is on you, how long it lasts. The lock
--     itself can still be read, so the message goes out without the details.
--   * The game sometimes blocks addon chat altogether. Then a line in your own
--     chat says what wasn't sent, and the message goes out if chat opens up
--     while you still can't heal.
-- Where the messages go is LibSink's job: by default its "Group" channel
-- (party chat in a party, raid chat in a raid, instance chat in groups the
-- game made), or whatever the player picks on the options page.
-- Heals.lua finds your heals on your action bars, Options.lua is the options
-- page and /cha.
--
-- Copyright (C) 2026 Garreth Stonecrash
-- Licensed under the GNU General Public License v3.0 or later. See LICENSE.

-- ADDON: this addon's folder name ("CantHealAnnounce").
-- ns: a table the game gives every file of this addon, shared between them.
local ADDON, ns = ...

-- The addon object. AceAddon turns ns into it, so every file reaches it as ns.
-- AceConsole adds Print and RegisterChatCommand; AceEvent, AceBucket and
-- AceTimer the events and the timer (below); LibSink adds Pour, which sends a
-- message wherever the player chose.
local CHA = LibStub("AceAddon-3.0"):NewAddon(ns, ADDON, "AceConsole-3.0", "AceEvent-3.0", "AceBucket-3.0", "AceTimer-3.0",
    "LibSink-2.0")

-- All player-facing text, looked up by its English wording (Locales\enUS.lua).
local L = LibStub("AceLocale-3.0"):GetLocale(ADDON)

local Heals = ns.Heals

-- Settings, all per profile:
--   healer: you heal with this profile. The player says so: nothing is
--           guessed from talents or gear. With a profile per talent set
--           (LibDualSpec, on the Profiles page) it follows your talents.
--   lock, mana, dead: announce each reason you can't heal
--   again: say when you can heal again, after crowd control
--   blockedText, againText: the two messages
--   sink: where the messages go, kept by LibSink (its output and that
--         output's sub section)
local defaults = {
    profile = {
        healer = true,
        lock = true,
        mana = true,
        dead = true,
        again = true,
        blockedText = L["Can't heal: {reason}!"],
        againText = L["I can heal again."],
        sink = { sink20OutputSink = "Channel" },
    },
}

-- LibSink's "Group" channel, by the name LibSink gives it in the game's
-- language: its settings keep a channel by that name.
local function groupChannel()
    for name, channel in pairs(LibStub("LibSink-2.0").channelMapping) do
        if channel == "GROUP" then return name end
    end
end

-- Seconds you must be able to heal, without a break, before your group counts
-- as told "I'm back". Crowd control often comes in chains, and at the end of
-- your mana every tick buys one more heal: without the wait, each gap would
-- send a message.
local HOLD = { lock = 1.5, mana = 10, dead = 0 }

-- Seconds between looks while you can't heal (events alone can miss the end).
local LOOK = 0.5

-- What your group was last told: "lock", "mana", "dead", or nil (they think
-- you can heal).
local told
-- The reason whose message chat blocked, so your own chat says so only once.
local unsent
-- When you could heal again (GetTime), while the HOLD wait runs.
local clearSince
-- The repeating timer, while you can't heal or the HOLD wait runs.
local timer

-- Fill a message's {words} from values ({ reason = ... }). Any other {word},
-- such as the raid markers {skull} or {star}, is left for the game's chat to
-- handle.
function CHA:Fill(text, values)
    return (text:gsub("{(%a+)}", values))
end

function CHA:OnInitialize()
    -- Saved settings in CantHealAnnounceDB, with profiles. `true` makes every
    -- character start on the shared "Default" profile.
    defaults.profile.sink.sink20ScrollArea = groupChannel()
    self.db = LibStub("AceDB-3.0"):New("CantHealAnnounceDB", defaults, true)
    -- LibDualSpec lets the player pick a profile for each talent set, and
    -- switches to it when the talent set changes.
    LibStub("LibDualSpec-1.0"):EnhanceDatabase(self.db, ADDON)
    self:UseProfile()
    self.db.RegisterCallback(self, "OnProfileChanged", "UseProfile")
    self.db.RegisterCallback(self, "OnProfileCopied", "UseProfile")
    self.db.RegisterCallback(self, "OnProfileReset", "UseProfile")
    self:SetupOptions()
end

-- Follow the current profile: point LibSink at its choice of where messages
-- go, and listen or not as its healer switch says.
function CHA:UseProfile()
    self:SetSinkStorage(self.db.profile.sink)
    self:Listen()
end

-- AceAddon calls this when you log in: read your class's heals and start
-- listening (Listen, below).
function CHA:OnEnable()
    Heals.Load()
    self:Listen()
end

-- Finds your heals on your bars, then looks.
function CHA:Scan()
    Heals.Scan()
    self:Check()
end

-- Chat ------------------------------------------------------------------------

-- Whether the messages go to a chat channel (and not just to your own screen).
function CHA:ToChat()
    return self.db.profile.sink.sink20OutputSink == "Channel"
end

-- Send one message through LibSink. Returns false if it goes to a chat channel
-- and the game is blocking addon chat right now or refuses the message.
local function send(msg)
    if CHA:ToChat() and C_ChatInfo.InChatMessagingLockdown() then return false end
    return (pcall(CHA.Pour, CHA, msg))
end

-- Say in your own chat that a message wasn't sent.
local function blocked(msg)
    CHA:Print(L["Chat is blocked, so this wasn't announced: %s"]:format(msg))
end

-- Why you can't heal ----------------------------------------------------------

-- The lock on one of your heals: true or false, and the game's facts about it
-- (when it started, how long it lasts). nil if the game won't say.
-- Forever can hide some values from addons ("secret" values); comparing one,
-- or using it in an `if`, is an error, so issecretvalue is asked first.
local function lockOn(slot)
    local info = C_ActionBar.GetActionLossOfControlCooldownInfo(slot)
    if not info then return false end
    local on = info.isActive
    if issecretvalue(on) then return nil end
    return on, info
end

-- Why you can't heal right now: "dead", "lock" (crowd control, with the lock's
-- facts as a second value) or "mana". nil if you can, or if the game won't say.
-- You can't heal when none of your heals can be cast: one heal left free
-- (another school, a cheaper rank) means you still can.
function CHA:Reason()
    if #Heals.slots == 0 then return nil end   -- no heal on a bar: nothing to ask
    local dead = UnitIsDeadOrGhost("player")
    if not issecretvalue(dead) and dead then return "dead" end

    -- How many loss of control effects are on you. None: no need to ask the buttons.
    local count = C_LossOfControl.GetActiveLossOfControlDataCount()
    local allLocked = issecretvalue(count) or count > 0
    local allDry = true
    local lock
    for _, slot in ipairs(Heals.slots) do
        if allLocked then
            local on, info = lockOn(slot)
            if on then lock = lock or info else allLocked = false end
        end
        -- usable: you could cast it now. noMana: you can't, for lack of mana.
        local usable, noMana = IsUsableAction(slot)
        if issecretvalue(usable) or issecretvalue(noMana) or usable or not noMana then allDry = false end
    end
    if allLocked then return "lock", lock end
    if allDry then return "mana" end
end

-- Whether one of the effects on you (d, one of the game's `count` effects) is
-- the one behind your heals' lock: the only one there is, or the one ending
-- when the lock ends.
local function causes(d, count, lockEnd)
    if count == 1 then return true end
    local start, length = d.startTime, d.duration
    if not lockEnd or issecretvalue(start) or issecretvalue(length) or not start or not length then return false end
    return math.abs(start + length - lockEnd) < 0.2
end

-- The words for the crowd control locking your heals: the game's own
-- ("Stunned"), with the seconds left when it has them. A plain "crowd
-- controlled" when the game hides the details.
local function lockWords(lock)
    local count = C_LossOfControl.GetActiveLossOfControlDataCount()
    if issecretvalue(count) then return L["crowd controlled"] end
    -- When the lock ends, if the game says when it started and how long it lasts.
    local start, length = lock.startTime, lock.duration
    local lockEnd = not issecretvalue(start) and not issecretvalue(length) and start and length and start + length
    for i = 1, count do
        local d = C_LossOfControl.GetActiveLossOfControlData(i)
        if d and causes(d, count, lockEnd) then
            local text, left = d.displayText, d.timeRemaining
            if issecretvalue(text) or not text or text == "" then break end
            if not issecretvalue(left) and left and left >= 1 then
                return L["%s, %d sec"]:format(text, math.floor(left + 0.5))
            end
            return text
        end
    end
    return L["crowd controlled"]
end

-- The words that fill {reason}. lock: the lock's facts, for "lock".
function CHA:ReasonWords(reason, lock)
    if reason == "lock" then return lockWords(lock) end
    if reason == "mana" then return L["out of mana"] end
    return L["dead"]
end

-- Looking and telling ---------------------------------------------------------

-- Forget everything: nobody to tell, or nothing left to watch.
local function reset()
    told, unsent, clearSince = nil, nil, nil
    if timer then
        CHA:CancelTimer(timer)
        timer = nil
    end
end

-- Keep looking every LOOK seconds, until reset.
local function keepLooking()
    if not timer then timer = CHA:ScheduleRepeatingTimer("Check", LOOK) end
end

-- Starts or stops listening. The addon only listens while the profile is set
-- as a healer and your class has heals (the options page says when it has
-- none): otherwise no event reaches it and nothing runs. Called at login, and
-- when the healer switch or the profile changes. Before login your heals
-- aren't read yet, so nothing starts.
-- AceBucket gathers events that come in bursts into one call a moment later.
function CHA:Listen()
    self:UnregisterAllBuckets()
    reset()
    if not (Heals.Any() and self.db.profile.healer) then return end

    -- Your bars, macros or spells changed: find your heals again.
    self:RegisterBucketEvent({ "PLAYER_ENTERING_WORLD", "SPELLS_CHANGED", "ACTIONBAR_SLOT_CHANGED", "UPDATE_MACROS" },
        0.5, "Scan")
    -- Something that can stop or free your heals happened: look again.
    self:RegisterBucketEvent({ "LOSS_OF_CONTROL_ADDED", "LOSS_OF_CONTROL_UPDATE", "SPELL_UPDATE_USABLE", "PLAYER_DEAD",
        "PLAYER_ALIVE", "PLAYER_UNGHOST", "GROUP_ROSTER_UPDATE" }, 0.2, "Check")
    self:Scan()
end

-- Look whether you can heal, and tell your group what changed. Called on
-- every event that could change it, and every LOOK seconds while you can't.
function CHA:Check()
    local p = self.db.profile
    -- No heal on a bar, or not in a group (nobody to tell).
    if not (#Heals.slots > 0 and IsInGroup()) then return reset() end

    local reason, lock = self:Reason()
    if reason then
        clearSince = nil
        -- Tell the group once per reason. If chat is blocked, say so in your
        -- own chat once, and try again on the next look.
        if p[reason] and told ~= reason then
            local text = self:Fill(p.blockedText, { reason = self:ReasonWords(reason, lock) })
            if send(text) then
                told, unsent = reason, nil
            elseif unsent ~= reason then
                unsent = reason
                blocked(text)
            end
        end
        return keepLooking()
    end

    -- You can heal. If the group was told otherwise, wait HOLD seconds before
    -- counting it as over.
    unsent = nil
    if not told then return reset() end
    clearSince = clearSince or GetTime()
    if GetTime() - clearSince < HOLD[told] then return keepLooking() end
    -- After crowd control, say so. Mana coming back says nothing: one heal's
    -- worth isn't "I can heal again".
    if told == "lock" and p.again then send(p.againText) end
    reset()
end

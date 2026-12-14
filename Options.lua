-- The options page (Esc > Options > AddOns > CantHealAnnounce) and the /cha
-- commands, both built by AceConfig from the one table below. The Output
-- section (where messages go) comes from LibSink, Profiles from AceDBOptions
-- and LibDualSpec (a profile for each talent set).

-- ADDON: this addon's folder name. ns: the table shared by this addon's files.
local ADDON, ns = ...
-- The addon object, made from ns in CantHealAnnounce.lua.
local CHA = ns
-- All player-facing text (Locales\enUS.lua).
local L = LibStub("AceLocale-3.0"):GetLocale(ADDON)

local Heals = ns.Heals

-- The addon's icon (the game's own polymorph rabbit icon), shown in the introduction.
local ICON = "Interface\\Icons\\Spell_Magic_PolymorphRabbit"
-- Crop the icon's built-in border: left, right, top, bottom, as fractions.
local TRIM = { 0.07, 0.93, 0.07, 0.93 }

-- Chat messages stop at 255 bytes. Leave room for what {reason} becomes.
local MAX_TEXT = 200

-- Makes the check for a message typed in the options or with /cha ...text.
-- placeholder: what the text must have in it ("{reason}"), or nil when it only
-- can't be empty. AceConfig shows a returned string as the error and keeps
-- the old text; true accepts it.
local function textCheck(placeholder)
    return function(_, value)
        if strtrim(value) == "" then return L["The text can't be empty."] end
        if placeholder and not value:find(placeholder, 1, true) then
            return L["The text needs %s in it."]:format(placeholder)
        end
        if #value > MAX_TEXT then return L["Keep the text to %d characters or fewer."]:format(MAX_TEXT) end
        return true
    end
end

-- Text in the colour the game's chat uses for that kind of message
-- (chatType: "WHISPER_INFORM", "PARTY"...).
local function inChatColor(chatType, text)
    local c = ChatTypeInfo[chatType]   -- the colour, as r, g, b from 0 to 1
    return CreateColor(c.r, c.g, c.b):WrapTextInColorCode(text)
end

-- A message written as a party line from you, for the live previews under the
-- text boxes.
local function previewLine(text)
    return inChatColor("PARTY", L["[Party] %s: %s"]:format(UnitName("player"), text))
end

-- The "can't heal" message with an example reason filled in.
local function exampleBlocked()
    return CHA:Fill(CHA.db.profile.blockedText, { reason = L["%s, %d sec"]:format(LOSS_OF_CONTROL_DISPLAY_STUN, 4) })
end

-- The Preview button and /cha test: print your messages in your own chat.
-- Nothing is sent.
function CHA:Preview()
    local p = self.db.profile
    self:Print(exampleBlocked())
    self:Print(self:Fill(p.blockedText, { reason = L["out of mana"] }))
    self:Print(self:Fill(p.blockedText, { reason = L["dead"] }))
    self:Print(p.againText)
end

-- The Status button and /cha status: print what the addon sees right now, so
-- "why didn't it say anything?" has an answer.
function CHA:Status()
    if not Heals.Any() then
        self:Print(L["Your class has no heals, so there's nothing to announce."])
        return
    end
    local profile = self.db:GetCurrentProfile()
    if self.db.profile.healer then
        self:Print(L["Profile %s: set as a healer."]:format(profile))
    else
        self:Print(L["Profile %s: not set as a healer, so nothing is announced."]:format(profile))
    end
    -- Your bars as they are now: with the healer switch off, nothing else looks at them.
    Heals.Scan()
    if #Heals.slots > 0 then
        self:Print(L["Watching: %s"]:format(table.concat(Heals.Found(), ", ")))
    else
        self:Print(L["None of your heals is on an action bar. Put one there: %s"]:format(table.concat(Heals.Names(), ", ")))
    end
    -- LibSink's output, and its sub section when it has one ("Channel: Group").
    local sink = self.db.profile.sink
    local output, area = sink.sink20OutputSink, sink.sink20ScrollArea
    self:Print(L["Output: %s"]:format(area and L["%s: %s"]:format(output, area) or output))
    if not IsInGroup() then
        self:Print(L["You're not in a group, so nothing is sent."])
    end
    if self:ToChat() and C_ChatInfo.InChatMessagingLockdown() then
        self:Print(L["The game is blocking addon chat right now."])
    end
    local reason, lock = self:Reason()
    if reason then
        self:Print(L["Right now you can't heal: %s."]:format(self:ReasonWords(reason, lock)))
    else
        self:Print(L["Right now you can heal."])
    end
end

-- The whole options table, which AceConfig turns into both the options page
-- and the /cha commands. Each entry's key is also its /cha command name.
function CHA:GetOptions()
    -- LibSink's own options: where the messages go. Shown as a section of our page.
    local output = self:GetSinkAce3OptionsDataTable()
    output.inline = true
    output.order = 4

    return {
        type = "group",
        name = ADDON,
        -- By default, each option reads and writes the profile setting of the
        -- same name (healer, lock, mana, dead, again, blockedText, againText).
        get = function(info) return self.db.profile[info[#info]] end,
        set = function(info, v) self.db.profile[info[#info]] = v end,
        args = {
            -- The icon, one line about the addon, and its version.
            intro = {
                type = "description", order = 0, fontSize = "medium",
                image = ICON, imageCoords = TRIM, imageWidth = 40, imageHeight = 40,
                name = function()
                    local version = C_AddOns.GetAddOnMetadata(ADDON, "Version")   -- from the .toc
                    return L["Tells your party or raid when you can't heal, and when you can again."]
                        .. "\n|cff999999" .. L["Version %s"]:format(version) .. "|r"
                end,
            },
            -- A line saying the addon has nothing for your class (a Warrior, for example).
            wrongClass = {
                type = "description", order = 0.5, fontSize = "medium",
                name = L["Your class has no heals, so there's nothing to announce."],
                hidden = function() return Heals.Any() end,
            },
            -- What it needs from you: a heal on a bar, and the switch below.
            needs = {
                type = "description", order = 1,
                name = L["It needs at least one of your heals on an action bar (any bar, shown or hidden; a macro that casts one counts). You can't heal when none of those heals can be cast."] .. "\n",
            },
            -- Kept in the profile like the rest, so with a profile per talent
            -- set it follows your talents. Changing it starts or stops the listening.
            healer = {
                type = "toggle", order = 1.5, width = "full", name = L["I heal with this profile"],
                desc = L["Turn this off in a profile you use when you don't heal (a Retribution Paladin, a Feral Druid), so it stays quiet. On the Profiles page you can pick a profile for each talent set, and this then follows your talents."],
                set = function(_, v)
                    self.db.profile.healer = v
                    self:Listen()
                end,
            },
            -- Which reasons are announced.
            reasons = {
                type = "group", inline = true, order = 2, name = L["Announce when I can't heal because of"],
                args = {
                    lock = { type = "toggle", order = 1, name = L["Crowd control"],
                        desc = L["Stuns, fears, silences, interrupts that lock your healing school: anything that locks your heals. Roots and disarms don't, so they aren't announced."] },
                    mana = { type = "toggle", order = 2, name = L["No mana"],
                        desc = L["You can't afford any of the heals on your bars."] },
                    dead = { type = "toggle", order = 3, name = L["Death"],
                        desc = L["You died."] },
                    again = { type = "toggle", order = 4, width = "full", name = L["Say when I can heal again"],
                        desc = L["Sent when crowd control ends. Mana coming back and being resurrected say nothing."] },
                },
            },
            -- Where the messages go: a line about the starting choice, then LibSink's section.
            where = {
                type = "description", order = 3,
                name = L["Messages start out going to the Group channel: party chat in a party, raid chat in a raid, instance chat in groups the game made for you (dungeon finder, battlegrounds). Pick another output below. Not in a group, nothing is sent, since there's no group to tell."] .. "\n",
            },
            output = output,
            -- The two messages, each with a live preview, and the buttons.
            messages = {
                type = "group", inline = true, order = 5, name = L["Messages"],
                args = {
                    placeholders = { type = "description", order = 0,
                        name = L["{reason} is replaced with why you can't heal: the game's own words for the crowd control and the seconds left (when the game lets addons read them), or that you're out of mana or dead."] .. "\n" },
                    blockedText = { type = "input", order = 1, width = "full", name = L["Can't heal text"],
                        desc = L["Sent to your group when you can't heal."],
                        validate = textCheck("{reason}") },
                    blockedPreview = { type = "description", order = 2, name = function() return previewLine(exampleBlocked()) end },
                    againText = { type = "input", order = 3, width = "full", name = L["Can heal again text"],
                        desc = L["Sent to your group when crowd control ends."],
                        validate = textCheck(),
                        disabled = function() return not self.db.profile.again end },
                    againPreview = { type = "description", order = 4, name = function() return previewLine(self.db.profile.againText) end },
                    test = { type = "execute", order = 5, name = L["Preview"],
                        desc = L["Show your messages in your own chat. Nothing is sent."],
                        func = function() self:Preview() end },
                    status = { type = "execute", order = 6, name = L["Status"],
                        desc = L["Show in your own chat what CantHealAnnounce sees right now: the healer switch, your heals, where messages go."],
                        func = function() self:Status() end },
                },
            },
        },
    }
end

-- Register the options page, its Profiles sub-page and the /cha commands.
-- Called once from OnInitialize.
function CHA:SetupOptions()
    local AceConfig, AceConfigDialog = LibStub("AceConfig-3.0"), LibStub("AceConfigDialog-3.0")
    AceConfig:RegisterOptionsTable(ADDON, self:GetOptions())
    -- The page's ID in the game's Settings window, so /cha can open it.
    local _, categoryID = AceConfigDialog:AddToBlizOptions(ADDON, ADDON)
    self.categoryID = categoryID

    -- The Profiles page, made by AceDBOptions from our saved settings.
    -- LibDualSpec adds the choice of a profile for each talent set to it.
    local profiles = LibStub("AceDBOptions-3.0"):GetOptionsTable(self.db)
    LibStub("LibDualSpec-1.0"):EnhanceOptions(profiles, self.db)
    AceConfig:RegisterOptionsTable(ADDON .. "_Profiles", profiles)
    AceConfigDialog:AddToBlizOptions(ADDON .. "_Profiles", L["Profiles"], ADDON)

    self:RegisterChatCommand("cha", "ChatCommand")
    self:RegisterChatCommand("canthealannounce", "ChatCommand")
end

-- The options page.
function CHA:OpenOptions()
    Settings.OpenToCategory(self.categoryID)
end

-- /cha opens the options page; /cha <option> [value] changes one setting;
-- /cha help lists them. input: whatever was typed after the command.
function CHA:ChatCommand(input)
    input = strtrim(input)
    if input == "" then
        self:OpenOptions()
        return
    end
    -- AceConfigCmd lists every option when given nothing.
    if input:lower() == "help" then input = "" end
    LibStub("AceConfigCmd-3.0"):HandleCommand("cha", ADDON, input)
end

-- English text for CantHealAnnounce: the options page, the default wording of
-- the two messages, and chat lines. Other languages go in their own file next
-- to this one.
-- L: the English text. `true` makes English the default, used for any text
-- another language doesn't have. Each line below sets a text to itself.
local L = LibStub("AceLocale-3.0"):NewLocale("CantHealAnnounce", "enUS", true)
-- AceLocale returns nil when this language isn't needed; then skip the file.
if not L then return end

-- Default message text (players can change it in the options)
L["Can't heal: {reason}!"] = true
L["I can heal again."] = true

-- What {reason} becomes
L["%s, %d sec"] = true               -- the game's word for the crowd control, the seconds left: "Stunned, 4 sec"
L["crowd controlled"] = true         -- when the game hides which crowd control it is
L["out of mana"] = true
L["dead"] = true

-- Options
L["Tells your party or raid when you can't heal, and when you can again."] = true
L["Version %s"] = true
L["It needs at least one of your heals on an action bar (any bar, shown or hidden; a macro that casts one counts). You can't heal when none of those heals can be cast."] = true
L["I heal with this profile"] = true
L["Turn this off in a profile you use when you don't heal (a Retribution Paladin, a Feral Druid), so it stays quiet. On the Profiles page you can pick a profile for each talent set, and this then follows your talents."] = true
L["Announce when I can't heal because of"] = true
L["Crowd control"] = true
L["Stuns, fears, silences, interrupts that lock your healing school: anything that locks your heals. Roots and disarms don't, so they aren't announced."] = true
L["No mana"] = true
L["You can't afford any of the heals on your bars."] = true
L["Death"] = true
L["You died."] = true
L["Say when I can heal again"] = true
L["Sent when crowd control ends. Mana coming back and being resurrected say nothing."] = true
L["Messages start out going to the Group channel: party chat in a party, raid chat in a raid, instance chat in groups the game made for you (dungeon finder, battlegrounds). Pick another output below. Not in a group, nothing is sent, since there's no group to tell."] = true
L["Messages"] = true
L["{reason} is replaced with why you can't heal: the game's own words for the crowd control and the seconds left (when the game lets addons read them), or that you're out of mana or dead."] = true
L["Can't heal text"] = true
L["Sent to your group when you can't heal."] = true
L["Can heal again text"] = true
L["Sent to your group when crowd control ends."] = true
L["The text needs %s in it."] = true     -- %s: what it needs, "{reason}"
L["The text can't be empty."] = true
L["Keep the text to %d characters or fewer."] = true
L["[Party] %s: %s"] = true           -- live preview of a party message
L["Preview"] = true
L["Show your messages in your own chat. Nothing is sent."] = true
L["Status"] = true
L["Show in your own chat what CantHealAnnounce sees right now: the healer switch, your heals, where messages go."] = true
L["Profiles"] = true

-- Chat
L["Chat is blocked, so this wasn't announced: %s"] = true

-- /cha status (the first line is also on the options page)
L["Your class has no heals, so there's nothing to announce."] = true
L["Profile %s: set as a healer."] = true     -- %s: the current profile's name
L["Profile %s: not set as a healer, so nothing is announced."] = true
L["%s (slot %d)"] = true             -- a heal and its action slot: "Holy Light (slot 1)"
L["Watching: %s"] = true
L["None of your heals is on an action bar. Put one there: %s"] = true
L["Output: %s"] = true               -- where messages go: LibSink's output, as below
L["%s: %s"] = true                   -- an output and its sub section: "Channel: Group"
L["You're not in a group, so nothing is sent."] = true
L["The game is blocking addon chat right now."] = true
L["Right now you can't heal: %s."] = true
L["Right now you can heal."] = true

-- luacheck settings: run `luacheck .` in this folder.
std = "lua51"
max_line_length = false
self = false   -- methods (CHA:Name) may leave self unused
exclude_files = { "Libs/", "dist/" }

-- Saved settings, written by the game.
globals = { "CantHealAnnounceDB" }

-- WoW API the addon reads. Add a name here when the code starts using it.
read_globals = {
    "LibStub", "issecretvalue", "strtrim", "wipe", "CopyTable", "CreateColor", "ChatTypeInfo", "Settings", "GetTime",
    "C_Spell", "C_ChatInfo", "C_AddOns", "C_ActionBar", "C_LossOfControl", "LOSS_OF_CONTROL_DISPLAY_STUN",
    "GetActionInfo", "IsUsableAction",
    "UnitClass", "UnitName", "UnitIsDeadOrGhost", "IsInGroup",
}

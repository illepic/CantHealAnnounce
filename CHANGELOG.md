# Changelog

## 1.1.1

- Fixed: a profile you picked could be forgotten at the next login, putting you back on Default. It happened when another addon, such as Questie, came with a newer Ace3 than this one. This addon now comes with the latest Ace3 code, which saves your choice under your character's full name (first name and surname).
- **After updating, check your profile.** If you picked one other than Default, you may need to pick it once more, and to set up **Enable spec profiles** again. The profiles themselves are kept.

## 1.1.0

- New: a profile for each talent set. On the Profiles page, tick **Enable spec profiles** and pick a profile for each talent set. The addon then switches profile when you change talents (LibDualSpec).
- Changed: "I heal on this character" is now "I heal with this profile". It's saved in the profile instead of per character, so it can be on for your healing talents and off for the others.
- **After updating, the switch is turned on in every profile.** If you had turned it off on a character, turn it off again there (`/cha healer off`).
- `/cha status` names the profile in use.
- The Profiles page is the standard Ace3 one again: its "Current Profile" line is no longer widened.

## 1.0.3

- Lighter: with "I heal on this character" turned off, the addon no longer watches your bars or spells at all. `/cha status` still shows your heals.

## 1.0.2

- New icon: the polymorph rabbit, the same one as on CurseForge.

## 1.0.1

- The options page now says so when your class has no heals.

## 1.0.0

- First release. Tells your party or raid when you can't heal: crowd control that locks your heals (stuns, fears, silences, school lockouts), no mana, or death.
- Says "I can heal again" when crowd control ends.
- Messages go to party, raid or instance chat, whichever fits your group. The Output section of the options (LibSink) lets you pick another channel or your own screen only.
- Options page, `/cha` commands and profiles. `/cha status` shows what it sees right now.

# CantHealAnnounce

A small WoW: Forever addon for healers. It tells your party or raid the moment you can't heal, and when you can again:

> **[Party] Garreth Stonecrash:** Can't heal: Stunned, 4 sec!
>
> **[Party] Garreth Stonecrash:** I can heal again.

## Install

1. Download `CantHealAnnounce-<version>.zip` from the [Releases page](https://github.com/illepic/CantHealAnnounce/releases/latest).
2. Extract it into `World of Warcraft\_forever_\Interface\AddOns`, so that you end up with `AddOns\CantHealAnnounce\CantHealAnnounce.toc`.
3. Restart the game, then type `/cha` to open the options.

## What counts as "can't heal"

CantHealAnnounce asks the game one thing: can any of your heals be cast right now? Three things say no.

| Reason | Option | What it means | Message |
| --- | --- | --- | --- |
| Crowd control | `lock` | Something locks your heals: a stun, a fear, a silence, a sap, a polymorph, mind control, an interrupt that locks your healing school | `Can't heal: Stunned, 4 sec!` |
| No mana | `mana` | You can't afford any of the heals on your bars | `Can't heal: out of mana!` |
| Death | `dead` | You died | `Can't heal: dead!` |

All three start on. Each is announced once, not over and over.

There's no list of spells or effects behind this. The game itself puts a lock on every spell an effect blocks (the dark sweep you see on your action buttons), and CantHealAnnounce reads that lock on your heals. So:

- **Roots, disarms and slows say nothing.** They leave your heals alone.
- **An interrupt counts** when it locks the school your heals are in.
- **You can't heal when none of your heals can be cast.** If one is still free (another school, a rank you can still afford), nothing is sent.

## When you can heal again

When crowd control ends, CantHealAnnounce says so (`I can heal again.`). It waits a moment first, so a stun followed straight by a fear is one "can't heal" and one "can heal again", not four messages.

Mana coming back and being resurrected say nothing: enough mana for one heal isn't "I can heal again". Turn the message off with **Say when I can heal again** or `/cha again off`.

## What it needs

- **To know you heal.** CantHealAnnounce doesn't guess that from your talents or gear, so there's a switch: **I heal on this character** (`/cha healer`). It starts on and is kept per character. Turn it off on a character that doesn't heal, such as a Retribution Paladin or a Feral Druid, so it stays quiet.
- **A heal on an action bar.** The game answers "can this be cast?" per action bar button. Any bar counts, shown or hidden, and so does a macro that casts a heal.

| Class | Heals it looks for |
| --- | --- |
| Paladin | Holy Light, Flash of Light |
| Priest | Lesser Heal, Heal, Greater Heal, Flash Heal |
| Druid | Healing Touch, Regrowth |
| Shaman | Healing Wave, Lesser Healing Wave, Chain Heal |

Every rank counts. `/cha status` shows what it found: the healer switch, your heals and their slots, where messages go, and whether you can heal right now.

## Where the messages go

Messages start out going to the **Group** channel, which picks the chat that fits the group you're in at that moment:

| You're in | Message goes to |
| --- | --- |
| A party | Party chat |
| A raid | Raid chat |
| A group the game made for you (dungeon finder, battleground) | Instance chat |
| Not in a group | Nothing is sent, since there's no group to tell |

The **Output** section of the options comes from [LibSink](https://www.curseforge.com/wow/addons/libsink-2-0), so you can pick another output there: one fixed channel (party, raid, instance...), or your own screen only (your chat window, the game's error text, floating combat text), for when you'd rather say it yourself.

## Commands

| Command | What it does |
| --- | --- |
| `/cha` | Open the options page |
| `/cha help` | List every option you can change from chat |
| `/cha healer [on\|off]` | Whether you heal on this character |
| `/cha lock [on\|off]` | Announce crowd control |
| `/cha mana [on\|off]` | Announce running out of mana |
| `/cha dead [on\|off]` | Announce your death |
| `/cha again [on\|off]` | Say when you can heal again |
| `/cha output` | List the outputs you can send messages to |
| `/cha blockedtext <text>` | Wording for "can't heal". `{reason}` is filled in |
| `/cha againtext <text>` | Wording for "I can heal again" |
| `/cha test` | Preview the messages in your own chat |
| `/cha status` | Show what CantHealAnnounce sees right now |

Default wording:

| Message | Default |
| --- | --- |
| Can't heal | `Can't heal: {reason}!` |
| Can heal again | `I can heal again.` |

`{reason}` becomes the game's own words for the crowd control and the seconds left (`Stunned, 4 sec`), `out of mana` or `dead`. The "can't heal" message must contain `{reason}`, and each message can be up to 200 characters.

## Limits

- WoW: Forever only (interface 16001).
- **Blocked chat.** The game sometimes blocks addon chat messages. When that happens, CantHealAnnounce prints a line in your own chat instead, and sends the message if chat opens up while you still can't heal.
- **Raid warning.** LibSink's channel list has it, but only the raid leader and assistants can send one; from anyone else it goes nowhere.
- **Hidden details.** In boss fights and some other places the game hides which effect is on you and how long it lasts. The message then says `crowd controlled` instead of `Stunned, 4 sec`.
- Your heals have to be on an action bar. Heals cast only by click-casting on unit frames, with none on any bar, aren't seen.

## Building and releasing

Check the code with [luacheck](https://github.com/lunarmodules/luacheck) (settings in `.luacheckrc`; the bundled libraries are skipped):

```powershell
luacheck .
```

Build a zip locally (for testing):

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

This writes `dist\CantHealAnnounce-<version>.zip`.

To release a new version:

1. Add a `## X.Y.Z` section at the top of `CHANGELOG.md` and set `## Version: X.Y.Z` in `CantHealAnnounce.toc`.
2. Commit and push.
3. Tag and push the tag:

   ```powershell
   git tag -a vX.Y.Z -m "CantHealAnnounce X.Y.Z"
   git push origin vX.Y.Z
   ```

The [Release workflow](.github/workflows/release.yml) then runs the [BigWigs packager](https://github.com/BigWigsMods/packager) (settings in `.pkgmeta`): it builds the zip, publishes the GitHub release with the changelog, and uploads the same zip and changelog to CurseForge for WoW Forever. Tags with `beta` or `alpha` in them are published as beta or alpha.

## Credits

- Built on [Ace3](https://github.com/WoWUIDev/Ace3) (AceAddon, AceConsole, AceEvent, AceBucket, AceTimer, AceDB, AceDBOptions, AceLocale, AceGUI, AceConfig), included in `Libs` under its own licence (`Libs/Ace3-LICENSE.txt`).
- Where messages go is handled by [LibSink-2.0](https://www.curseforge.com/wow/addons/libsink-2-0) by Funkeh and Rabbit, included in `Libs`.

## Licence

Copyright (C) 2026 Garreth Stonecrash. GPL-3.0-or-later. See [LICENSE](LICENSE).

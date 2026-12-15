# CantHealAnnounce

A small WoW: Forever addon for healers. It tells your party or raid when you can't heal, and when you can again:

> **[Party] Garreth Stonecrash:** Can't heal: Stunned, 4 sec!
>
> **[Party] Garreth Stonecrash:** I can heal again.

## Install

Get it on [CurseForge](https://www.curseforge.com/wow/addons/canthealannounce) with the CurseForge app, or install it by hand:

1. Download `CantHealAnnounce-<version>.zip` from the [Releases page](https://github.com/illepic/CantHealAnnounce/releases/latest).
2. Extract it into `World of Warcraft\_forever_\Interface\AddOns`, so that you end up with `AddOns\CantHealAnnounce\CantHealAnnounce.toc`.
3. Restart the game, then type `/cha` to open the options.

## What counts as "can't heal"

You can't heal when none of the heals on your action bars can be cast. CantHealAnnounce announces three causes:

| Reason | Option | What it means | Message |
| --- | --- | --- | --- |
| Crowd control | `lock` | Something locks your heals: a stun, a fear, a silence, a sap, a polymorph, mind control, an interrupt that locks your healing school | `Can't heal: Stunned, 4 sec!` |
| No mana | `mana` | You can't afford any of the heals on your bars | `Can't heal: out of mana!` |
| Death | `dead` | You died | `Can't heal: dead!` |

All three are turned on by default, and each is announced once.

CantHealAnnounce doesn't keep a list of crowd control effects. The game locks every spell an effect blocks (the dark sweep on your action buttons), and the addon checks that lock on your heals. That means:

- **Roots, disarms and slows aren't announced**, because they don't stop you casting heals.
- **Interrupts are announced** when they lock the school your heals are in.
- **Nothing is sent while you can still cast one of your heals**, for example one from another school, or a rank you can still afford.

## When you can heal again

When crowd control ends, CantHealAnnounce sends `I can heal again.` It waits 1.5 seconds first, so a stun followed by a fear gives one "can't heal" and one "can heal again" instead of four messages.

There's no message when your mana comes back or when you're resurrected. To turn the message off, untick **Say when I can heal again** in the options or type `/cha again off`.

## What it needs

- **The "I heal with this profile" option turned on** (`/cha healer`). It's on by default and saved in the profile. Turn it off in a profile you use when you don't heal, such as a Retribution Paladin or a Feral Druid, so the addon stays quiet.
- **At least one heal on an action bar.** The addon can only check spells that are on an action bar. Any bar works, visible or hidden, and a macro that casts a heal counts too.

| Class | Heals it looks for |
| --- | --- |
| Paladin | Holy Light, Flash of Light |
| Priest | Lesser Heal, Heal, Greater Heal, Flash Heal |
| Druid | Healing Touch, Regrowth |
| Shaman | Healing Wave, Lesser Healing Wave, Chain Heal |

Any rank works. `/cha status` shows what the addon found: the profile in use and its healer option, your heals and their slots, where messages go, and whether you can heal right now.

## Healing with only one of your talent sets

If you heal with one talent set and not with the other, give each its own profile. The addon then changes profile when you change talents:

1. Open the **Profiles** page, under CantHealAnnounce in the options.
2. Tick **Enable spec profiles**.
3. Pick a profile for each talent set. To make a new profile for the talent set you're using now, type a name in the **New** box.
4. With each talent set active, set **I heal with this profile** the way you want it: on for the one you heal with, off for the other.

The choice of profiles is saved per character. This part is provided by [LibDualSpec](https://www.curseforge.com/wow/addons/libdualspec-1-0).

## Where the messages go

By default, messages go to the **Group** channel, which uses the chat for the group you're in:

| You're in | Message goes to |
| --- | --- |
| A party | Party chat |
| A raid | Raid chat |
| A group the game made for you (dungeon finder, battleground) | Instance chat |
| Not in a group | Nothing is sent |

To send messages somewhere else, use the **Output** section of the options (provided by [LibSink](https://www.curseforge.com/wow/addons/libsink-2-0)). You can pick a single channel such as party, raid or instance, or show the message only on your own screen: your chat window, the game's error text or floating combat text.

## Commands

| Command | What it does |
| --- | --- |
| `/cha` | Open the options page |
| `/cha help` | List every option you can change from chat |
| `/cha healer [on\|off]` | Whether you heal with the profile in use |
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

`{reason}` is replaced with the game's name for the crowd control and the seconds left (`Stunned, 4 sec`), or with `out of mana` or `dead`. The "can't heal" message must contain `{reason}`, and each message can be up to 200 characters.

## Limits

- WoW: Forever only (interface 16001).
- **Blocked chat.** The game sometimes blocks chat messages from addons. When that happens, CantHealAnnounce shows the message in your own chat window instead, and sends it to your group if chat becomes available while you still can't heal.
- **Raid warning.** LibSink's channel list includes raid warning, but only the raid leader and assistants can send one. From anyone else the message isn't delivered.
- **Hidden details.** In boss fights and some other places the game hides which effect is on you and how long it lasts. The message then says `crowd controlled` instead of `Stunned, 4 sec`.
- **Click-casting only.** If you cast heals only by clicking unit frames and have none on an action bar, the addon can't see them.

## My other addons

All on CurseForge:

- [EmergencyAnnounce](https://www.curseforge.com/wow/addons/emergencyannounce): tells your group when you use a protective cooldown on someone or a defensive cooldown on yourself.
- [WipeInsurance](https://www.curseforge.com/wow/addons/wipeinsurance): for paladins, shows who to Divine Intervention before a wipe so they can rez everyone.

## Building and releasing

Check the code with [luacheck](https://github.com/lunarmodules/luacheck) (settings in `.luacheckrc`; the bundled libraries are skipped):

```powershell
luacheck .
```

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
- A profile for each talent set is handled by [LibDualSpec-1.0](https://www.curseforge.com/wow/addons/libdualspec-1-0) by Adirelle and Nebula, included in `Libs` under its own licence (at the top of its file).

## Licence

Copyright (C) 2026 Garreth Stonecrash. GPL-3.0-or-later. See [LICENSE](LICENSE).

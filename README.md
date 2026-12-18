# WIRED Morph (3.3.5a)

A click-to-morph window for **dmorph** on WotLK 3.3.5a (12340), built for Warmane.
Race buttons, full tier and arena sets in one click, scale, single items, saved looks,
and your look comes back by itself after every loading screen.

The addon never touches game memory. It only types dmorph's own dot commands
(`.morph`, `.race`, `.gender`, `.scale`, `.item`) into the chat box for you, so it is
as safe as typing them yourself. **dmorph itself is not included**; get it from where
your server says it's allowed.



## Install

1. Copy the `WiredMorph` folder into `World of Warcraft/Interface/AddOns/`.
2. Make sure `dmorph.dll` is in the **main WoW folder** (next to `Wow.exe`), not only in
   the `dmorph` subfolder. `Injector.exe` loads `<WoW folder>\dmorph.dll`, and when the file
   isn't there it still prints `Inject SUCCESS!` while nothing happened.
3. Start WoW in window mode, run `Injector.exe` once the game is up, log in, type `/wm`.

New addon folders are only picked up when the client starts, so restart WoW once
(a `/reload` is not enough the first time).

## What's in the window

| Part | What it does |
|---|---|
| **Race M / F** | `.race` + gender: your own model as that race, so **gear still shows** |
| **me** | back to your real race, gender and size (keeps worn items) |
| **Sets** | one click wears the whole set. Right click = shadow version (priest T4+) |
| **Any display ID** | bare model morph: NPCs, creatures, bosses. Gear does not show on these |
| **Scale** | 0.3 to 3 |
| **Item** | left/right click cycles the slot, type an item id from wowhead, *wear* |
| **Saved looks** | name it, *save* / *load* / *del* (per character) |
| **Keep my look** | reapplies the look after loading screens, when dmorph forgets it |

Sets included:

- **Priest:** T1 Prophecy, T2 Transcendence, T3 Faith, T4 Incarnate, T5 Avatar,
  T6 Absolution (with the Sunwell belt, boots, bracers), S4 Brutal Gladiator's
  Mooncloth / Satin, S8 Wrathful Gladiator's Mooncloth / Satin
- **Mage:** T1 Arcanist, T2 Netherwind, T3 Frostfire, T4 Aldor, T5 Tirisfal,
  T6 Tempest (with the Sunwell pieces), S4 Brutal Gladiator's Silk

Tier item IDs are read from the 3.3.5a client's own `ItemSet.dbc` / `Item.dbc`;
arena IDs are from warcraft.wiki.gg / wowhead.

Commands: `/wm` window · `/wm undead f` race · `/wm 1234` display id · `/wm me` · `/wm again` reapply.

## Known limits

- **Bare race models** (the plain display IDs) ignore gear. That's the engine, not the addon.
  The race buttons use `.race` instead so gear shows.
- **Faces with `.race`:** your character's face/skin/hair numbers are reused on the new race.
  If a number doesn't exist for that race (Undead is the usual one), the face looks broken.
  dmorph has no command for face/skin/hair, so this can't be fixed from an addon.
  Hoods help, and the other gender sometimes fits.
- Press **F10** (dmorph's full reset) before your very first `/reload` with the addon, so it
  learns your real race.

## Linux (Proton / Wine)

Works fine. The injector has to run **inside the same Wine prefix** as the game. Double-clicking
`Injector.exe` in a file manager usually starts it in a different prefix, and then it can't see
`Wow.exe`. With Faugus Launcher, use the game's "additional application" (or a `.bat` that starts
`Wow.exe`, waits ~15 s, then starts the injector from the WoW folder):

```bat
@echo off
cd /d "z:\path\to\WoW_3.3.5"
start "" "z:/path/to/WoW_3.3.5/Wow.exe"
ping -n 16 127.0.0.1 >nul
start "" /d "z:\path\to\WoW_3.3.5" "z:/path/to/WoW_3.3.5/dmorph/Injector.exe"
```

## License

MIT

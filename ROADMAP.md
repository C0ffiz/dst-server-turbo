# Roadmap: server mod and client mod

One plan for two mods that work alone and better together:

- **DST Server Turbo**, this repository: only the server installs it.
- **DST Client Turbo**, [C0ffiz/dst-client-turbo](https://github.com/C0ffiz/dst-client-turbo): each player who wants it installs it, and it works on any server.

Written on 2026-12-31 for game version 770015 and [StarveJIT](https://github.com/f1sherb0y/StarveJIT) 1.3.0. "Engine" below means StarveJIT.

## To do

One step at a time. A step is done when its check passes, and nothing is published before that.

- [x] **1. Client mod: faster loading.** Done on 2026-12-31, [measured below](#where-loading-time-goes), not on the Workshop yet. The mod works from the main menu, times every loading, and remembers where the game's files and scripts are instead of asking every mod again. Going further than planned, it knows what each version of each mod replaces, so it also helps the first time on a new server.
  *Checked:* all 10,784 files and 2,283 scripts compared with a full search inside the game, none different, also after a mod started and stopped replacing a file, with the saved list damaged, and going from the caves to the surface. Outside the game, 360,000 random searches, none different. Not tested yet: a hosted world without caves, and someone else's PC.
- [x] **2. Windows with the whole engine.** Done on 2026-12-31, [measured below](#the-whole-engine-on-windows). Without the other DLL, the engine was as good or better in everything measured. So the client mod's performance page will use the engine's own FPS limit and smooth animation. Numbers do not tell how it feels to play: that is for the author to say.
- [ ] **3. Server mod: save without freezing on Windows too.** Linux copies the process, which Windows cannot do. Measure the three parts of a save (collect, turn into text, write). If turning into text is the big one, spread it over several ticks using scripts only, so that it works on every server with nothing to install.
  *Check:* the file is identical to a normal save made at the same instant; players joining, leaving and the server closing in the middle of it.
- [ ] **4. Hosted worlds: 60 updates per second.** The game's setting is `tick_rate` in the world's `cluster.ini`, and without it the game uses 15. See whether the game keeps the line when the world is edited in the menu. If so, the installer offers it and the server page shows the number.
- [ ] **5. Client mod: the menu.** Opens from the main menu and during the game:
  - **Graphics**: the same World and Screen options and presets as the server mod, now on any server.
  - **Performance**: engine on or off, FPS limit and smooth animation, with the engine's own controls.
  - **What weighs**: how much time each client mod takes, and the freezes, kept on the player's PC.
  - **Mods**: turn client mods on and off and reconnect, as in the server mod.
- [ ] **6. The two mods together.** The client mod comes in two halves, like the server mod: the Workshop item, and the engine installed by one command from GitHub. It is the same engine and the same installer, so whoever has already run it has nothing more to do.
  - The server mod's menu lists the client mod as On or Off for each player and, when it is off, opens the short instructions. The server's owner can hide this.
  - With both on, a single menu appears and each choice is saved in one place.
- [ ] **7. Measure what needs native code.** Path finding, decompression, light and network, as a share of the server's time in a fight with many creatures. Whatever takes less than 5% is dropped. The rest is offered to StarveJIT, which already has the structure for it, instead of a second engine of our own to repair at every game update.
- [ ] **8. Small things in the client mod, only if they show up in the measurements:** menu and scrolling speed at high FPS, main menu news delay, reading the information of mods that are off.

Publishing either mod on the Workshop is a separate decision each time.

## Why Windows shows fewer optimizations

The server page only lists what exists on that system.

| Line in the menu | Linux dedicated | Windows | Reason |
| --- | --- | --- | --- |
| Accelerated engine | yes | yes | |
| Skip repeated work, merge items | yes | yes | scripts only, the same everywhere |
| Save without freezing | yes | no | uses `fork`, which Windows does not have. Step 3 |
| Large memory pages | yes | no | on Windows it needs a special permission given by the PC's administrator, and a change in how the game asks for memory |
| Memory | yes | no | read by the Linux program |
| Updates per second | yes | no | only filled in by the author's server. Step 4 |

There is a second difference that the menu does not show. The engine has two halves: scripts (Lua) and the game's program (physics, searches, network). When it finds certain other DLLs in the game's `bin64` folder (`dinput8.dll`, `winmm.dll`, `version.dll` and a few more), it turns on only the first half, so that two programs do not change the same place. That is the case on the author's PC, and "Accelerated engine: On" does not tell the two apart. The server mod should say "scripts only" in that case (goes with step 4).

## The whole engine on Windows

Measured on the author's PC (Intel i3-4170, GTX 1060, 8 GB), with a separate copy of the game that has only the engine, against the usual one, which has another FPS mod's DLL and only half of the engine. Medians of 3 runs each, alternating.

A server with 300 creatures fighting, with no overlap between the three:

| | Per tick | Slowest 1% of ticks |
| --- | ---: | ---: |
| The game's original | 21.4 ms | 45 ms |
| Engine, scripts only | 13.2 ms | 24 ms |
| Whole engine | 11.4 ms | 17 ms |

The screen, limited to 120 FPS, with that PC also hosting the world:

| FPS (slowest 1% in parentheses) | Other DLL, scripts only | Whole engine |
| --- | ---: | ---: |
| Crowded, standing still | 92 (63) | 103 (75) |
| Crowded, turning the camera | 64 (40) | 70 (44) |
| Crowded, walking | 87 (53) | 97 (55) |
| Empty, standing still | 120 (100) | 120 (105) |
| Empty, turning the camera | 88 (55) | 95 (61) |
| Empty, walking | 119 (74) | 119 (82) |

On the screen the first of the three rounds was a tie, so "about the same, sometimes better" is as far as this goes. The separate copy also had three mods fewer: that DLL's own, and two that never show up in the per-mod time. The engine's animation mesh cache was not tried.

A trap for anyone repeating this: a game started by a low-priority program starts with low priority too, and stutters. The first screen measurements were thrown away because of it.

## What each system has today

"Scripts only" is Windows with one of those DLLs present.

| | Linux dedicated | Windows, whole engine | Windows, scripts only | Plan |
| --- | --- | --- | --- | --- |
| Lua compiled to machine code | engine | engine | engine | done |
| Lua machine replaced | engine | engine | engine | done |
| Garbage collection | engine | engine | engine | done |
| Memory management | engine, large pages | engine | Lua part | done |
| Lua and C++ calls | engine | engine | no | done, without the other DLL |
| Bullet physics | engine | engine | no | done, without the other DLL |
| Math and matrices | engine | engine | no | done, without the other DLL |
| Animation lookup cache | engine | engine | no | done, without the other DLL |
| Entity by GUID | engine | engine | no | done, without the other DLL |
| `FindEntities` | engine | engine | no | done, without the other DLL |
| Serialization and replication | engine | engine | no | done, without the other DLL |
| FPS limit, smooth animation | does not apply | engine | no | step 5 |
| Path finding (A*) | the game's | the game's | the game's | step 7 |
| Decompression (libdeflate) | the game's, called less | the game's, called less | the game's | step 7 |
| Locating files | engine, for the game's scripts | client mod | client mod | step 1, done |
| Save without freezing | our package | no | no | step 3 |
| Network updates per second | 60 on the author's server | 15 unless changed | 15 unless changed | step 4 |
| Priority of network messages | no | no | no | step 7 |
| Process priority | on the author's server | no | no | step 7 |
| Status over HTTP | the author's server panel | no | no | the menu in the game covers it |
| Freeze and crash record | our package | freeze warning | freeze warning | step 5, only on the player's PC |
| 60 Hz simulation | no | no | no | [not doing](#not-doing) |

## Where loading time goes

To use a file, the game asks every mod that is on whether it has one with that name, and then uses its own. On the author's PC that is 390,000 questions for files and 83,000 for scripts in each loading: 12 µs each for a Workshop mod, 42 for one in the `mods` folder. The game keeps the answers in a list, but only passes it along when going from one world to another. To or from the menu, it starts over.

| On the author's PC, with 35 client mods | Without | With |
| --- | ---: | ---: |
| Main menu to a world | 27 s | 17 s |
| Main menu to a world, with the character in the caves | 43 s | 25 s |
| World back to the main menu | 21 s | 11 s |

Counted from the loading screen on. The first and the last are medians of 5 trips each way, alternating, with no overlap between the two; the caves are one trip each.

What is left is the game restarting its scripts (3 s), running the prefabs (2 s), and textures and sounds (9 s when entering a world). The game already keeps the textures between surface and caves.

## Other ideas considered

| Topic | Where it stands |
| --- | --- |
| Native JSON and table writing | the engine already compiles the game's own scripts for this. Look again only if step 3 shows it is still slow |
| Cached light queries | step 7 |
| Missing-file cache, fixed CPU cores, finer timer | measured on the Linux server: no gain there. The loading on the player's PC is another case, in step 1 |
| Atomic saves | the game writes each save to a new file, and our Linux copy is checked before it counts |
| Preloading textures, second cache | now the largest part of entering a world (9 s), but keeping them takes memory, the limit on an 8 GB PC |
| The same memory of files in dedicated servers | a server also asks every mod when it starts. Worth measuring on servers with many mods |
| Network, more than 60 updates | no gain: the game computes 30 times per second |
| Network load | on the author's server: 2.4% used and no packet lost, so there is nothing to recover there |
| Bloom, shader values, bones off screen | already in the whole engine |
| Animation mesh cache | exists in the engine, experimental and off. Not tried yet |
| Camera turn, screen effects | already in the server mod. Step 5 takes them to any server |
| Input delay, cursor, text input | belongs to the FPS part of the engine. Not measured |
| Per-mod time | step 5 |
| Fewer creature decisions, spread tasks | measured: at most 0.09 ms of a 33 ms tick when calm. Dropped |

## Not doing

- **A second engine of our own.** It would have to be repaired at every game update. We follow the official StarveJIT and measure.
- **A mod that installs programs.** The game blocks it on purpose. A mod only shows what is missing and opens the instructions; the person runs the installer.
- **60 Hz simulation.** Tested: animations and some timers run about twice as fast. It changes the game.
- **Automatic crash reports to anyone.** Whatever is recorded stays on the PC.
- **Material from mods whose license does not allow it.** Everything here comes from the game's scripts, StarveJIT's code (MIT) and our own measurements.

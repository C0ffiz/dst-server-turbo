# Roadmap: server mod and client mod

One plan for two mods that work alone and better together:

- **DST Server Turbo**, this repository: only the server installs it.
- **DST Client Turbo**, [C0ffiz/dst-client-turbo](https://github.com/C0ffiz/dst-client-turbo): each player who wants it installs it, and it works on any server.

Written on 2026-12-31 for game version 770015 and [StarveJIT](https://github.com/f1sherb0y/StarveJIT) 1.3.0. "Engine" below means StarveJIT.

## To do

One step at a time. A step is done when its check passes, and nothing is published before that.

- [ ] **1. Client mod: faster loading.** The base of the mod, working from the main menu, plus a record of how long each part of a loading takes. Then keep the game's own list of files it has already located, which it throws away when going from the menu to a world ([why](#where-loading-time-goes)). The list is only reused with the same game version and the same mods, versions and order.
  *Check:* the reused list is identical to a fresh one; the same trip timed 5 times with and without it.
- [ ] **2. Windows with the whole engine.** On the author's PC the engine only runs its scripts half ([why](#why-windows-shows-fewer-optimizations)). Play the same world with the other DLL and without it, and compare time per tick, FPS and smoothness.
  *Decides:* whether the client mod's FPS page is built on the engine's FPS and smooth animation controls.
- [ ] **3. Server mod: save without freezing on Windows too.** Linux copies the process, which Windows cannot do. Measure the three parts of a save (collect, turn into text, write). If turning into text is the big one, spread it over several ticks using scripts only, so that it works on every server with nothing to install.
  *Check:* the file is identical to a normal save made at the same instant; players joining, leaving and the server closing in the middle of it.
- [ ] **4. Hosted worlds: 60 updates per second.** The game's setting is `tick_rate` in the world's `cluster.ini`, and without it the game uses 15. See whether the game keeps the line when the world is edited in the menu. If so, the installer offers it and the server page shows the number.
- [ ] **5. Client mod: the menu.** Opens from the main menu and during the game:
  - **Graphics**: the same World and Screen options and presets as the server mod, now on any server.
  - **Performance**: engine on or off, FPS limit and smooth animation, if step 2 approves them.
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

## What each system has today

"Scripts only" is Windows with one of those DLLs present.

| | Linux dedicated | Windows, whole engine | Windows, scripts only | Plan |
| --- | --- | --- | --- | --- |
| Lua compiled to machine code | engine | engine | engine | done |
| Lua machine replaced | engine | engine | engine | done |
| Garbage collection | engine | engine | engine | done |
| Memory management | engine, large pages | engine | Lua part | done |
| Lua and C++ calls | engine | engine | no | step 2 |
| Bullet physics | engine | engine | no | step 2 |
| Math and matrices | engine | engine | no | step 2 |
| Animation lookup cache | engine | engine | no | step 2 |
| Entity by GUID | engine | engine | no | step 2 |
| `FindEntities` | engine | engine | no | step 2 |
| Serialization and replication | engine | engine | no | step 2 |
| FPS limit, smooth animation | does not apply | engine | no | steps 2 and 5 |
| Path finding (A*) | the game's | the game's | the game's | step 7 |
| Decompression (libdeflate) | the game's, called less | the game's, called less | the game's | step 7 |
| Locating files | engine, for the game's scripts | engine, for the game's scripts | no | step 1 |
| Save without freezing | our package | no | no | step 3 |
| Network updates per second | 60 on the author's server | 15 unless changed | 15 unless changed | step 4 |
| Priority of network messages | no | no | no | step 7 |
| Process priority | on the author's server | no | no | step 7 |
| Status over HTTP | the author's server panel | no | no | the menu in the game covers it |
| Freeze and crash record | our package | freeze warning | freeze warning | step 5, only on the player's PC |
| 60 Hz simulation | no | no | no | [not doing](#not-doing) |

## Where loading time goes

From the log of one play session on the author's PC (33 client mods, SSD, 8 GB of memory), with 13 script loads after the game was open. The log counts whole seconds.

| Trip | Total | Probably spent locating files again |
| --- | ---: | ---: |
| Main menu to the dedicated server | 46 s | 17 s |
| Main menu to a world hosted on the PC | 40 s | 15 s |
| World back to the main menu | 16 to 23 s | 8 to 12 s |
| Surface to caves | 15 s | none |

To use a file, the game looks for it in the folder of every mod that is on, and then in its own. It keeps the answers in a list, but only passes the list along when going from one world to another. To or from the menu, it starts over.

| Part of the loading | Without the list | With the list |
| --- | ---: | ---: |
| `prefabs/global`, in every script load | 5 to 8 s (9 loads) | 0 to 1 s (4 loads) |
| Registering the prefabs | 5 to 8 s (7 times) | 2 to 3 s (2 times) |

The rest is the game's scripts (2 to 3 s each time), the mods (about 1 s), and textures and sounds (8 to 10 s when leaving the menu). The game already keeps the textures between surface and caves.

The list is the difference that the game's code shows between the two cases, but the lookups themselves have not been timed yet, and this is one PC. That is how step 1 starts.

## Other ideas considered

| Topic | Where it stands |
| --- | --- |
| Native JSON and table writing | the engine already compiles the game's own scripts for this. Look again only if step 3 shows it is still slow |
| Cached light queries | step 7 |
| Missing-file cache, fixed CPU cores, finer timer | measured on the Linux server: no gain there. The loading on the player's PC is another case, in step 1 |
| Atomic saves | the game writes each save to a new file, and our Linux copy is checked before it counts |
| Preloading textures, second cache | memory is the limit on an 8 GB PC. Look again after step 1 |
| Network, more than 60 updates | no gain: the game computes 30 times per second |
| Network load | on the author's server: 2.4% used and no packet lost, so there is nothing to recover there |
| Bloom, shader values, bones off screen | already in the whole engine |
| Animation mesh cache | exists in the engine, experimental and off. Try it in step 2 |
| Camera turn, screen effects | already in the server mod. Step 5 takes them to any server |
| Input delay, cursor, text input | belongs to the FPS part of the engine. See step 2 first |
| Per-mod time | step 5 |
| Fewer creature decisions, spread tasks | measured: at most 0.09 ms of a 33 ms tick when calm. Dropped |

## Not doing

- **A second engine of our own.** It would have to be repaired at every game update. We follow the official StarveJIT and measure.
- **A mod that installs programs.** The game blocks it on purpose. A mod only shows what is missing and opens the instructions; the person runs the installer.
- **60 Hz simulation.** Tested: animations and some timers run about twice as fast. It changes the game.
- **Automatic crash reports to anyone.** Whatever is recorded stays on the PC.
- **Material from mods whose license does not allow it.** Everything here comes from the game's scripts, StarveJIT's code (MIT) and our own measurements.

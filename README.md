# DST Server Turbo

A server mod for *Don't Starve Together*: it makes the server lighter and gives every player an on-screen gauge and their own menu. **Only the server installs it.** Players get everything automatically when they join. In all 11 languages of the game, on Windows and Linux.

[Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545) · [Roadmap](ROADMAP.md)

## Install the extras

The mod works by itself. This adds what a mod cannot do: the accelerated engine, and on Linux also saving without freezing and large memory pages. Only whoever hosts the server or the world installs it.

**Windows**, with the game closed: open `install_windows.bat` from [dst-server-turbo-windows-x64.zip](https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-windows-x64.zip), or run this in PowerShell:

```powershell
iwr -useb https://raw.githubusercontent.com/C0ffiz/dst-server-turbo/main/install.ps1 | iex
```

**Linux dedicated server**:

```sh
curl -fsSL https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-linux-x64.tar.gz | tar -xz && sh dst-server-turbo-linux/install.sh
```

After a game update, do the same again. To uninstall, do it too, and choose Uninstall. Free and open source, not affiliated with Klei Entertainment, with no warranty: back up your worlds first.

## What the mod does

- **Optimizations**: skip repeated work, merge dropped items, save without freezing.
- **Updates per second**: 30 or 60 instead of the game's 15, in worlds opened from the game's menu. It is an option of the mod, and by default it changes nothing. The more updates, the more each player costs the server: see [the measurements](ROADMAP.md#what-each-real-player-costs).
- **For me**: on-screen meter, a warning when the server struggles, whether what you drop merges into piles, lag compensation and icon size. Saved on each player's PC and sent to the server whenever they join.
- **World** and **Screen**: 29 things each player can turn off or change, only on their own screen: snow, rain, swaying trees, sanity colors, screen frames, how bright the night looks, how fast the camera turns, and whether it stays right on the character instead of catching up. One by one or with four presets.
- **Mods**: the player's own client mods, to turn on and off during the game. "Reconnect and apply" leaves and comes back to the same place with the change done, without the menu, from the caves and in worlds you host too. If the server has a password, the game's own window asks for it; it is never saved.
- **Server**: load, time per tick, game speed, updates per second, ping, FPS and what is turned on. It also tells whether the player has the optional [client mod](https://github.com/C0ffiz/dst-client-turbo), and how to get it; an option hides that.
- **For everyone**: admin only. Turns the optimizations on and off live, on the surface and in the caves, until the server restarts.

It does not change anyone's FPS limit: that belongs to each player's PC and is out of a server mod's reach. Turning the view is what lowers FPS the most, and the "Camera turn" option helps there.

## What works where

| | The mod alone, any server | Windows, with [our package](https://github.com/C0ffiz/dst-server-turbo/releases/latest) | Linux dedicated server, with [our package](https://github.com/C0ffiz/dst-server-turbo/releases/latest) |
| --- | --- | --- | --- |
| Skip repeated work, merge items, icon, menu and load meter | yes | yes | yes |
| Accelerated engine | no | yes, if it knows the game's version | yes, if it knows the game's version |
| Save without freezing | little by little | little by little | in a copy of the process |
| Large memory pages, memory in the meter | no | no | yes |

A Workshop mod cannot install the extras: the game does not let mods run or install programs, and that is what keeps a mod from putting malware on someone's PC. So the menu only tells the admin what is inactive, warns about what it is, and opens the guide in the browser. Ordinary players do not see any of it.

On any server, "Skip repeated work" starts on and "Merge dropped items" starts off. Both can be changed in the mod's options, and live by the admin.

How much "Skip repeated work" helps depends on what is around. On a world hosted on the author's Windows PC, alternating on and off in the same place: 2.05 against 4.44 ms per tick in the caves, and 1.57 against 1.64 on the surface.

"Save without freezing" has two ways. With our Linux package, the process is copied with `fork`, and the copy saves while the game goes on: 5 to 10 ms of pause. Anywhere else, the game's own save function runs in small pieces over a couple of seconds: resting plants and rocks first, then everything else in a single tick, and then the text and the file. Longest pause on the author's PC, on day 48 of a world with 15,800 things:

| | All at once | Little by little |
| --- | ---: | ---: |
| The game's original | 560 ms | 141 ms |
| Accelerated engine | 230 ms | 64 ms |

If anything goes wrong before the file is written, the game saves the usual way. The accelerated engine is [StarveJIT](https://github.com/f1sherb0y/StarveJIT), by f1sherb0y: a native library loaded together with the game. Our installers download the official one from its author's page, check it, and leave out the separate program that sends crash reports to the author. After a game update, running the installer again gets the new engine. With certain DLLs of other mods in the game's `bin64` folder, the engine turns on only its scripts half, and the menu says so.

Not affiliated with Klei Entertainment. MIT license, with no warranty of any kind.

## Where it runs from

| Place | What works |
| --- | --- |
| Steam Workshop, item 3866275545 | everything. Players get the screen by themselves, as with other server mods |
| `mods/otimizador-servidor` | everything on the server's side, without the icon: the game only delivers screens from Workshop mods |

The files are the same: `modinfo.lua` decides by the folder's name.

## Where to make changes

| File | What it has |
| --- | --- |
| `modservercreationmain.lua` | updates per second, when a world is opened from the game's menu |
| `modmain.lua` | connects the parts to the game; the `OTIMIZADOR` table (`estado`, `ligar`, `medida`, `info`) |
| `partes/` | `turbo.lua`, `itens.lua` and `salvar.lua`, the optimizations; `medidor.lua`, the load measured with the game's scripts only. In a world hosted without caves it leaves out the frames in which the world did not move, or the load would go up with the FPS |
| `scripts/painel_servidor/servidor.lua` | each player's choices, measurements, the admin's requests |
| `scripts/painel_servidor/cliente.lua` | the player's options, the conversation with the server, notices |
| `scripts/painel_servidor/graficos.lua` | each player's graphics: what each option changes in the game, and the presets |
| `scripts/painel_servidor/mods.lua`, `reconectar.lua` | the list of client mods, and leaving and coming back to the server without the menu |
| `scripts/painel_servidor/icone.lua`, `tela.lua` | the icon with the meter, and the menu. The client mod uses a copy of these, of `graficos.lua`, `mods.lua`, `reconectar.lua`, `proteger.lua` and of the texts: after changing one, run its `ferramentas/copiar.py` |
| `scripts/painel_servidor/textos/` | one file per language, the game's 11. Whatever is missing shows up in English |
| `scripts/painel_servidor/soltar.lua` | lets the character go when what they went to pick up is gone. The game would hold the pose for 2 seconds |
| `scripts/painel_servidor/proteger.lua` | an error of ours becomes a line in the log instead of closing the game |
| `servidor/` | `nativo.c` measures the game and copies the process to save; `otimizador.py` starts the author's server, with its control panel; `testes/` |
| `pacote/` | the packages people download: `linux/` (installer and launcher), `windows/` (installer) and `montar.sh`, which puts them together. They have their own number, in `CHANGES.md`, apart from the mod's version |
| `install.ps1` | the Windows installer, for the terminal and for the `.zip` |
| `docs/install/` | how to install, in a few lines. The mod's button opens the file of the player's language, so all of them are copies of `en.md` |
| `.github/` | every `installer-N` tag becomes a GitHub release, with the packages built there |
| `arte/` | `desenhar.py` makes the PNGs; `converter.mjs` makes the `.tex` files |
| `oficina/` | the Workshop page, its images and the publisher |
| `tests/` | the screens, run against the game's real scripts |

The code, its comments and its logs are in Portuguese; the documentation is in English. To fix or add a translation, copy `scripts/painel_servidor/textos/en.lua`.

Rules of the game, measured here:

- `Widget:GetWorldScale` is in the game's code, but the program does not have it: calling it crashes the match. Workshop Weaver's bench makes it up. A new game function? Look for its name inside `dontstarve_steam_x64.exe` before using it.
- The value `false` is lost in messages between server and players (it arrives as `nil`): yes and no travel as 1 and 0.
- The game keeps its main functions (`Update`) when it starts: replacing them later has no effect. The ones they call by name can be replaced.
- An open game does not see a new file in a Workshop mod's folder until Steam delivers the mod again. In a normal update that happens by itself; when files are swapped by hand, it does not.
- Steam only updates a mod the player is subscribed to after the game is closed.
- The caves have an internal password: you can only get into them through the surface.
- The game rewrites `cluster.ini` every time it opens a world from the menu, so editing it by hand does not last. It copies `tick_rate` there from its own settings: `TheSim:SetSetting("network", "tick_rate", "60")`.
- `modservercreationmain.lua` runs in the screen where worlds are created and opened, for the server mods that are on in that world.
- A mod only reads files from mods that are on. That is why the list of what stays on is in `data/otimizador/ligadas.lua`.
- The graphics options do not write anything to the game's options: what the game asks for goes through a filter, and leaving the server puts everything back. Only small textures are the game's own option, and that is why they are not in the presets.
- The game's program offers scripts no control over the FPS limit.
- Players made with `SpawnPrefab` cost the server nothing in network. The game sends the news after the scripts are done, so the load meter made with scripts only does not see it either: with one real player in a big fight, it said 22.6 ms and the tick took 31.8.
- Measured in the owner's game, with 460 things on screen, turning nonstop: 61 FPS with the normal turn, 93 with it about three times shorter and 105 with the instant one. Hiding all creatures and trees, the interface, the snow or the effects hardly changes that number; everything else in Minimum together gives 4 FPS.
- `HandleAllSnowSymbols` and `HideAnimOnEntitiesWithTag` have no effect in the player's program: the snow comes off each thing, one by one.
- The game's camera covers about 4 times per second what is left to the character, so it trails by 1.5 units while running.
- A paused animation stays paused when the server sends another one: it has to be released, or the tree is chopped without moving.

- Measured with ActionQueue Neo, cutting 8 trees and collecting, with no ping and with 177 ms: it picks up 0.3 s after the drop, items land after 0.40 to 0.47 s, and it waits up to 0.75 s once it notices that the server merges. Merging 1 s after the drop, as until 1.5.2, made items vanish in its hands: `SGwilson_client` then waits 2 seconds for an answer. Now what drops together is merged in the next tick, and all 16 pick-ups took a full pile.

## Testing

The screens, against the game's scripts: in Workshop Weaver's folder, `python tests/game/run.py --mod <copy> --render <folder>` (without `--render` it does not load the game's fonts, and the text-size checks fail for no reason); `idioma --lang ru` checks that everything fits in one language. The bench opens only the main menu, which does not load server mods: in the copy, change `client_only_mod` to `true`.

The Linux package, as someone else would use it (new user, clean server, no network): `servidor/testes/pacote.sh`.

Saving little by little: `servidor/testes/prova_aos_poucos.lua`, as the `modmain.lua` of a test mod with a higher priority, on a local server. It compares every value with a save made in one go at the same instant, and tries failures, interruptions and saves in a row.

The real server, isolated: `servidor/testes/painel.sh`, with `painel_prova.lua`, `painel_largar.lua` (49 s), `painel_pausa.lua`, `painel_medidor.lua` (the two meters side by side) and `painel_graficos.lua`, which checks that the program functions used by the graphics really exist. With `OFICINA=999999999`, it tests the mod in the place where Steam would put it.

## Publishing

With Steam open on the author's account: `python oficina/publicar.py` shows what will go; with `--enviar`, it publishes. It also sends the version's tag. Then, `sudo dstctl atualizar` on the author's server, which restarts the game with the new version.

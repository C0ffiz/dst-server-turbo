# DST Server Turbo

[Português](README.pt-BR.md)

A server mod for *Don't Starve Together*: it makes the server lighter and gives every player an on-screen gauge and their own menu.
**Only the server installs it.** Players get everything automatically when they join. In all 11 languages of the game.

- **Optimizations**: skip repeated work, merge dropped items, save without freezing.
- **For me**: on-screen meter, a warning when the server struggles, whether what you drop merges into piles, lag compensation and icon
  size. Saved on each player's PC.
- **Graphics**: each player's own, only on their screen and only on this server. Four presets, or thirteen options one by one: shadows,
  leaves, dark edges, bloom, distortion, rain, snow, pollen, fire and smoke, sea waves and small textures.
- **Server**: load, time per tick, game speed, memory, ping, FPS and what is turned on.
- **For everyone**: admin only. Turns the optimizations on and off live, on the surface and in the caves.

It does not change anyone's FPS limit: that belongs to each player's PC and is out of a server mod's reach. The Graphics page can help
whoever plays below that limit.

## What works where

| | Any server | With the program in `servidor/` |
| --- | --- | --- |
| Skip repeated work, merge items, icon and menu | yes | yes |
| Server load meter, save without freezing | no | yes, on 64-bit Linux dedicated servers |

On any server, "Skip repeated work" starts on and "Merge dropped items" starts off. Both can be changed in the mod's options.

## Layout

| Path | What it is |
| --- | --- |
| `modinfo.lua`, `modmain.lua` | the mod |
| `partes/` | the optimizations: `turbo.lua`, `itens.lua`, `salvar.lua` |
| `scripts/painel_servidor/` | server side, client side, icon, menu and `textos/`, one file per language |
| `servidor/` | `otimizador.py` starts the game with the optimizations; `nativo.c` measures it and forks it to save; `testes/` |
| `arte/`, `oficina/` | artwork, and the Workshop page and publisher |
| `tests/` | the screens, run against the real game scripts |

The code and its comments are in Portuguese. To fix or add a translation, copy `scripts/painel_servidor/textos/en.lua`.

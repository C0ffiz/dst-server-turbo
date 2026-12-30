# The accelerated engine, adapted to game version 770015

[StarveJIT](https://github.com/f1sherb0y/StarveJIT) (by f1sherb0y, MIT license) 1.2.13 knows the game up to version 768999. `1.2.13.770015/` has the same version, built from its published source, plus the profile of 770015. It still knows the four versions the official one supports.

| File | For |
| --- | --- |
| `libstarvejit_dst.so`, `libstarvejit.so` | Linux dedicated server |
| `dbghelp.dll` | Windows: dedicated server, worlds hosted from the game and the game itself |

## How it was done

It takes the three executables of both versions. The old ones come from Steam's console, with an account that owns the game: `download_depot 322330 322331 2140553840144858131` (768999, Windows) and `download_depot 343050 343052 4713374472019444248` (768999, Linux).

1. The project's own tool: `python3 tools/dst_build/cli.py port --from 768999 --to 770015 --dst-dir … --from-dst-dir … --out-dir draft --json report.json`. It paired 12,235 functions on Linux and 12,873 on the Windows server, and found no change in structures, contracts, tables or game scripts. It left a few points for review.
2. `ajuste770015.py` fixes four call instructions on Linux: same function, another distance.
3. `ativar.py` accepts the draft only if the points left for review are exactly the ones reviewed by hand, which it explains, and turns the profile on.
4. `sem_relatorios.py` turns crash reports off by default in the Windows library; on Linux, the launcher does it. A build changed by us should not report to the original author, and reports carry the match's log and chat.
5. `make dst` and `make dst-win64` (mingw-w64).

`portar.py` and `so_linux.py` are from the first port, for Linux only, which is where the Linux libraries come from.

## What was checked

- The project's static verification: 100% approved for the three executables of 770015. On Windows, 834 addresses with no error.
- **Linux server**, on 2026-12-29: the project's own suite (`tests/dst_gameplay/parity`) identical to the original game in 3,179 observations, on the surface and in the caves.
- **Windows dedicated server**, on 2026-12-30, under Wine: every part of the engine turned on (33 of 33 classes, 252 functions, nothing skipped). The shard suite passed, and the original game reloaded the worlds with the same inventories and positions. Of 3,179 observations, 3,177 were identical. The other two are number conversions where the engine gives what the real Windows library (MSVCR90) gives, and Wine's imitation of it does not.
- **The game itself on Windows** (the client, and worlds hosted without caves): only the static verification so far.

When an official version supports 770015, prefer it.

# The accelerated engine, adapted to game version 770015

[StarveJIT](https://github.com/f1sherb0y/StarveJIT) (by f1sherb0y, MIT license) 1.2.13 knows the game up to version 768999. `1.2.13.770015/` has the same version, built from its published source, plus the profile of 770015 for the **Linux dedicated server**. It still knows the four versions the official one supports.

What was done, on top of the source of tag v1.2.13:

1. `portar.py` runs the project's own tool (`tools/dst_build/cli.py port`) from 768999 to 770015, for Linux only.
2. `ajuste770015.py` fixes four call instructions in `dst/opt/linux/17a_wake_pacing.inc`. The target is the same function (`BitStream::Write`), only the distance changed. The script checks that in the executable before writing.
3. `so_linux.py` demands a 100% approved report and turns the profile on.
4. `make dst`.

Checked on 2026-12-29: 12,235 functions paired, no structure or game script changed, 1,896 checks approved, and the project's own suite (`tests/dst_gameplay/parity`) identical to the original game in 3,179 observations, on the surface and in the caves.

When an official version supports 770015, prefer it. The program that sends crash reports is not included.

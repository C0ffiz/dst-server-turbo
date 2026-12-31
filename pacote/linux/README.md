# DST Server Turbo for Linux

Extra optimizations for 64-bit *Don't Starve Together* dedicated servers. It goes along with the Workshop mod [Server Optimizer](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545), whose panel shows what is on.

```sh
sh install.sh        # finds the server and installs; no root, and the game's folder is not touched
```

Step by step, in 11 languages: <https://github.com/C0ffiz/dst-server-turbo/tree/main/docs/install>

| File | What it is |
| --- | --- |
| `turbo` | goes in front of the server's command |
| `start.sh` | starts a whole world, surface and caves |
| `turbo.conf` | what to turn on and off |
| `lib/nativo.so` | saving without freezing, large pages and the meter. Source: `servidor/nativo.c` |

The accelerated engine is the official [StarveJIT](https://github.com/f1sherb0y/StarveJIT), by f1sherb0y, MIT license. `install.sh` downloads the latest one from its author's page, checks it, and leaves out the program that sends crash reports: nothing is sent. After a game update, run `install.sh` again.

Not affiliated with Klei Entertainment. Free, open source, with no warranty of any kind: see `LICENSE`. Back up your worlds first.

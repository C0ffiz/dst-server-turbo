# How to activate the extra optimizations

**English** · [Português](pt.md) · [Español](es.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Polski](pl.md) · [Русский](ru.md) · [한국어](ko.md) · [简体中文](zh.md) · [繁體中文](zht.md)

The [Server Optimizer](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545) mod already makes the server lighter by itself. The optimizations on this page come in a separate program, which a mod cannot install.

**Only whoever hosts the server or the world installs it.** Players who just join do not need to do anything.

| What it activates | What changes | Windows | Linux |
| --- | --- | --- | --- |
| **Accelerated engine** | The game does its math faster: lots of creatures, mods and big fights weigh less. | yes | yes |
| **Save without freezing** | The world is saved without stopping the match. | no | yes |
| **Large pages** | The processor wastes less time on memory. | no | yes |

The engine is the official [StarveJIT](https://github.com/f1sherb0y/StarveJIT), by f1sherb0y, under the MIT license. The installer downloads it from the author's page and leaves out the program that sends crash reports to the author: nothing is sent.

> Free and open source program, not affiliated with Klei Entertainment and **with no warranty**: you use it at your own risk. Before you start, make a copy of the folder with your worlds.

<a name="windows"></a>
## Windows

1. Close the game and any server running on this PC.
2. Download [dst-server-turbo-windows-x64.zip](https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-windows-x64.zip) and extract it to any folder.
3. Double-click `install_windows.bat`. It finds the game's folder by itself. For a dedicated server, drag the server's folder onto that file.
4. Open the game and enter your world. In the panel, the **Server** page should show **Accelerated engine: On**.

To remove it, close everything and double-click `uninstall_windows.bat`.

- Windows or your antivirus may complain about the `dbghelp.dll` file, because it has no digital signature. Download it only from the link on this page.
- If you use another program that puts `.dll` files in the game's `bin64` folder, such as an FPS unlocker, the engine turns on only the part for the scripts, so that the two do not clash. It still helps, but less.

<a name="linux"></a>
## Linux

For 64-bit dedicated servers on Ubuntu 20.04, Debian 11 or newer systems (glibc 2.29 or newer). It does not need root and does not touch the game's folder.

1. In the server's terminal, with the same user that runs the game:

   ```sh
   curl -LO https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-linux-x64.tar.gz
   tar -xzf dst-server-turbo-linux-x64.tar.gz
   sh dst-server-turbo-linux/install.sh
   ```

2. Start the world with the command the installer shows at the end. Ctrl+C saves and closes everything.

   ```sh
   ~/.local/share/dst-server-turbo/start.sh Cluster_1
   ```

3. If you already have a script that starts the server, put `turbo` in front of the command in it:

   ```sh
   ~/.local/share/dst-server-turbo/turbo ./dontstarve_dedicated_server_nullrenderer_x64 -cluster Cluster_1 -shard Master
   ```

4. Join the game. In the panel, the **Server** page should show the three optimizations as **On**.

- To turn off just one part, change 1 to 0 in `~/.local/share/dst-server-turbo/turbo.conf` and restart the server.
- To remove it: `sh dst-server-turbo-linux/install.sh --uninstall`. Then go back to your old command.
- Rented server: it only works if the company lets you change the command that starts the server. Show this page to their support.

## When the game updates

The engine only turns on in game versions it knows. After an update it stays off by itself and the game runs as usual, until the author releases a new version, which may take a few days. Then just run the installer again: it always downloads the latest one. The versions it knows are on the [author's page](https://github.com/f1sherb0y/StarveJIT/releases).

## If something goes wrong

- **Still "Inactive":** the game may have been updated recently. Run the installer again and, if nothing changes, try once more in a few days. The rest keeps working.
- **The server does not start, or crashes:** remove it and see if that solves it. Then [tell us what happened](https://github.com/C0ffiz/dst-server-turbo/issues), with the game's version and what showed on the screen.

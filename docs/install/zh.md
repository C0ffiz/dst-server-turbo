# 如何启用额外的优化

[English](en.md) · [Português](pt.md) · [Español](es.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Polski](pl.md) · [Русский](ru.md) · [한국어](ko.md) · **简体中文** · [繁體中文](zht.md)

[服务器优化](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545)模组本身已经能让服务器更轻快。本页的优化来自一个独立程序，模组无法安装它。

**只有开服或主持世界的人需要安装。** 只是加入游戏的玩家什么都不用做。

| 启用的功能 | 有什么变化 | Windows | Linux |
| --- | --- | --- | --- |
| **加速引擎** | 游戏计算得更快：生物多、模组多和大型战斗时负担更小。 | 有 | 有 |
| **保存不卡顿** | 保存世界时不会让游戏停顿。 | 无 | 有 |
| **大内存页** | 处理器花在内存上的时间更少。 | 无 | 有 |

引擎是 f1sherb0y 开发的官方 [StarveJIT](https://github.com/f1sherb0y/StarveJIT)，采用 MIT 许可证。安装程序从作者的页面下载引擎，不安装向作者发送崩溃报告的程序：不会发送任何内容。

> 免费的开源程序，与 Klei Entertainment 无关，**不提供任何担保**，使用风险自负。开始之前，请先备份你的世界文件夹。

<a name="windows"></a>
## Windows

1. 关闭游戏以及这台电脑上正在运行的服务器。
2. 下载 [dst-server-turbo-windows-x64.zip](https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-windows-x64.zip)，解压到任意文件夹。
3. 双击 `install_windows.bat`。它会自动找到游戏文件夹。如果是专用服务器，请把服务器文件夹拖到这个文件上。
4. 打开游戏并进入你的世界。面板的“服务器”页面应显示 **加速引擎：开启**。

要卸载，请关闭所有程序，然后双击 `uninstall_windows.bat`。

- `dbghelp.dll` 没有数字签名，Windows 或杀毒软件可能会报警。请只从本页的链接下载。
- 如果你使用其他会在游戏 `bin64` 文件夹中放置 `.dll` 文件的程序（例如解锁帧率的工具），引擎只会启用脚本部分，以免两者冲突。仍有帮助，但效果会小一些。

<a name="linux"></a>
## Linux

适用于 64 位专用服务器，系统为 Ubuntu 20.04、Debian 11 或更新版本（glibc 2.29 或更高）。不需要 root 权限，也不会改动游戏文件夹。

1. 在服务器终端中，使用运行游戏的同一个用户执行：

   ```sh
   curl -LO https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-linux-x64.tar.gz
   tar -xzf dst-server-turbo-linux-x64.tar.gz
   sh dst-server-turbo-linux/install.sh
   ```

2. 用安装程序最后显示的命令启动世界。按 Ctrl+C 会保存并关闭全部。

   ```sh
   ~/.local/share/dst-server-turbo/start.sh Cluster_1
   ```

3. 如果你已经有启动服务器的脚本，请把 `turbo` 放在其中命令的前面：

   ```sh
   ~/.local/share/dst-server-turbo/turbo ./dontstarve_dedicated_server_nullrenderer_x64 -cluster Cluster_1 -shard Master
   ```

4. 进入游戏。面板的“服务器”页面应把这三项优化都显示为“开启”。

- 如果只想关闭其中一项，请在 `~/.local/share/dst-server-turbo/turbo.conf` 中把 1 改为 0，然后重启服务器。
- 卸载：`sh dst-server-turbo-linux/install.sh --uninstall`。之后改回原来的命令即可。
- 租用的服务器：只有服务商允许修改启动命令时才能使用。可以把本页给他们的客服看。

## 游戏更新之后

引擎只在它支持的游戏版本中启用。游戏更新后，引擎会自动保持关闭，游戏照常运行，直到作者发布新版本，这可能需要几天。届时只需重新运行安装程序：它总是下载最新版本。支持的版本见[作者的页面](https://github.com/f1sherb0y/StarveJIT/releases)。

## 如果遇到问题

- **仍然显示“未启用”：** 游戏可能刚刚更新过。请重新运行安装程序；如果没有变化，过几天再试一次。其余部分照常工作。
- **服务器无法启动或崩溃：** 请先卸载，看看是否恢复正常。然后[告诉我们发生了什么](https://github.com/C0ffiz/dst-server-turbo/issues)，并附上游戏版本和屏幕上显示的内容。

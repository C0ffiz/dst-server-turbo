# 如何啟用額外的最佳化

[English](en.md) · [Português](pt.md) · [Español](es.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Polski](pl.md) · [Русский](ru.md) · [한국어](ko.md) · [简体中文](zh.md) · **繁體中文**

[伺服器最佳化](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545)模組本身已經能讓伺服器更輕快。本頁的最佳化來自一個獨立程式，模組無法安裝它。

**只有架設伺服器或主持世界的人需要安裝。** 只是加入遊戲的玩家什麼都不用做。

| 啟用的功能 | 有什麼變化 | Windows | Linux |
| --- | --- | --- | --- |
| **加速引擎** | 遊戲計算得更快：生物多、模組多和大型戰鬥時負擔更小。 | 有 | 有 |
| **儲存不卡頓** | 儲存世界時不會讓遊戲停頓。 | 無 | 有 |
| **大記憶體頁** | 處理器花在記憶體上的時間更少。 | 無 | 有 |

引擎是 f1sherb0y 開發的官方 [StarveJIT](https://github.com/f1sherb0y/StarveJIT)，採用 MIT 授權。安裝程式從作者的頁面下載引擎，不安裝向作者傳送當機報告的程式：不會傳送任何內容。

> 免費的開源程式，與 Klei Entertainment 無關，**不提供任何擔保**，使用風險自負。開始之前，請先備份你的世界資料夾。

<a name="windows"></a>
## Windows

1. 關閉遊戲以及這台電腦上正在執行的伺服器。
2. 下載 [dst-server-turbo-windows-x64.zip](https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-windows-x64.zip)，解壓縮到任意資料夾。
3. 按兩下 `install_windows.bat`。它會自動找到遊戲資料夾。如果是專用伺服器，請把伺服器資料夾拖到這個檔案上。
4. 開啟遊戲並進入你的世界。面板的「伺服器」頁面應顯示 **加速引擎：開啟**。

要移除，請關閉所有程式，然後按兩下 `uninstall_windows.bat`。

- `dbghelp.dll` 沒有數位簽章，Windows 或防毒軟體可能會發出警告。請只從本頁的連結下載。
- 如果你使用其他會在遊戲 `bin64` 資料夾中放置 `.dll` 檔案的程式（例如解鎖幀率的工具），引擎只會啟用腳本部分，以免兩者衝突。仍有幫助，但效果會小一些。

<a name="linux"></a>
## Linux

適用於 64 位元專用伺服器，系統為 Ubuntu 20.04、Debian 11 或更新版本（glibc 2.29 或更高）。不需要 root 權限，也不會更動遊戲資料夾。

1. 在伺服器終端機中，使用執行遊戲的同一個使用者執行：

   ```sh
   curl -LO https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-linux-x64.tar.gz
   tar -xzf dst-server-turbo-linux-x64.tar.gz
   sh dst-server-turbo-linux/install.sh
   ```

2. 用安裝程式最後顯示的指令啟動世界。按 Ctrl+C 會儲存並關閉全部。

   ```sh
   ~/.local/share/dst-server-turbo/start.sh Cluster_1
   ```

3. 如果你已經有啟動伺服器的指令稿，請把 `turbo` 放在其中指令的前面：

   ```sh
   ~/.local/share/dst-server-turbo/turbo ./dontstarve_dedicated_server_nullrenderer_x64 -cluster Cluster_1 -shard Master
   ```

4. 進入遊戲。面板的「伺服器」頁面應把這三項最佳化都顯示為「開啟」。

- 如果只想關閉其中一項，請在 `~/.local/share/dst-server-turbo/turbo.conf` 中把 1 改為 0，然後重新啟動伺服器。
- 移除：`sh dst-server-turbo-linux/install.sh --uninstall`。之後改回原來的指令即可。
- 租用的伺服器：只有服務商允許修改啟動指令時才能使用。可以把本頁給他們的客服看。

## 遊戲更新之後

引擎只在它支援的遊戲版本中啟用。遊戲更新後，引擎會自動保持關閉，遊戲照常執行，直到作者發布新版本，這可能需要幾天。屆時只要重新執行安裝程式：它總是下載最新版本。支援的版本請見[作者的頁面](https://github.com/f1sherb0y/StarveJIT/releases)。

## 如果遇到問題

- **仍然顯示「未啟用」：** 遊戲可能剛更新過。請重新執行安裝程式；如果沒有變化，過幾天再試一次。其餘部分照常運作。
- **伺服器無法啟動或當機：** 請先移除，看看是否恢復正常。然後[告訴我們發生了什麼](https://github.com/C0ffiz/dst-server-turbo/issues)，並附上遊戲版本和畫面上顯示的內容。

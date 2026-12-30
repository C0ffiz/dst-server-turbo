# So aktivierst du die zusätzlichen Optimierungen

[English](en.md) · [Português](pt.md) · [Español](es.md) · [Français](fr.md) · **Deutsch** · [Italiano](it.md) · [Polski](pl.md) · [Русский](ru.md) · [한국어](ko.md) · [简体中文](zh.md) · [繁體中文](zht.md)

Die Mod [Server-Optimierer](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545) macht den Server schon allein leichter. Die Optimierungen auf dieser Seite stecken in einem eigenen Programm, das eine Mod nicht installieren kann.

**Nur wer den Server oder die Welt hostet, installiert es.** Wer nur mitspielt, muss nichts tun.

| Was es aktiviert | Was sich ändert | Windows | Linux |
| --- | --- | --- | --- |
| **Schnellere Engine** | Das Spiel rechnet schneller: viele Kreaturen, Mods und große Kämpfe fallen weniger ins Gewicht. | ja | ja |
| **Ruckelfrei speichern** | Die Welt wird gespeichert, ohne das Spiel anzuhalten. | nein | ja |
| **Große Speicherseiten** | Der Prozessor verliert weniger Zeit mit dem Speicher. | nein | ja |

> Kostenloses Open-Source-Programm, ohne Verbindung zu Klei Entertainment und **ohne Garantie**: Nutzung auf eigene Gefahr. Mach vorher eine Kopie des Ordners mit deinen Welten.

## Zuerst: Sieh nach, welche Spielversion du hast

Die Nummer steht in der unteren Ecke des Startbildschirms (zum Beispiel 770015). Die [Versionstabelle](VERSIONS.md) sagt, welche Datei dazu passt. Steht deine Nummer nicht dort, schaltet sich die beschleunigte Engine nicht ein und das Spiel läuft wie immer: Warte auf eine neue Version.

<a name="windows"></a>
## Windows

1. Schließe das Spiel und alle Server auf diesem PC.
2. Lade in der [Versionstabelle](VERSIONS.md) die Datei aus der Spalte Windows herunter und entpacke sie in einen beliebigen Ordner.
3. Doppelklicke auf `install_windows.bat`. Es findet den Spielordner von selbst. Für einen dedizierten Server ziehst du den Serverordner auf diese Datei.
4. Öffne das Spiel und betritt deine Welt. Im Panel sollte die Seite **Server** jetzt **Schnellere Engine: An** zeigen.

Zum Entfernen alles schließen und auf `uninstall_windows.bat` doppelklicken.

- Windows oder dein Virenschutz kann die Datei `dbghelp.dll` beanstanden, weil sie keine digitale Signatur hat. Lade sie nur über die Links in der Tabelle herunter.
- Wenn du ein anderes Programm benutzt, das `.dll`-Dateien in den Ordner `bin64` des Spiels legt, etwa um das FPS-Limit aufzuheben, schaltet die Engine nur den Teil für die Skripte ein, damit sich die beiden nicht stören. Es hilft weiterhin, aber weniger.
- Unser Paket sendet nichts. Das offizielle StarveJIT-Paket sendet Berichte, wenn das Spiel abstürzt. Sie können das Protokoll und den Chat der Partie enthalten. Wenn du das nicht willst, öffne `bin64\StarveJIT\StarveJITReporter.exe` im Spielordner und klicke auf **No**.

<a name="linux"></a>
## Linux

Für dedizierte 64-Bit-Server unter Ubuntu 20.04, Debian 11 oder neuer (glibc 2.29 oder neuer). Root ist nicht nötig, und der Spielordner bleibt unverändert.

1. Im Terminal des Servers, mit dem Benutzer, der das Spiel ausführt:

   ```sh
   curl -LO https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-linux-x64.tar.gz
   tar -xzf dst-server-turbo-linux-x64.tar.gz
   sh dst-server-turbo-linux/install.sh
   ```

2. Starte die Welt mit dem Befehl, den das Installationsprogramm am Ende anzeigt. Strg+C speichert und schließt alles.

   ```sh
   ~/.local/share/dst-server-turbo/start.sh Cluster_1
   ```

3. Wenn du schon ein Startskript hast, setze `turbo` vor den Befehl darin:

   ```sh
   ~/.local/share/dst-server-turbo/turbo ./dontstarve_dedicated_server_nullrenderer_x64 -cluster Cluster_1 -shard Master
   ```

4. Tritt dem Spiel bei. Im Panel sollte die Seite **Server** alle drei Optimierungen als **An** zeigen.

- Um nur einen Teil auszuschalten, ändere in `~/.local/share/dst-server-turbo/turbo.conf` die 1 in eine 0 und starte den Server neu.
- Zum Entfernen: `sh dst-server-turbo-linux/install.sh --uninstall`. Danach wieder den alten Befehl benutzen.
- Gemieteter Server: Das geht nur, wenn der Anbieter dich den Startbefehl ändern lässt. Zeig diese Seite seinem Support.

## Wenn etwas nicht klappt

- **Immer noch „Inaktiv“:** Prüfe die Spielversion in der Tabelle. Nach einem Spielupdate bleibt die Engine aus, bis eine Version erscheint, die es kennt. Der Rest funktioniert weiter.
- **Der Server startet nicht oder stürzt ab:** Entferne es und sieh, ob das hilft. [Erzähl uns dann, was passiert ist](https://github.com/C0ffiz/dst-server-turbo/issues), mit der Spielversion und dem, was auf dem Bildschirm stand.

Die Engine ist [StarveJIT](https://github.com/f1sherb0y/StarveJIT) von f1sherb0y, unter der MIT-Lizenz.

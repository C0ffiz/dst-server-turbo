# So aktivierst du die zusätzlichen Optimierungen

[English](en.md) · [Português](pt.md) · [Español](es.md) · [Français](fr.md) · **Deutsch** · [Italiano](it.md) · [Polski](pl.md) · [Русский](ru.md) · [한국어](ko.md) · [简体中文](zh.md) · [繁體中文](zht.md)

Die Mod [Server-Optimierer](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545) macht den Server schon allein leichter. Die Optimierungen auf dieser Seite stecken in einem eigenen Programm, das eine Mod nicht installieren kann.

**Nur wer den Server oder die Welt hostet, installiert es.** Wer nur mitspielt, muss nichts tun.

| Was es aktiviert | Was sich ändert | Windows | Linux |
| --- | --- | --- | --- |
| **Schnellere Engine** | Das Spiel rechnet schneller: viele Kreaturen, Mods und große Kämpfe fallen weniger ins Gewicht. | ja | ja |
| **Ruckelfrei speichern** | Die Welt wird gespeichert, ohne das Spiel anzuhalten. | nein | ja |
| **Große Speicherseiten** | Der Prozessor verliert weniger Zeit mit dem Speicher. | nein | ja |

Die Engine ist das offizielle [StarveJIT](https://github.com/f1sherb0y/StarveJIT) von f1sherb0y, unter der MIT-Lizenz. Das Installationsprogramm lädt sie von der Seite des Autors herunter und lässt das Programm weg, das ihm Absturzberichte sendet: Es wird nichts gesendet.

> Kostenloses Open-Source-Programm, ohne Verbindung zu Klei Entertainment und **ohne Garantie**: Nutzung auf eigene Gefahr. Mach vorher eine Kopie des Ordners mit deinen Welten.

<a name="windows"></a>
## Windows

1. Schließe das Spiel und alle Server auf diesem PC.
2. Lade [dst-server-turbo-windows-x64.zip](https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-windows-x64.zip) herunter und entpacke es in einen beliebigen Ordner.
3. Doppelklicke auf `install_windows.bat`. Es findet den Spielordner von selbst. Für einen dedizierten Server ziehst du den Serverordner auf diese Datei.
4. Öffne das Spiel und betritt deine Welt. Im Panel sollte die Seite **Server** jetzt **Schnellere Engine: An** zeigen.

Zum Entfernen alles schließen und auf `uninstall_windows.bat` doppelklicken.

- Windows oder dein Virenschutz kann die Datei `dbghelp.dll` beanstanden, weil sie keine digitale Signatur hat. Lade sie nur über den Link auf dieser Seite herunter.
- Wenn du ein anderes Programm benutzt, das `.dll`-Dateien in den Ordner `bin64` des Spiels legt, etwa um das FPS-Limit aufzuheben, schaltet die Engine nur den Teil für die Skripte ein, damit sich die beiden nicht stören. Es hilft weiterhin, aber weniger.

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

## Wenn das Spiel aktualisiert wird

Die Engine schaltet sich nur in Spielversionen ein, die sie kennt. Nach einem Update bleibt sie von selbst aus und das Spiel läuft wie immer, bis der Autor eine neue Version veröffentlicht. Das kann ein paar Tage dauern. Starte dann einfach das Installationsprogramm noch einmal: Es lädt immer die neueste. Welche Versionen sie kennt, steht auf der [Seite des Autors](https://github.com/f1sherb0y/StarveJIT/releases).

## Wenn etwas nicht klappt

- **Immer noch „Inaktiv“:** Vielleicht wurde das Spiel vor Kurzem aktualisiert. Starte das Installationsprogramm noch einmal und versuche es in ein paar Tagen erneut, falls sich nichts ändert. Der Rest funktioniert weiter.
- **Der Server startet nicht oder stürzt ab:** Entferne es und sieh, ob das hilft. [Erzähl uns dann, was passiert ist](https://github.com/C0ffiz/dst-server-turbo/issues), mit der Spielversion und dem, was auf dem Bildschirm stand.

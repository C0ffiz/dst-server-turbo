"""Escreve docs/install/<idioma>.md. Os textos estão aqui; comandos e links são iguais em todos, e os nomes das opções e das
páginas vêm dos textos do mod. Uso: python docs/gerar_guias.py"""
import re
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
REPO = "https://github.com/C0ffiz/dst-server-turbo"
MOD = "https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545"
NOMES = {"en": "English", "pt": "Português", "es": "Español", "fr": "Français", "de": "Deutsch", "it": "Italiano", "pl": "Polski",
         "ru": "Русский", "ko": "한국어", "zh": "简体中文", "zht": "繁體中文"}
PASTA = "~/.local/share/dst-server-turbo"

MODELO = """# {titulo}

{idiomas}

{intro}

| {col1} | {col2} | Windows | Linux |
| --- | --- | --- | --- |
| **{motor}** | {motor_muda} | {tem} | {tem} |
| **{salvar}** | {salvar_muda} | {falta} | {tem} |
| **{paginas}** | {paginas_muda} | {falta} | {tem} |

> {aviso}

## {versao_t}

{versao}

<a name="windows"></a>
## Windows

1. {win1}
2. {win2}
3. {win3}
4. {win4}

{win_remover}

- {win_antivirus}
- {win_outros}
- {win_relatorios}

<a name="linux"></a>
## Linux

{lin_quem}

1. {lin1}

   ```sh
   curl -LO {repo}/releases/latest/download/dst-server-turbo-linux-x64.tar.gz
   tar -xzf dst-server-turbo-linux-x64.tar.gz
   sh dst-server-turbo-linux/install.sh
   ```

2. {lin2}

   ```sh
   {pasta}/start.sh Cluster_1
   ```

3. {lin3}

   ```sh
   {pasta}/turbo ./dontstarve_dedicated_server_nullrenderer_x64 -cluster Cluster_1 -shard Master
   ```

4. {lin4}

- {lin_partes}
- {lin_remover}
- {lin_alugado}

## {problema_t}

- {problema1}
- {problema2}

{creditos}
"""

T = {}
T["pt"] = dict(
 titulo="Como ativar as otimizações extras",
 intro="O mod [Otimizador do Servidor]({mod}) já deixa o servidor mais leve sozinho. As otimizações desta página vêm num programa à parte, que um mod não pode instalar.\n\n**Só quem hospeda o servidor ou o mundo instala.** Quem entra para jogar não precisa fazer nada.",
 col1="O que ativa", col2="O que muda", tem="sim", falta="não",
 motor_muda="O jogo faz as contas mais rápido: muitos bichos, mods e brigas grandes pesam menos.",
 salvar_muda="O mundo é salvo sem parar a partida.", paginas_muda="O processador perde menos tempo com a memória.",
 aviso="Programa gratuito e de código aberto, sem ligação com a Klei Entertainment e **sem garantia**: o uso é por sua conta. Antes de começar, faça uma cópia da pasta dos seus mundos.",
 versao_t="Primeiro: veja a versão do seu jogo",
 versao="O número aparece no canto de baixo da tela inicial (por exemplo, 770015). A [tabela de versões](VERSIONS.md) diz qual arquivo serve para ele. Se o seu número não estiver lá, o motor acelerado não liga e o jogo roda como sempre: espere uma versão nova.",
 win1="Feche o jogo e os servidores abertos neste PC.",
 win2="Na [tabela de versões](VERSIONS.md), baixe o arquivo da coluna Windows e extraia numa pasta qualquer.",
 win3="Dê dois cliques em `install_windows.bat`. Ele acha a pasta do jogo sozinho. Para um servidor dedicado, arraste a pasta do servidor para cima desse arquivo.",
 win4="Abra o jogo e entre no seu mundo. No painel, a página **{aba_servidor}** deve mostrar **{motor}: {ligado}**.",
 win_remover="Para remover, feche tudo e dê dois cliques em `uninstall_windows.bat`.",
 win_antivirus="O Windows ou o antivírus pode estranhar o arquivo `dbghelp.dll`, porque ele não tem assinatura digital. Baixe só pelos links da tabela.",
 win_relatorios="O nosso pacote não envia nada. O pacote oficial do StarveJIT envia relatórios quando o jogo cai, e eles podem levar o registro e a conversa da partida. Para não enviar, abra `bin64\\StarveJIT\\StarveJITReporter.exe` na pasta do jogo e clique em **No**.",
 win_outros="Se você usa outro programa que põe arquivos `.dll` na pasta `bin64` do jogo, como um desbloqueador de FPS, o motor liga só a parte dos scripts, para os dois não brigarem. Ainda ajuda, mas menos.",
 lin_quem="Para servidores dedicados de 64 bits, no Ubuntu 20.04, no Debian 11 ou em sistemas mais novos (glibc 2.29 ou mais nova). Não precisa de root e não mexe na pasta do jogo.",
 lin1="No terminal do servidor, com o mesmo usuário que roda o jogo:",
 lin2="Ligue o mundo com o comando que o instalador mostrar no fim. Ctrl+C salva e fecha tudo.",
 lin3="Se você já tem um script que liga o servidor, ponha o `turbo` na frente do comando que está nele:",
 lin4="Entre no jogo. No painel, a página **{aba_servidor}** deve mostrar as três otimizações como **{ligado}**.",
 lin_partes="Para desligar só uma parte, troque 1 por 0 em `{pasta}/turbo.conf` e reinicie o servidor.",
 lin_remover="Para remover: `sh dst-server-turbo-linux/install.sh --uninstall`. Depois, volte a usar o comando antigo.",
 lin_alugado="Servidor alugado: só dá para usar se a empresa deixar trocar o comando que liga o servidor. Mostre esta página ao suporte dela.",
 problema_t="Se algo não der certo",
 problema1="**Continua \"{inativo}\":** confira a versão do jogo na tabela. Depois de uma atualização do jogo, o motor fica desligado até sair uma versão que a conheça. O resto continua funcionando.",
 problema2="**O servidor não liga ou cai:** remova e veja se resolve. Depois, [conte o que houve]({repo}/issues), com a versão do jogo e o que apareceu na tela.",
 creditos="O motor é o [StarveJIT](https://github.com/f1sherb0y/StarveJIT), de f1sherb0y, com licença MIT.")
T["en"] = dict(
 titulo="How to activate the extra optimizations",
 intro="The [Server Optimizer]({mod}) mod already makes the server lighter by itself. The optimizations on this page come in a separate program, which a mod cannot install.\n\n**Only whoever hosts the server or the world installs it.** Players who just join do not need to do anything.",
 col1="What it activates", col2="What changes", tem="yes", falta="no",
 motor_muda="The game does its math faster: lots of creatures, mods and big fights weigh less.",
 salvar_muda="The world is saved without stopping the match.", paginas_muda="The processor wastes less time on memory.",
 aviso="Free and open source program, not affiliated with Klei Entertainment and **with no warranty**: you use it at your own risk. Before you start, make a copy of the folder with your worlds.",
 versao_t="First: check your game's version",
 versao="The number is in the bottom corner of the main menu (for example, 770015). The [version table](VERSIONS.md) says which file works with it. If your number is not there, the accelerated engine does not turn on and the game runs as usual: wait for a new version.",
 win1="Close the game and any server running on this PC.",
 win2="In the [version table](VERSIONS.md), download the file in the Windows column and extract it to any folder.",
 win3="Double-click `install_windows.bat`. It finds the game's folder by itself. For a dedicated server, drag the server's folder onto that file.",
 win4="Open the game and enter your world. In the panel, the **{aba_servidor}** page should show **{motor}: {ligado}**.",
 win_remover="To remove it, close everything and double-click `uninstall_windows.bat`.",
 win_antivirus="Windows or your antivirus may complain about the `dbghelp.dll` file, because it has no digital signature. Download it only from the links in the table.",
 win_relatorios="Our package does not send anything. The official StarveJIT package sends reports when the game crashes, and they may include the match's log and chat. To stop that, open `bin64\\StarveJIT\\StarveJITReporter.exe` in the game's folder and click **No**.",
 win_outros="If you use another program that puts `.dll` files in the game's `bin64` folder, such as an FPS unlocker, the engine turns on only the part for the scripts, so that the two do not clash. It still helps, but less.",
 lin_quem="For 64-bit dedicated servers on Ubuntu 20.04, Debian 11 or newer systems (glibc 2.29 or newer). It does not need root and does not touch the game's folder.",
 lin1="In the server's terminal, with the same user that runs the game:",
 lin2="Start the world with the command the installer shows at the end. Ctrl+C saves and closes everything.",
 lin3="If you already have a script that starts the server, put `turbo` in front of the command in it:",
 lin4="Join the game. In the panel, the **{aba_servidor}** page should show the three optimizations as **{ligado}**.",
 lin_partes="To turn off just one part, change 1 to 0 in `{pasta}/turbo.conf` and restart the server.",
 lin_remover="To remove it: `sh dst-server-turbo-linux/install.sh --uninstall`. Then go back to your old command.",
 lin_alugado="Rented server: it only works if the company lets you change the command that starts the server. Show this page to their support.",
 problema_t="If something goes wrong",
 problema1="**Still \"{inativo}\":** check the game's version in the table. After a game update, the engine stays off until a version that knows it comes out. The rest keeps working.",
 problema2="**The server does not start, or crashes:** remove it and see if that solves it. Then [tell us what happened]({repo}/issues), with the game's version and what showed on the screen.",
 creditos="The engine is [StarveJIT](https://github.com/f1sherb0y/StarveJIT), by f1sherb0y, under the MIT license.")
T["es"] = dict(
 titulo="Cómo activar las optimizaciones extra",
 intro="El mod [Optimizador del servidor]({mod}) ya aligera el servidor por sí solo. Las optimizaciones de esta página vienen en un programa aparte, que un mod no puede instalar.\n\n**Solo lo instala quien aloja el servidor o el mundo.** Quien solo entra a jugar no tiene que hacer nada.",
 col1="Qué activa", col2="Qué cambia", tem="sí", falta="no",
 motor_muda="El juego calcula más rápido: muchas criaturas, mods y peleas grandes pesan menos.",
 salvar_muda="El mundo se guarda sin parar la partida.", paginas_muda="El procesador pierde menos tiempo con la memoria.",
 aviso="Programa gratuito y de código abierto, sin relación con Klei Entertainment y **sin garantía**: lo usas bajo tu responsabilidad. Antes de empezar, haz una copia de la carpeta de tus mundos.",
 versao_t="Primero: mira la versión de tu juego",
 versao="El número aparece en la esquina inferior de la pantalla inicial (por ejemplo, 770015). La [tabla de versiones](VERSIONS.md) dice qué archivo le sirve. Si tu número no está, el motor acelerado no se activa y el juego funciona como siempre: espera una versión nueva.",
 win1="Cierra el juego y los servidores abiertos en este PC.",
 win2="En la [tabla de versiones](VERSIONS.md), descarga el archivo de la columna Windows y extráelo en cualquier carpeta.",
 win3="Haz doble clic en `install_windows.bat`. Encuentra solo la carpeta del juego. Para un servidor dedicado, arrastra la carpeta del servidor sobre ese archivo.",
 win4="Abre el juego y entra en tu mundo. En el panel, la página **{aba_servidor}** debe mostrar **{motor}: {ligado}**.",
 win_remover="Para quitarlo, cierra todo y haz doble clic en `uninstall_windows.bat`.",
 win_antivirus="Windows o el antivirus puede desconfiar del archivo `dbghelp.dll`, porque no tiene firma digital. Descárgalo solo desde los enlaces de la tabla.",
 win_relatorios="Nuestro paquete no envía nada. El paquete oficial de StarveJIT envía informes cuando el juego se cierra por un error, y pueden incluir el registro y el chat de la partida. Para no enviarlos, abre `bin64\\StarveJIT\\StarveJITReporter.exe` en la carpeta del juego y haz clic en **No**.",
 win_outros="Si usas otro programa que pone archivos `.dll` en la carpeta `bin64` del juego, como un desbloqueador de FPS, el motor activa solo la parte de los scripts, para que los dos no choquen. Sigue ayudando, pero menos.",
 lin_quem="Para servidores dedicados de 64 bits, en Ubuntu 20.04, Debian 11 o sistemas más nuevos (glibc 2.29 o posterior). No necesita root y no toca la carpeta del juego.",
 lin1="En la terminal del servidor, con el mismo usuario que ejecuta el juego:",
 lin2="Inicia el mundo con el comando que muestra el instalador al final. Ctrl+C guarda y cierra todo.",
 lin3="Si ya tienes un script que inicia el servidor, pon `turbo` delante del comando que contiene:",
 lin4="Entra en el juego. En el panel, la página **{aba_servidor}** debe mostrar las tres optimizaciones como **{ligado}**.",
 lin_partes="Para desactivar solo una parte, cambia 1 por 0 en `{pasta}/turbo.conf` y reinicia el servidor.",
 lin_remover="Para quitarlo: `sh dst-server-turbo-linux/install.sh --uninstall`. Después, vuelve a usar el comando de antes.",
 lin_alugado="Servidor alquilado: solo funciona si la empresa permite cambiar el comando que inicia el servidor. Enseña esta página a su soporte.",
 problema_t="Si algo sale mal",
 problema1="**Sigue \"{inativo}\":** comprueba la versión del juego en la tabla. Después de una actualización del juego, el motor queda apagado hasta que salga una versión que la conozca. Lo demás sigue funcionando.",
 problema2="**El servidor no arranca o se cierra:** quítalo y mira si se arregla. Después, [cuéntanos qué pasó]({repo}/issues), con la versión del juego y lo que salió en la pantalla.",
 creditos="El motor es [StarveJIT](https://github.com/f1sherb0y/StarveJIT), de f1sherb0y, con licencia MIT.")
T["fr"] = dict(
 titulo="Comment activer les optimisations supplémentaires",
 intro="Le mod [Optimiseur du serveur]({mod}) allège déjà le serveur à lui seul. Les optimisations de cette page viennent d'un programme séparé, qu'un mod ne peut pas installer.\n\n**Seule la personne qui héberge le serveur ou le monde l'installe.** Ceux qui rejoignent simplement la partie n'ont rien à faire.",
 col1="Ce que ça active", col2="Ce qui change", tem="oui", falta="non",
 motor_muda="Le jeu calcule plus vite : beaucoup de créatures, de mods et les gros combats pèsent moins.",
 salvar_muda="Le monde est sauvegardé sans arrêter la partie.", paginas_muda="Le processeur perd moins de temps avec la mémoire.",
 aviso="Programme gratuit et open source, sans lien avec Klei Entertainment et **sans garantie** : vous l'utilisez à vos risques. Avant de commencer, faites une copie du dossier de vos mondes.",
 versao_t="D'abord : vérifiez la version de votre jeu",
 versao="Le numéro est affiché dans le coin inférieur de l'écran d'accueil (par exemple, 770015). Le [tableau des versions](VERSIONS.md) indique quel fichier lui convient. Si votre numéro n'y est pas, le moteur accéléré ne s'active pas et le jeu tourne comme d'habitude : attendez une nouvelle version.",
 win1="Fermez le jeu et les serveurs ouverts sur ce PC.",
 win2="Dans le [tableau des versions](VERSIONS.md), téléchargez le fichier de la colonne Windows et extrayez-le dans un dossier quelconque.",
 win3="Double-cliquez sur `install_windows.bat`. Il trouve tout seul le dossier du jeu. Pour un serveur dédié, faites glisser le dossier du serveur sur ce fichier.",
 win4="Ouvrez le jeu et entrez dans votre monde. Dans le panneau, la page **{aba_servidor}** doit afficher **{motor} : {ligado}**.",
 win_remover="Pour le retirer, fermez tout et double-cliquez sur `uninstall_windows.bat`.",
 win_antivirus="Windows ou l'antivirus peut se méfier du fichier `dbghelp.dll`, car il n'a pas de signature numérique. Téléchargez-le uniquement depuis les liens du tableau.",
 win_relatorios="Notre paquet n'envoie rien. Le paquet officiel de StarveJIT envoie des rapports quand le jeu plante, et ils peuvent contenir le journal et la discussion de la partie. Pour ne rien envoyer, ouvrez `bin64\\StarveJIT\\StarveJITReporter.exe` dans le dossier du jeu et cliquez sur **No**.",
 win_outros="Si vous utilisez un autre programme qui place des fichiers `.dll` dans le dossier `bin64` du jeu, comme un débloqueur de FPS, le moteur n'active que la partie des scripts, pour éviter un conflit. Cela aide encore, mais moins.",
 lin_quem="Pour les serveurs dédiés 64 bits, sous Ubuntu 20.04, Debian 11 ou plus récent (glibc 2.29 ou plus récente). Pas besoin de root, et le dossier du jeu n'est pas modifié.",
 lin1="Dans le terminal du serveur, avec l'utilisateur qui lance le jeu :",
 lin2="Lancez le monde avec la commande que l'installateur affiche à la fin. Ctrl+C sauvegarde et ferme tout.",
 lin3="Si vous avez déjà un script qui lance le serveur, mettez `turbo` devant la commande qu'il contient :",
 lin4="Entrez dans le jeu. Dans le panneau, la page **{aba_servidor}** doit afficher les trois optimisations comme **{ligado}**.",
 lin_partes="Pour désactiver une seule partie, remplacez 1 par 0 dans `{pasta}/turbo.conf` et redémarrez le serveur.",
 lin_remover="Pour le retirer : `sh dst-server-turbo-linux/install.sh --uninstall`. Reprenez ensuite votre ancienne commande.",
 lin_alugado="Serveur loué : cela ne marche que si l'entreprise permet de changer la commande qui lance le serveur. Montrez cette page à son support.",
 problema_t="Si quelque chose ne va pas",
 problema1="**Toujours « {inativo} » :** vérifiez la version du jeu dans le tableau. Après une mise à jour du jeu, le moteur reste désactivé jusqu'à la sortie d'une version qui la connaît. Le reste continue de fonctionner.",
 problema2="**Le serveur ne démarre pas ou plante :** retirez-le et voyez si cela règle le problème. Ensuite, [dites-nous ce qui s'est passé]({repo}/issues), avec la version du jeu et ce qui s'est affiché à l'écran.",
 creditos="Le moteur est [StarveJIT](https://github.com/f1sherb0y/StarveJIT), de f1sherb0y, sous licence MIT.")
T["de"] = dict(
 titulo="So aktivierst du die zusätzlichen Optimierungen",
 intro="Die Mod [Server-Optimierer]({mod}) macht den Server schon allein leichter. Die Optimierungen auf dieser Seite stecken in einem eigenen Programm, das eine Mod nicht installieren kann.\n\n**Nur wer den Server oder die Welt hostet, installiert es.** Wer nur mitspielt, muss nichts tun.",
 col1="Was es aktiviert", col2="Was sich ändert", tem="ja", falta="nein",
 motor_muda="Das Spiel rechnet schneller: viele Kreaturen, Mods und große Kämpfe fallen weniger ins Gewicht.",
 salvar_muda="Die Welt wird gespeichert, ohne das Spiel anzuhalten.", paginas_muda="Der Prozessor verliert weniger Zeit mit dem Speicher.",
 aviso="Kostenloses Open-Source-Programm, ohne Verbindung zu Klei Entertainment und **ohne Garantie**: Nutzung auf eigene Gefahr. Mach vorher eine Kopie des Ordners mit deinen Welten.",
 versao_t="Zuerst: Sieh nach, welche Spielversion du hast",
 versao="Die Nummer steht in der unteren Ecke des Startbildschirms (zum Beispiel 770015). Die [Versionstabelle](VERSIONS.md) sagt, welche Datei dazu passt. Steht deine Nummer nicht dort, schaltet sich die beschleunigte Engine nicht ein und das Spiel läuft wie immer: Warte auf eine neue Version.",
 win1="Schließe das Spiel und alle Server auf diesem PC.",
 win2="Lade in der [Versionstabelle](VERSIONS.md) die Datei aus der Spalte Windows herunter und entpacke sie in einen beliebigen Ordner.",
 win3="Doppelklicke auf `install_windows.bat`. Es findet den Spielordner von selbst. Für einen dedizierten Server ziehst du den Serverordner auf diese Datei.",
 win4="Öffne das Spiel und betritt deine Welt. Im Panel sollte die Seite **{aba_servidor}** jetzt **{motor}: {ligado}** zeigen.",
 win_remover="Zum Entfernen alles schließen und auf `uninstall_windows.bat` doppelklicken.",
 win_antivirus="Windows oder dein Virenschutz kann die Datei `dbghelp.dll` beanstanden, weil sie keine digitale Signatur hat. Lade sie nur über die Links in der Tabelle herunter.",
 win_relatorios="Unser Paket sendet nichts. Das offizielle StarveJIT-Paket sendet Berichte, wenn das Spiel abstürzt. Sie können das Protokoll und den Chat der Partie enthalten. Wenn du das nicht willst, öffne `bin64\\StarveJIT\\StarveJITReporter.exe` im Spielordner und klicke auf **No**.",
 win_outros="Wenn du ein anderes Programm benutzt, das `.dll`-Dateien in den Ordner `bin64` des Spiels legt, etwa um das FPS-Limit aufzuheben, schaltet die Engine nur den Teil für die Skripte ein, damit sich die beiden nicht stören. Es hilft weiterhin, aber weniger.",
 lin_quem="Für dedizierte 64-Bit-Server unter Ubuntu 20.04, Debian 11 oder neuer (glibc 2.29 oder neuer). Root ist nicht nötig, und der Spielordner bleibt unverändert.",
 lin1="Im Terminal des Servers, mit dem Benutzer, der das Spiel ausführt:",
 lin2="Starte die Welt mit dem Befehl, den das Installationsprogramm am Ende anzeigt. Strg+C speichert und schließt alles.",
 lin3="Wenn du schon ein Startskript hast, setze `turbo` vor den Befehl darin:",
 lin4="Tritt dem Spiel bei. Im Panel sollte die Seite **{aba_servidor}** alle drei Optimierungen als **{ligado}** zeigen.",
 lin_partes="Um nur einen Teil auszuschalten, ändere in `{pasta}/turbo.conf` die 1 in eine 0 und starte den Server neu.",
 lin_remover="Zum Entfernen: `sh dst-server-turbo-linux/install.sh --uninstall`. Danach wieder den alten Befehl benutzen.",
 lin_alugado="Gemieteter Server: Das geht nur, wenn der Anbieter dich den Startbefehl ändern lässt. Zeig diese Seite seinem Support.",
 problema_t="Wenn etwas nicht klappt",
 problema1="**Immer noch „{inativo}“:** Prüfe die Spielversion in der Tabelle. Nach einem Spielupdate bleibt die Engine aus, bis eine Version erscheint, die es kennt. Der Rest funktioniert weiter.",
 problema2="**Der Server startet nicht oder stürzt ab:** Entferne es und sieh, ob das hilft. [Erzähl uns dann, was passiert ist]({repo}/issues), mit der Spielversion und dem, was auf dem Bildschirm stand.",
 creditos="Die Engine ist [StarveJIT](https://github.com/f1sherb0y/StarveJIT) von f1sherb0y, unter der MIT-Lizenz.")
T["it"] = dict(
 titulo="Come attivare le ottimizzazioni extra",
 intro="La mod [Ottimizzatore del server]({mod}) alleggerisce già il server da sola. Le ottimizzazioni di questa pagina stanno in un programma a parte, che una mod non può installare.\n\n**Lo installa solo chi ospita il server o il mondo.** Chi entra soltanto per giocare non deve fare nulla.",
 col1="Cosa attiva", col2="Cosa cambia", tem="sì", falta="no",
 motor_muda="Il gioco fa i calcoli più in fretta: tante creature, mod e grandi combattimenti pesano meno.",
 salvar_muda="Il mondo viene salvato senza fermare la partita.", paginas_muda="Il processore perde meno tempo con la memoria.",
 aviso="Programma gratuito e open source, non legato a Klei Entertainment e **senza garanzia**: lo usi a tuo rischio. Prima di iniziare, fai una copia della cartella dei tuoi mondi.",
 versao_t="Prima di tutto: controlla la versione del gioco",
 versao="Il numero è nell'angolo in basso della schermata iniziale (per esempio, 770015). La [tabella delle versioni](VERSIONS.md) dice quale file va bene. Se il tuo numero non c'è, il motore accelerato non si attiva e il gioco funziona come sempre: aspetta una nuova versione.",
 win1="Chiudi il gioco e i server aperti su questo PC.",
 win2="Nella [tabella delle versioni](VERSIONS.md), scarica il file della colonna Windows ed estrailo in una cartella qualsiasi.",
 win3="Fai doppio clic su `install_windows.bat`. Trova da solo la cartella del gioco. Per un server dedicato, trascina la cartella del server su quel file.",
 win4="Apri il gioco ed entra nel tuo mondo. Nel pannello, la pagina **{aba_servidor}** deve mostrare **{motor}: {ligado}**.",
 win_remover="Per rimuoverlo, chiudi tutto e fai doppio clic su `uninstall_windows.bat`.",
 win_antivirus="Windows o l'antivirus può insospettirsi per il file `dbghelp.dll`, perché non ha una firma digitale. Scaricalo solo dai link della tabella.",
 win_relatorios="Il nostro pacchetto non invia nulla. Il pacchetto ufficiale di StarveJIT invia segnalazioni quando il gioco va in crash, e possono contenere il registro e la chat della partita. Per non inviarle, apri `bin64\\StarveJIT\\StarveJITReporter.exe` nella cartella del gioco e clicca su **No**.",
 win_outros="Se usi un altro programma che mette file `.dll` nella cartella `bin64` del gioco, come uno sblocca-FPS, il motore attiva solo la parte degli script, per evitare conflitti. Aiuta ancora, ma meno.",
 lin_quem="Per server dedicati a 64 bit, su Ubuntu 20.04, Debian 11 o sistemi più recenti (glibc 2.29 o più recente). Non serve root e la cartella del gioco non viene toccata.",
 lin1="Nel terminale del server, con lo stesso utente che esegue il gioco:",
 lin2="Avvia il mondo con il comando che l'installatore mostra alla fine. Ctrl+C salva e chiude tutto.",
 lin3="Se hai già uno script che avvia il server, metti `turbo` davanti al comando che contiene:",
 lin4="Entra nel gioco. Nel pannello, la pagina **{aba_servidor}** deve mostrare le tre ottimizzazioni come **{ligado}**.",
 lin_partes="Per disattivare solo una parte, cambia 1 in 0 in `{pasta}/turbo.conf` e riavvia il server.",
 lin_remover="Per rimuoverlo: `sh dst-server-turbo-linux/install.sh --uninstall`. Poi torna a usare il vecchio comando.",
 lin_alugado="Server a noleggio: funziona solo se l'azienda permette di cambiare il comando che avvia il server. Mostra questa pagina alla loro assistenza.",
 problema_t="Se qualcosa va storto",
 problema1="**Resta \"{inativo}\":** controlla la versione del gioco nella tabella. Dopo un aggiornamento del gioco, il motore resta spento finché non esce una versione che lo riconosce. Il resto continua a funzionare.",
 problema2="**Il server non parte o va in crash:** rimuovilo e vedi se si risolve. Poi [raccontaci cos'è successo]({repo}/issues), con la versione del gioco e quello che è apparso sullo schermo.",
 creditos="Il motore è [StarveJIT](https://github.com/f1sherb0y/StarveJIT), di f1sherb0y, con licenza MIT.")
T["pl"] = dict(
 titulo="Jak włączyć dodatkowe optymalizacje",
 intro="Mod [Optymalizator serwera]({mod}) już sam odciąża serwer. Optymalizacje z tej strony są w osobnym programie, którego mod nie może zainstalować.\n\n**Instaluje go tylko ten, kto hostuje serwer lub świat.** Kto tylko dołącza do gry, nie musi nic robić.",
 col1="Co włącza", col2="Co się zmienia", tem="tak", falta="nie",
 motor_muda="Gra liczy szybciej: dużo stworzeń, mody i duże walki mniej obciążają serwer.",
 salvar_muda="Świat zapisuje się bez zatrzymywania gry.", paginas_muda="Procesor traci mniej czasu na obsługę pamięci.",
 aviso="Darmowy program o otwartym kodzie, niezwiązany z Klei Entertainment i **bez gwarancji**: używasz go na własne ryzyko. Zanim zaczniesz, zrób kopię folderu ze swoimi światami.",
 versao_t="Najpierw sprawdź wersję gry",
 versao="Numer jest w dolnym rogu ekranu startowego (na przykład 770015). [Tabela wersji](VERSIONS.md) mówi, który plik do niego pasuje. Jeśli nie ma tam twojego numeru, przyspieszony silnik się nie włączy, a gra będzie działać jak zwykle: poczekaj na nową wersję.",
 win1="Zamknij grę i serwery działające na tym komputerze.",
 win2="W [tabeli wersji](VERSIONS.md) pobierz plik z kolumny Windows i rozpakuj go do dowolnego folderu.",
 win3="Kliknij dwukrotnie `install_windows.bat`. Sam znajdzie folder gry. Dla serwera dedykowanego przeciągnij folder serwera na ten plik.",
 win4="Otwórz grę i wejdź do swojego świata. W panelu strona **{aba_servidor}** powinna pokazywać **{motor}: {ligado}**.",
 win_remover="Aby usunąć, zamknij wszystko i kliknij dwukrotnie `uninstall_windows.bat`.",
 win_antivirus="Windows lub antywirus może zgłosić plik `dbghelp.dll`, bo nie ma on podpisu cyfrowego. Pobieraj go tylko z linków w tabeli.",
 win_relatorios="Nasz pakiet niczego nie wysyła. Oficjalny pakiet StarveJIT wysyła raporty, gdy gra się zawiesi lub zamknie z błędem. Mogą one zawierać dziennik i czat z gry. Aby ich nie wysyłać, otwórz `bin64\\StarveJIT\\StarveJITReporter.exe` w folderze gry i kliknij **No**.",
 win_outros="Jeśli używasz innego programu, który umieszcza pliki `.dll` w folderze `bin64` gry, na przykład do odblokowania FPS, silnik włącza tylko część dla skryptów, żeby programy się nie gryzły. Nadal pomaga, ale mniej.",
 lin_quem="Dla 64-bitowych serwerów dedykowanych na Ubuntu 20.04, Debianie 11 lub nowszych (glibc 2.29 lub nowsza). Nie wymaga roota i nie zmienia folderu gry.",
 lin1="W terminalu serwera, jako ten sam użytkownik, który uruchamia grę:",
 lin2="Uruchom świat poleceniem, które instalator pokaże na końcu. Ctrl+C zapisuje i zamyka wszystko.",
 lin3="Jeśli masz już skrypt uruchamiający serwer, wstaw `turbo` przed poleceniem, które w nim jest:",
 lin4="Wejdź do gry. W panelu strona **{aba_servidor}** powinna pokazywać trzy optymalizacje jako **{ligado}**.",
 lin_partes="Aby wyłączyć tylko jedną część, zmień 1 na 0 w `{pasta}/turbo.conf` i uruchom serwer ponownie.",
 lin_remover="Aby usunąć: `sh dst-server-turbo-linux/install.sh --uninstall`. Potem wróć do starego polecenia.",
 lin_alugado="Wynajęty serwer: zadziała tylko wtedy, gdy firma pozwala zmienić polecenie uruchamiające serwer. Pokaż tę stronę jej pomocy technicznej.",
 problema_t="Jeśli coś nie działa",
 problema1="**Nadal „{inativo}”:** sprawdź wersję gry w tabeli. Po aktualizacji gry silnik jest wyłączony, dopóki nie wyjdzie wersja, która ją zna. Reszta działa dalej.",
 problema2="**Serwer się nie uruchamia albo się wyłącza:** usuń program i sprawdź, czy to pomogło. Potem [opisz, co się stało]({repo}/issues), podając wersję gry i to, co pojawiło się na ekranie.",
 creditos="Silnik to [StarveJIT](https://github.com/f1sherb0y/StarveJIT) autorstwa f1sherb0y, na licencji MIT.")
T["ru"] = dict(
 titulo="Как включить дополнительные оптимизации",
 intro="Мод [Оптимизатор сервера]({mod}) уже сам облегчает работу сервера. Оптимизации с этой страницы находятся в отдельной программе, которую мод установить не может.\n\n**Её устанавливает только тот, кто держит сервер или мир.** Тем, кто просто заходит поиграть, ничего делать не нужно.",
 col1="Что включает", col2="Что меняется", tem="да", falta="нет",
 motor_muda="Игра считает быстрее: много существ, моды и большие бои нагружают её меньше.",
 salvar_muda="Мир сохраняется без остановки игры.", paginas_muda="Процессор тратит меньше времени на работу с памятью.",
 aviso="Бесплатная программа с открытым кодом, не связана с Klei Entertainment и предоставляется **без гарантий**: вы используете её на свой риск. Перед началом сделайте копию папки со своими мирами.",
 versao_t="Сначала узнайте версию игры",
 versao="Номер указан в нижнем углу главного экрана (например, 770015). В [таблице версий](VERSIONS.md) написано, какой файл для неё подходит. Если вашего номера там нет, ускоренный движок не включится и игра будет работать как обычно: подождите новую версию.",
 win1="Закройте игру и серверы, запущенные на этом компьютере.",
 win2="В [таблице версий](VERSIONS.md) скачайте файл из столбца Windows и распакуйте его в любую папку.",
 win3="Дважды щёлкните `install_windows.bat`. Он сам найдёт папку игры. Для выделенного сервера перетащите папку сервера на этот файл.",
 win4="Откройте игру и войдите в свой мир. В панели на странице **{aba_servidor}** должно быть **{motor}: {ligado}**.",
 win_remover="Чтобы удалить, закройте всё и дважды щёлкните `uninstall_windows.bat`.",
 win_antivirus="Windows или антивирус может пожаловаться на файл `dbghelp.dll`, потому что у него нет цифровой подписи. Скачивайте его только по ссылкам из таблицы.",
 win_relatorios="Наш пакет ничего не отправляет. Официальный пакет StarveJIT отправляет отчёты при сбое игры, и в них могут попасть журнал и чат. Чтобы их не отправлять, откройте `bin64\\StarveJIT\\StarveJITReporter.exe` в папке игры и нажмите **No**.",
 win_outros="Если вы пользуетесь другой программой, которая кладёт файлы `.dll` в папку `bin64` игры, например для снятия ограничения FPS, движок включает только часть для скриптов, чтобы они не мешали друг другу. Польза остаётся, но меньшая.",
 lin_quem="Для 64-разрядных выделенных серверов на Ubuntu 20.04, Debian 11 и новее (glibc 2.29 или новее). Права root не нужны, папка игры не изменяется.",
 lin1="В терминале сервера, от имени того же пользователя, который запускает игру:",
 lin2="Запустите мир командой, которую установщик покажет в конце. Ctrl+C сохраняет и закрывает всё.",
 lin3="Если у вас уже есть скрипт запуска сервера, поставьте `turbo` перед командой в нём:",
 lin4="Зайдите в игру. В панели на странице **{aba_servidor}** у трёх оптимизаций должно быть **{ligado}**.",
 lin_partes="Чтобы отключить только одну часть, замените 1 на 0 в `{pasta}/turbo.conf` и перезапустите сервер.",
 lin_remover="Чтобы удалить: `sh dst-server-turbo-linux/install.sh --uninstall`. Затем вернитесь к прежней команде.",
 lin_alugado="Арендованный сервер: сработает, только если компания разрешает менять команду запуска. Покажите эту страницу её поддержке.",
 problema_t="Если что-то не получилось",
 problema1="**По-прежнему «{inativo}»:** проверьте версию игры в таблице. После обновления игры движок отключён, пока не выйдет версия, которая его знает. Остальное продолжает работать.",
 problema2="**Сервер не запускается или падает:** удалите программу и проверьте, помогло ли это. Затем [расскажите, что произошло]({repo}/issues), указав версию игры и то, что появилось на экране.",
 creditos="Движок — [StarveJIT](https://github.com/f1sherb0y/StarveJIT), автор f1sherb0y, лицензия MIT.")
T["ko"] = dict(
 titulo="추가 최적화 활성화 방법",
 intro="[서버 최적화]({mod}) 모드는 그 자체로 이미 서버를 가볍게 합니다. 이 페이지의 최적화는 모드가 설치할 수 없는 별도의 프로그램에 들어 있습니다.\n\n**서버나 세계를 여는 사람만 설치하면 됩니다.** 접속만 하는 플레이어는 아무것도 할 필요가 없습니다.",
 col1="활성화되는 기능", col2="달라지는 점", tem="예", falta="아니요",
 motor_muda="게임의 계산이 빨라져 많은 생물, 모드, 큰 전투의 부담이 줄어듭니다.",
 salvar_muda="게임을 멈추지 않고 세계를 저장합니다.", paginas_muda="프로세서가 메모리에 쓰는 시간이 줄어듭니다.",
 aviso="무료 오픈 소스 프로그램이며 Klei Entertainment와 관련이 없고 **보증이 없습니다**. 사용에 따른 책임은 본인에게 있습니다. 시작하기 전에 세계 폴더를 복사해 두세요.",
 versao_t="먼저 게임 버전을 확인하세요",
 versao="번호는 시작 화면 아래쪽 구석에 있습니다(예: 770015). [버전 표](VERSIONS.md)에서 맞는 파일을 확인하세요. 번호가 표에 없으면 가속 엔진은 켜지지 않고 게임은 평소처럼 실행됩니다. 새 버전을 기다려 주세요.",
 win1="게임과 이 PC에서 실행 중인 서버를 모두 닫으세요.",
 win2="[버전 표](VERSIONS.md)의 Windows 열에 있는 파일을 내려받아 원하는 폴더에 압축을 푸세요.",
 win3="`install_windows.bat`을 더블 클릭하세요. 게임 폴더는 자동으로 찾습니다. 전용 서버라면 서버 폴더를 이 파일 위로 끌어다 놓으세요.",
 win4="게임을 열고 자신의 세계에 들어가세요. 패널의 **{aba_servidor}** 페이지에 **{motor}: {ligado}**이 표시되어야 합니다.",
 win_remover="제거하려면 모두 닫고 `uninstall_windows.bat`을 더블 클릭하세요.",
 win_antivirus="`dbghelp.dll` 파일에는 디지털 서명이 없어서 Windows나 백신이 경고할 수 있습니다. 반드시 표의 링크에서만 내려받으세요.",
 win_relatorios="저희 패키지는 아무것도 보내지 않습니다. 공식 StarveJIT 패키지는 게임이 비정상 종료되면 보고서를 보내며, 여기에 게임 로그와 채팅이 포함될 수 있습니다. 보내지 않으려면 게임 폴더의 `bin64\\StarveJIT\\StarveJITReporter.exe`를 열고 **No**를 누르세요.",
 win_outros="FPS 제한 해제 프로그램처럼 게임의 `bin64` 폴더에 `.dll` 파일을 넣는 다른 프로그램을 사용하면, 충돌을 피하기 위해 엔진은 스크립트 부분만 켭니다. 여전히 도움이 되지만 효과는 줄어듭니다.",
 lin_quem="Ubuntu 20.04, Debian 11 이상(glibc 2.29 이상)의 64비트 전용 서버용입니다. root 권한이 필요 없고 게임 폴더를 건드리지 않습니다.",
 lin1="서버 터미널에서, 게임을 실행하는 사용자로 입력하세요.",
 lin2="설치가 끝날 때 표시되는 명령으로 세계를 시작하세요. Ctrl+C를 누르면 저장하고 모두 닫습니다.",
 lin3="서버를 시작하는 스크립트가 이미 있다면 그 안의 명령 앞에 `turbo`를 붙이세요.",
 lin4="게임에 접속하세요. 패널의 **{aba_servidor}** 페이지에 세 가지 최적화가 **{ligado}**으로 표시되어야 합니다.",
 lin_partes="일부만 끄려면 `{pasta}/turbo.conf`에서 1을 0으로 바꾸고 서버를 다시 시작하세요.",
 lin_remover="제거: `sh dst-server-turbo-linux/install.sh --uninstall`. 그다음 원래 명령을 사용하세요.",
 lin_alugado="임대 서버: 업체가 서버 시작 명령을 바꿀 수 있게 해 줄 때만 사용할 수 있습니다. 이 페이지를 고객 지원에 보여 주세요.",
 problema_t="문제가 생기면",
 problema1="**계속 \"{inativo}\"으로 표시됨:** 표에서 게임 버전을 확인하세요. 게임이 업데이트되면 그 버전을 아는 엔진이 나올 때까지 엔진이 꺼져 있습니다. 나머지는 계속 작동합니다.",
 problema2="**서버가 시작되지 않거나 종료됨:** 제거한 뒤 해결되는지 확인하세요. 그다음 게임 버전과 화면에 나온 내용을 적어 [알려 주세요]({repo}/issues).",
 creditos="엔진은 f1sherb0y의 [StarveJIT](https://github.com/f1sherb0y/StarveJIT)이며 MIT 라이선스입니다.")
T["zh"] = dict(
 titulo="如何启用额外的优化",
 intro="[服务器优化]({mod})模组本身已经能让服务器更轻快。本页的优化来自一个独立程序，模组无法安装它。\n\n**只有开服或主持世界的人需要安装。** 只是加入游戏的玩家什么都不用做。",
 col1="启用的功能", col2="有什么变化", tem="有", falta="无",
 motor_muda="游戏计算得更快：生物多、模组多和大型战斗时负担更小。",
 salvar_muda="保存世界时不会让游戏停顿。", paginas_muda="处理器花在内存上的时间更少。",
 aviso="免费的开源程序，与 Klei Entertainment 无关，**不提供任何担保**，使用风险自负。开始之前，请先备份你的世界文件夹。",
 versao_t="第一步：查看游戏版本",
 versao="版本号在主界面底部的角落（例如 770015）。[版本表](VERSIONS.md)会告诉你该用哪个文件。如果表中没有你的版本号，加速引擎不会启动，游戏照常运行：请等待新版本。",
 win1="关闭游戏以及这台电脑上正在运行的服务器。",
 win2="在[版本表](VERSIONS.md)中下载 Windows 一列的文件，解压到任意文件夹。",
 win3="双击 `install_windows.bat`。它会自动找到游戏文件夹。如果是专用服务器，请把服务器文件夹拖到这个文件上。",
 win4="打开游戏并进入你的世界。面板的“{aba_servidor}”页面应显示 **{motor}：{ligado}**。",
 win_remover="要卸载，请关闭所有程序，然后双击 `uninstall_windows.bat`。",
 win_antivirus="`dbghelp.dll` 没有数字签名，Windows 或杀毒软件可能会报警。请只从表中的链接下载。",
 win_relatorios="我们的安装包不会发送任何内容。StarveJIT 官方包会在游戏崩溃时发送报告，其中可能包含游戏日志和聊天内容。如果不想发送，请打开游戏文件夹中的 `bin64\\StarveJIT\\StarveJITReporter.exe`，点击 **No**。",
 win_outros="如果你使用其他会在游戏 `bin64` 文件夹中放置 `.dll` 文件的程序（例如解锁帧率的工具），引擎只会启用脚本部分，以免两者冲突。仍有帮助，但效果会小一些。",
 lin_quem="适用于 64 位专用服务器，系统为 Ubuntu 20.04、Debian 11 或更新版本（glibc 2.29 或更高）。不需要 root 权限，也不会改动游戏文件夹。",
 lin1="在服务器终端中，使用运行游戏的同一个用户执行：",
 lin2="用安装程序最后显示的命令启动世界。按 Ctrl+C 会保存并关闭全部。",
 lin3="如果你已经有启动服务器的脚本，请把 `turbo` 放在其中命令的前面：",
 lin4="进入游戏。面板的“{aba_servidor}”页面应把这三项优化都显示为“{ligado}”。",
 lin_partes="如果只想关闭其中一项，请在 `{pasta}/turbo.conf` 中把 1 改为 0，然后重启服务器。",
 lin_remover="卸载：`sh dst-server-turbo-linux/install.sh --uninstall`。之后改回原来的命令即可。",
 lin_alugado="租用的服务器：只有服务商允许修改启动命令时才能使用。可以把本页给他们的客服看。",
 problema_t="如果遇到问题",
 problema1="**仍然显示“{inativo}”：** 请在表中核对游戏版本。游戏更新后，引擎会保持关闭，直到支持该版本的引擎发布。其余部分照常工作。",
 problema2="**服务器无法启动或崩溃：** 请先卸载，看看是否恢复正常。然后[告诉我们发生了什么]({repo}/issues)，并附上游戏版本和屏幕上显示的内容。",
 creditos="引擎是 f1sherb0y 开发的 [StarveJIT](https://github.com/f1sherb0y/StarveJIT)，采用 MIT 许可证。")
T["zht"] = dict(
 titulo="如何啟用額外的最佳化",
 intro="[伺服器最佳化]({mod})模組本身已經能讓伺服器更輕快。本頁的最佳化來自一個獨立程式，模組無法安裝它。\n\n**只有架設伺服器或主持世界的人需要安裝。** 只是加入遊戲的玩家什麼都不用做。",
 col1="啟用的功能", col2="有什麼變化", tem="有", falta="無",
 motor_muda="遊戲計算得更快：生物多、模組多和大型戰鬥時負擔更小。",
 salvar_muda="儲存世界時不會讓遊戲停頓。", paginas_muda="處理器花在記憶體上的時間更少。",
 aviso="免費的開源程式，與 Klei Entertainment 無關，**不提供任何擔保**，使用風險自負。開始之前，請先備份你的世界資料夾。",
 versao_t="第一步：查看遊戲版本",
 versao="版本號在主畫面底部的角落（例如 770015）。[版本表](VERSIONS.md)會告訴你該用哪個檔案。如果表中沒有你的版本號，加速引擎不會啟動，遊戲照常執行：請等待新版本。",
 win1="關閉遊戲以及這台電腦上正在執行的伺服器。",
 win2="在[版本表](VERSIONS.md)中下載 Windows 一欄的檔案，解壓縮到任意資料夾。",
 win3="按兩下 `install_windows.bat`。它會自動找到遊戲資料夾。如果是專用伺服器，請把伺服器資料夾拖到這個檔案上。",
 win4="開啟遊戲並進入你的世界。面板的「{aba_servidor}」頁面應顯示 **{motor}：{ligado}**。",
 win_remover="要移除，請關閉所有程式，然後按兩下 `uninstall_windows.bat`。",
 win_antivirus="`dbghelp.dll` 沒有數位簽章，Windows 或防毒軟體可能會發出警告。請只從表中的連結下載。",
 win_relatorios="我們的安裝套件不會傳送任何內容。StarveJIT 官方套件會在遊戲當機時傳送報告，其中可能包含遊戲記錄和聊天內容。如果不想傳送，請開啟遊戲資料夾中的 `bin64\\StarveJIT\\StarveJITReporter.exe`，點擊 **No**。",
 win_outros="如果你使用其他會在遊戲 `bin64` 資料夾中放置 `.dll` 檔案的程式（例如解鎖幀率的工具），引擎只會啟用腳本部分，以免兩者衝突。仍有幫助，但效果會小一些。",
 lin_quem="適用於 64 位元專用伺服器，系統為 Ubuntu 20.04、Debian 11 或更新版本（glibc 2.29 或更高）。不需要 root 權限，也不會更動遊戲資料夾。",
 lin1="在伺服器終端機中，使用執行遊戲的同一個使用者執行：",
 lin2="用安裝程式最後顯示的指令啟動世界。按 Ctrl+C 會儲存並關閉全部。",
 lin3="如果你已經有啟動伺服器的指令稿，請把 `turbo` 放在其中指令的前面：",
 lin4="進入遊戲。面板的「{aba_servidor}」頁面應把這三項最佳化都顯示為「{ligado}」。",
 lin_partes="如果只想關閉其中一項，請在 `{pasta}/turbo.conf` 中把 1 改為 0，然後重新啟動伺服器。",
 lin_remover="移除：`sh dst-server-turbo-linux/install.sh --uninstall`。之後改回原來的指令即可。",
 lin_alugado="租用的伺服器：只有服務商允許修改啟動指令時才能使用。可以把本頁給他們的客服看。",
 problema_t="如果遇到問題",
 problema1="**仍然顯示「{inativo}」：** 請在表中核對遊戲版本。遊戲更新後，引擎會保持關閉，直到支援該版本的引擎發布。其餘部分照常運作。",
 problema2="**伺服器無法啟動或當機：** 請先移除，看看是否恢復正常。然後[告訴我們發生了什麼]({repo}/issues)，並附上遊戲版本和畫面上顯示的內容。",
 creditos="引擎是 f1sherb0y 開發的 [StarveJIT](https://github.com/f1sherb0y/StarveJIT)，採用 MIT 授權。")


def do_mod(idioma):
    t = (RAIZ / f"scripts/painel_servidor/textos/{idioma}.lua").read_text("utf-8")
    return {k: re.search(rf'^\s*{k} = "([^"]*)"', t, re.M)[1] for k in ("motor", "salvar", "paginas", "ligado", "inativo", "aba_servidor")}


def main():
    for idioma, textos in T.items():
        assert textos.keys() == T["en"].keys(), (idioma, textos.keys() ^ T["en"].keys())
        fixos = dict(do_mod(idioma), repo=REPO, mod=MOD, pasta=PASTA)
        prontos = {k: v.format(**fixos) for k, v in textos.items()}
        outros = " · ".join(f"**{n}**" if c == idioma else f"[{n}]({c}.md)" for c, n in NOMES.items())
        (RAIZ / f"docs/install/{idioma}.md").write_text(MODELO.format(idiomas=outros, **fixos, **prontos), "utf-8", newline="\n")
    print(f"{len(T)} guias")


if __name__ == "__main__":
    main()

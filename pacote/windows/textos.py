"""Os textos das janelas do instalador do Windows. montar.sh os põe em setup.ps1. {0} e {1} são trocados na hora."""
TEXTOS = {
"en": dict(ask="This installs the accelerated engine (StarveJIT) in:\n\n{0}\n\nIt is a free, open source program. It is not affiliated with Klei Entertainment and comes with no warranty: you use it at your own risk. Make a copy of your worlds first.\n\nInstall?",
  running="Close Don't Starve Together and any server on this PC, then try again.", notfound="I could not find the game. Drag the folder of the game or of the server onto install_windows.bat.",
  version="This package does not know your version of the game ({0}). Nothing was installed.\n\nVersions it knows: {1}", done="Done. In the game, the panel's Server page should show the engine as On.",
  removed="Removed. Everything is as it was before.", nothing="It is not installed here.", failed="It did not work, and the game still runs as before.\n\n{0}"),
"pt": dict(ask="Isto instala o motor acelerado (StarveJIT) em:\n\n{0}\n\nÉ um programa gratuito e de código aberto. Não tem ligação com a Klei Entertainment e vem sem garantia: o uso é por sua conta. Faça antes uma cópia dos seus mundos.\n\nInstalar?",
  running="Feche o Don't Starve Together e os servidores abertos neste PC, e tente de novo.", notfound="Não achei o jogo. Arraste a pasta do jogo ou do servidor para cima do install_windows.bat.",
  version="Este pacote não conhece a sua versão do jogo ({0}). Nada foi instalado.\n\nVersões que ele conhece: {1}", done="Pronto. No jogo, a página Servidor do painel deve mostrar o motor como Ligado.",
  removed="Removido. Está tudo como era antes.", nothing="Não está instalado aqui.", failed="Não deu certo, e o jogo continua rodando como antes.\n\n{0}"),
"es": dict(ask="Esto instala el motor acelerado (StarveJIT) en:\n\n{0}\n\nEs un programa gratuito y de código abierto. No tiene relación con Klei Entertainment y no ofrece garantía: lo usas bajo tu responsabilidad. Haz antes una copia de tus mundos.\n\n¿Instalar?",
  running="Cierra Don't Starve Together y los servidores abiertos en este PC, y vuelve a intentarlo.", notfound="No encontré el juego. Arrastra la carpeta del juego o del servidor sobre install_windows.bat.",
  version="Este paquete no conoce tu versión del juego ({0}). No se instaló nada.\n\nVersiones que conoce: {1}", done="Listo. En el juego, la página Servidor del panel debe mostrar el motor como activado.",
  removed="Quitado. Todo está como antes.", nothing="No está instalado aquí.", failed="No funcionó, y el juego sigue como antes.\n\n{0}"),
"fr": dict(ask="Ceci installe le moteur accéléré (StarveJIT) dans :\n\n{0}\n\nC'est un programme gratuit et open source. Il n'a aucun lien avec Klei Entertainment et vient sans garantie : vous l'utilisez à vos risques. Faites d'abord une copie de vos mondes.\n\nInstaller ?",
  running="Fermez Don't Starve Together et les serveurs ouverts sur ce PC, puis réessayez.", notfound="Je n'ai pas trouvé le jeu. Faites glisser le dossier du jeu ou du serveur sur install_windows.bat.",
  version="Ce paquet ne connaît pas votre version du jeu ({0}). Rien n'a été installé.\n\nVersions connues : {1}", done="C'est fait. Dans le jeu, la page Serveur du panneau doit montrer le moteur comme activé.",
  removed="Retiré. Tout est comme avant.", nothing="Ce n'est pas installé ici.", failed="Cela n'a pas marché, et le jeu fonctionne comme avant.\n\n{0}"),
"de": dict(ask="Dies installiert die beschleunigte Engine (StarveJIT) in:\n\n{0}\n\nEs ist ein kostenloses Open-Source-Programm. Es steht in keiner Verbindung zu Klei Entertainment und kommt ohne Garantie: Nutzung auf eigene Gefahr. Mach vorher eine Kopie deiner Welten.\n\nInstallieren?",
  running="Schließe Don't Starve Together und alle Server auf diesem PC und versuche es noch einmal.", notfound="Das Spiel wurde nicht gefunden. Zieh den Ordner des Spiels oder des Servers auf install_windows.bat.",
  version="Dieses Paket kennt deine Spielversion nicht ({0}). Es wurde nichts installiert.\n\nBekannte Versionen: {1}", done="Fertig. Im Spiel sollte die Seite Server im Panel die Engine als eingeschaltet zeigen.",
  removed="Entfernt. Alles ist wie vorher.", nothing="Hier ist es nicht installiert.", failed="Es hat nicht geklappt, und das Spiel läuft wie vorher.\n\n{0}"),
"it": dict(ask="Questo installa il motore accelerato (StarveJIT) in:\n\n{0}\n\nÈ un programma gratuito e open source. Non è legato a Klei Entertainment ed è senza garanzia: lo usi a tuo rischio. Fai prima una copia dei tuoi mondi.\n\nInstallare?",
  running="Chiudi Don't Starve Together e i server aperti su questo PC, poi riprova.", notfound="Non ho trovato il gioco. Trascina la cartella del gioco o del server su install_windows.bat.",
  version="Questo pacchetto non conosce la tua versione del gioco ({0}). Non è stato installato nulla.\n\nVersioni conosciute: {1}", done="Fatto. Nel gioco, la pagina Server del pannello deve mostrare il motore come attivo.",
  removed="Rimosso. Tutto è come prima.", nothing="Qui non è installato.", failed="Non ha funzionato, e il gioco va come prima.\n\n{0}"),
"pl": dict(ask="To zainstaluje przyspieszony silnik (StarveJIT) w:\n\n{0}\n\nTo darmowy program o otwartym kodzie. Nie jest powiązany z Klei Entertainment i nie ma gwarancji: używasz go na własne ryzyko. Najpierw zrób kopię swoich światów.\n\nZainstalować?",
  running="Zamknij Don't Starve Together i serwery na tym komputerze, a potem spróbuj ponownie.", notfound="Nie znaleziono gry. Przeciągnij folder gry lub serwera na install_windows.bat.",
  version="Ten pakiet nie zna twojej wersji gry ({0}). Nic nie zainstalowano.\n\nZnane wersje: {1}", done="Gotowe. W grze strona Serwer w panelu powinna pokazywać włączony silnik.",
  removed="Usunięto. Wszystko jest jak wcześniej.", nothing="Tutaj nie jest zainstalowany.", failed="Nie udało się, a gra działa jak wcześniej.\n\n{0}"),
"ru": dict(ask="Будет установлен ускоренный движок (StarveJIT) в:\n\n{0}\n\nЭто бесплатная программа с открытым кодом. Она не связана с Klei Entertainment и предоставляется без гарантий: вы используете её на свой риск. Сначала сделайте копию своих миров.\n\nУстановить?",
  running="Закройте Don't Starve Together и все серверы на этом компьютере и попробуйте снова.", notfound="Игра не найдена. Перетащите папку игры или сервера на install_windows.bat.",
  version="Этот пакет не знает вашу версию игры ({0}). Ничего не установлено.\n\nИзвестные версии: {1}", done="Готово. В игре на странице «Сервер» в панели движок должен быть включён.",
  removed="Удалено. Всё как раньше.", nothing="Здесь он не установлен.", failed="Не получилось, игра работает как раньше.\n\n{0}"),
"ko": dict(ask="가속 엔진(StarveJIT)을 다음 위치에 설치합니다:\n\n{0}\n\n무료 오픈 소스 프로그램입니다. Klei Entertainment와 관련이 없고 보증이 없으며, 사용에 따른 책임은 본인에게 있습니다. 먼저 세계를 복사해 두세요.\n\n설치할까요?",
  running="Don't Starve Together와 이 PC의 서버를 모두 닫고 다시 시도하세요.", notfound="게임을 찾지 못했습니다. 게임이나 서버 폴더를 install_windows.bat 위로 끌어다 놓으세요.",
  version="이 패키지는 현재 게임 버전({0})을 지원하지 않습니다. 아무것도 설치하지 않았습니다.\n\n지원하는 버전: {1}", done="완료되었습니다. 게임 패널의 서버 페이지에 엔진이 켜짐으로 표시되어야 합니다.",
  removed="제거했습니다. 모두 이전 상태로 돌아왔습니다.", nothing="여기에는 설치되어 있지 않습니다.", failed="설치하지 못했습니다. 게임은 이전처럼 실행됩니다.\n\n{0}"),
"zh": dict(ask="将把加速引擎（StarveJIT）安装到：\n\n{0}\n\n这是一个免费的开源程序，与 Klei Entertainment 无关，不提供任何担保，使用风险自负。请先备份你的世界。\n\n是否安装？",
  running="请关闭饥荒联机版以及这台电脑上的服务器，然后重试。", notfound="没有找到游戏。请把游戏或服务器文件夹拖到 install_windows.bat 上。",
  version="此安装包不支持你的游戏版本（{0}），没有安装任何内容。\n\n支持的版本：{1}", done="完成。在游戏中，面板的“服务器”页面应显示引擎已开启。",
  removed="已移除，一切恢复原样。", nothing="这里没有安装。", failed="未能完成，游戏仍照常运行。\n\n{0}"),
"zht": dict(ask="將把加速引擎（StarveJIT）安裝到：\n\n{0}\n\n這是一個免費的開源程式，與 Klei Entertainment 無關，不提供任何擔保，使用風險自負。請先備份你的世界。\n\n是否安裝？",
  running="請關閉饑荒聯機版以及這台電腦上的伺服器，然後重試。", notfound="找不到遊戲。請把遊戲或伺服器資料夾拖到 install_windows.bat 上。",
  version="此安裝套件不支援你的遊戲版本（{0}），沒有安裝任何內容。\n\n支援的版本：{1}", done="完成。在遊戲中，面板的「伺服器」頁面應顯示引擎已開啟。",
  removed="已移除，一切恢復原樣。", nothing="這裡沒有安裝。", failed="未能完成，遊戲仍照常執行。\n\n{0}"),
}


def escrever(origem, destino):
    for l, t in TEXTOS.items(): assert t.keys() == TEXTOS["en"].keys(), l
    def q(s):  # o PowerShell trata as aspas curvas como aspas
        for c in '`"$\u201c\u201d\u201e': s = s.replace(c, "`" + c)
        return '"' + s.replace("\n", "`n") + '"'
    linhas = "\n".join(f"    {l} = @{{ " + "; ".join(f"{k} = {q(v)}" for k, v in t.items()) + " }" for l, t in TEXTOS.items())
    s = open(origem, encoding="utf-8").read()
    assert s.count("#TEXTS#") == 1
    # BOM e CRLF: sem eles o PowerShell que vem no Windows lê os acentos errado
    with open(destino, "w", encoding="utf-8-sig", newline="\r\n") as f: f.write(s.replace("#TEXTS#", linhas))

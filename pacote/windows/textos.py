"""Os textos das janelas do instalador do Windows, menos o inglês, que está em install.ps1. empacotar.py os põe na cópia do zip.
{0} e {1} são trocados na hora."""
import re
TEXTOS = {
"pt": dict(ask="Isto baixa o motor acelerado (StarveJIT) da página do autor e instala em:\n\n{0}\n\nÉ um programa gratuito e de código aberto. Não tem ligação com a Klei Entertainment e vem sem garantia: o uso é por sua conta. Faça antes uma cópia dos seus mundos.\n\nInstalar?",
  running="Feche o Don't Starve Together e os servidores abertos neste PC, e tente de novo.", notfound="Não achei o jogo. Arraste a pasta do jogo ou do servidor para cima do install_windows.bat.",
  later="Instalado. Mas este motor (StarveJIT {1}) parece ainda não conhecer a sua versão do jogo ({0}). Nesse caso ele fica desligado sozinho e o jogo roda como sempre. Rode este instalador de novo daqui a alguns dias.", done="Pronto. No jogo, a página Servidor do painel deve mostrar o motor como Ligado.",
  removed="Removido. Está tudo como era antes.", nothing="Não está instalado aqui.", failed="Não deu certo, e o jogo continua rodando como antes.\n\n{0}",
  already="As otimizações já estão instaladas em:\n\n{0}", update="Atualizar", remove="Desinstalar", cancel="Cancelar"),
"es": dict(ask="Esto descarga el motor acelerado (StarveJIT) de la página de su autor y lo instala en:\n\n{0}\n\nEs un programa gratuito y de código abierto. No tiene relación con Klei Entertainment y no ofrece garantía: lo usas bajo tu responsabilidad. Haz antes una copia de tus mundos.\n\n¿Instalar?",
  running="Cierra Don't Starve Together y los servidores abiertos en este PC, y vuelve a intentarlo.", notfound="No encontré el juego. Arrastra la carpeta del juego o del servidor sobre install_windows.bat.",
  later="Instalado. Pero parece que este motor (StarveJIT {1}) todavía no conoce tu versión del juego ({0}). En ese caso se queda apagado por sí solo y el juego funciona como siempre. Ejecuta este instalador otra vez dentro de unos días.", done="Listo. En el juego, la página Servidor del panel debe mostrar el motor como activado.",
  removed="Quitado. Todo está como antes.", nothing="No está instalado aquí.", failed="No funcionó, y el juego sigue como antes.\n\n{0}",
  already="Las optimizaciones ya están instaladas en:\n\n{0}", update="Actualizar", remove="Desinstalar", cancel="Cancelar"),
"fr": dict(ask="Ceci télécharge le moteur accéléré (StarveJIT) depuis la page de son auteur et l'installe dans :\n\n{0}\n\nC'est un programme gratuit et open source. Il n'a aucun lien avec Klei Entertainment et vient sans garantie : vous l'utilisez à vos risques. Faites d'abord une copie de vos mondes.\n\nInstaller ?",
  running="Fermez Don't Starve Together et les serveurs ouverts sur ce PC, puis réessayez.", notfound="Je n'ai pas trouvé le jeu. Faites glisser le dossier du jeu ou du serveur sur install_windows.bat.",
  later="Installé. Mais ce moteur (StarveJIT {1}) ne semble pas encore connaître votre version du jeu ({0}). Dans ce cas, il reste désactivé de lui-même et le jeu tourne comme d'habitude. Relancez cet installateur dans quelques jours.", done="C'est fait. Dans le jeu, la page Serveur du panneau doit montrer le moteur comme activé.",
  removed="Retiré. Tout est comme avant.", nothing="Ce n'est pas installé ici.", failed="Cela n'a pas marché, et le jeu fonctionne comme avant.\n\n{0}",
  already="Les optimisations sont déjà installées dans :\n\n{0}", update="Mettre à jour", remove="Désinstaller", cancel="Annuler"),
"de": dict(ask="Dies lädt die beschleunigte Engine (StarveJIT) von der Seite des Autors herunter und installiert sie in:\n\n{0}\n\nEs ist ein kostenloses Open-Source-Programm. Es steht in keiner Verbindung zu Klei Entertainment und kommt ohne Garantie: Nutzung auf eigene Gefahr. Mach vorher eine Kopie deiner Welten.\n\nInstallieren?",
  running="Schließe Don't Starve Together und alle Server auf diesem PC und versuche es noch einmal.", notfound="Das Spiel wurde nicht gefunden. Zieh den Ordner des Spiels oder des Servers auf install_windows.bat.",
  later="Installiert. Diese Engine (StarveJIT {1}) scheint deine Spielversion ({0}) aber noch nicht zu kennen. Dann bleibt sie von selbst aus und das Spiel läuft wie immer. Starte dieses Installationsprogramm in ein paar Tagen noch einmal.", done="Fertig. Im Spiel sollte die Seite Server im Panel die Engine als eingeschaltet zeigen.",
  removed="Entfernt. Alles ist wie vorher.", nothing="Hier ist es nicht installiert.", failed="Es hat nicht geklappt, und das Spiel läuft wie vorher.\n\n{0}",
  already="Die Optimierungen sind bereits installiert in:\n\n{0}", update="Aktualisieren", remove="Deinstallieren", cancel="Abbrechen"),
"it": dict(ask="Questo scarica il motore accelerato (StarveJIT) dalla pagina dell'autore e lo installa in:\n\n{0}\n\nÈ un programma gratuito e open source. Non è legato a Klei Entertainment ed è senza garanzia: lo usi a tuo rischio. Fai prima una copia dei tuoi mondi.\n\nInstallare?",
  running="Chiudi Don't Starve Together e i server aperti su questo PC, poi riprova.", notfound="Non ho trovato il gioco. Trascina la cartella del gioco o del server su install_windows.bat.",
  later="Installato. Ma sembra che questo motore (StarveJIT {1}) non riconosca ancora la tua versione del gioco ({0}). In tal caso resta spento da solo e il gioco funziona come sempre. Esegui di nuovo questo installatore tra qualche giorno.", done="Fatto. Nel gioco, la pagina Server del pannello deve mostrare il motore come attivo.",
  removed="Rimosso. Tutto è come prima.", nothing="Qui non è installato.", failed="Non ha funzionato, e il gioco va come prima.\n\n{0}",
  already="Le ottimizzazioni sono già installate in:\n\n{0}", update="Aggiorna", remove="Disinstalla", cancel="Annulla"),
"pl": dict(ask="To pobierze przyspieszony silnik (StarveJIT) ze strony autora i zainstaluje go w:\n\n{0}\n\nTo darmowy program o otwartym kodzie. Nie jest powiązany z Klei Entertainment i nie ma gwarancji: używasz go na własne ryzyko. Najpierw zrób kopię swoich światów.\n\nZainstalować?",
  running="Zamknij Don't Starve Together i serwery na tym komputerze, a potem spróbuj ponownie.", notfound="Nie znaleziono gry. Przeciągnij folder gry lub serwera na install_windows.bat.",
  later="Zainstalowano. Wygląda jednak na to, że ten silnik (StarveJIT {1}) nie zna jeszcze twojej wersji gry ({0}). W takim razie sam pozostaje wyłączony, a gra działa jak zwykle. Uruchom ten instalator ponownie za kilka dni.", done="Gotowe. W grze strona Serwer w panelu powinna pokazywać włączony silnik.",
  removed="Usunięto. Wszystko jest jak wcześniej.", nothing="Tutaj nie jest zainstalowany.", failed="Nie udało się, a gra działa jak wcześniej.\n\n{0}",
  already="Optymalizacje są już zainstalowane w:\n\n{0}", update="Aktualizuj", remove="Odinstaluj", cancel="Anuluj"),
"ru": dict(ask="Ускоренный движок (StarveJIT) будет скачан со страницы автора и установлен в:\n\n{0}\n\nЭто бесплатная программа с открытым кодом. Она не связана с Klei Entertainment и предоставляется без гарантий: вы используете её на свой риск. Сначала сделайте копию своих миров.\n\nУстановить?",
  running="Закройте Don't Starve Together и все серверы на этом компьютере и попробуйте снова.", notfound="Игра не найдена. Перетащите папку игры или сервера на install_windows.bat.",
  later="Установлено. Но, похоже, этот движок (StarveJIT {1}) ещё не знает вашу версию игры ({0}). Тогда он сам остаётся выключенным, а игра работает как обычно. Запустите этот установщик ещё раз через несколько дней.", done="Готово. В игре на странице «Сервер» в панели движок должен быть включён.",
  removed="Удалено. Всё как раньше.", nothing="Здесь он не установлен.", failed="Не получилось, игра работает как раньше.\n\n{0}",
  already="Оптимизации уже установлены в:\n\n{0}", update="Обновить", remove="Удалить", cancel="Отмена"),
"ko": dict(ask="가속 엔진(StarveJIT)을 제작자의 페이지에서 내려받아 다음 위치에 설치합니다:\n\n{0}\n\n무료 오픈 소스 프로그램입니다. Klei Entertainment와 관련이 없고 보증이 없으며, 사용에 따른 책임은 본인에게 있습니다. 먼저 세계를 복사해 두세요.\n\n설치할까요?",
  running="Don't Starve Together와 이 PC의 서버를 모두 닫고 다시 시도하세요.", notfound="게임을 찾지 못했습니다. 게임이나 서버 폴더를 install_windows.bat 위로 끌어다 놓으세요.",
  later="설치했습니다. 하지만 이 엔진(StarveJIT {1})은 아직 현재 게임 버전({0})을 모르는 것 같습니다. 그런 경우 엔진은 스스로 꺼져 있고 게임은 평소처럼 실행됩니다. 며칠 뒤에 이 설치 프로그램을 다시 실행하세요.", done="완료되었습니다. 게임 패널의 서버 페이지에 엔진이 켜짐으로 표시되어야 합니다.",
  removed="제거했습니다. 모두 이전 상태로 돌아왔습니다.", nothing="여기에는 설치되어 있지 않습니다.", failed="설치하지 못했습니다. 게임은 이전처럼 실행됩니다.\n\n{0}",
  already="최적화가 이미 다음 위치에 설치되어 있습니다:\n\n{0}", update="업데이트", remove="제거", cancel="취소"),
"zh": dict(ask="将从作者的页面下载加速引擎（StarveJIT），并安装到：\n\n{0}\n\n这是一个免费的开源程序，与 Klei Entertainment 无关，不提供任何担保，使用风险自负。请先备份你的世界。\n\n是否安装？",
  running="请关闭饥荒联机版以及这台电脑上的服务器，然后重试。", notfound="没有找到游戏。请把游戏或服务器文件夹拖到 install_windows.bat 上。",
  later="已安装。但此引擎（StarveJIT {1}）似乎还不支持你的游戏版本（{0}）。这种情况下引擎会自动保持关闭，游戏照常运行。请过几天再运行一次此安装程序。", done="完成。在游戏中，面板的“服务器”页面应显示引擎已开启。",
  removed="已移除，一切恢复原样。", nothing="这里没有安装。", failed="未能完成，游戏仍照常运行。\n\n{0}",
  already="优化已安装在：\n\n{0}", update="更新", remove="卸载", cancel="取消"),
"zht": dict(ask="將從作者的頁面下載加速引擎（StarveJIT），並安裝到：\n\n{0}\n\n這是一個免費的開源程式，與 Klei Entertainment 無關，不提供任何擔保，使用風險自負。請先備份你的世界。\n\n是否安裝？",
  running="請關閉饑荒聯機版以及這台電腦上的伺服器，然後重試。", notfound="找不到遊戲。請把遊戲或伺服器資料夾拖到 install_windows.bat 上。",
  later="已安裝。但此引擎（StarveJIT {1}）似乎還不支援你的遊戲版本（{0}）。這種情況下引擎會自動保持關閉，遊戲照常執行。請過幾天再執行一次此安裝程式。", done="完成。在遊戲中，面板的「伺服器」頁面應顯示引擎已開啟。",
  removed="已移除，一切恢復原樣。", nothing="這裡沒有安裝。", failed="未能完成，遊戲仍照常執行。\n\n{0}",
  already="最佳化已安裝於：\n\n{0}", update="更新", remove="解除安裝", cancel="取消"),
}


def escrever(origem, destino):
    s = open(origem, encoding="utf-8").read()
    ingles = re.findall(r'^        (\w+) = "', s[s.index("    en = @{"):s.index("#TEXTS#")], re.M)
    for l, t in TEXTOS.items(): assert sorted(t) == sorted(ingles), l
    def q(s):  # o PowerShell trata as aspas curvas como aspas
        for c in '`"$\u201c\u201d\u201e': s = s.replace(c, "`" + c)
        return '"' + s.replace("\n", "`n") + '"'
    linhas = "\n".join(f"    {l} = @{{ " + "; ".join(f"{k} = {q(v)}" for k, v in t.items()) + " }" for l, t in TEXTOS.items())
    assert s.count("#TEXTS#") == 1
    # BOM e CRLF: sem eles o PowerShell que vem no Windows lê os acentos errado
    with open(destino, "w", encoding="utf-8-sig", newline="\r\n") as f: f.write(s.replace("#TEXTS#", linhas))

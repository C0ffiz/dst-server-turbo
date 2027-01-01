-- nome, descrição, opção 1 e dica, opção 2 e dica, ligado, desligado; atualizações por segundo, dica, não mexer; mod de cliente, dica, sim, não
local TEXTO = {
    en = { "Server Optimizer",
        "Makes the server lighter and puts a meter on the screen, with a menu for each player. Only the server installs it: players get everything automatically when they join.\n\nFor me: server and ping meter, a warning when it is struggling, whether what you drop merges into piles, and lag compensation.\nWorld and Screen: turn off, one by one or with presets, whatever gets in your way: snow, rain, swaying trees, sanity colors, dark nights. Only on your screen.\nMods: turn your own client mods on or off and come back to the same place, without the menu.\nServer: how hard it is working right now.\nFor everyone: only the admin sees it; turns the optimizations on and off live.\n\nHold the icon and drag it to move it. It also opens with /panel in the chat.",
        "Skip repeated work", "Work the game needlessly repeats 30 times per second runs less often, with the same result", "Merge dropped items", "Matching items that fall close together become a single pile", "On", "Off",
        "Updates per second", "How many times per second a world you open on this PC sends news to the players. Smoother movement for everyone, more internet and processor. Applies to every world opened here, until you change it", "Leave as is", "Suggest the client mod", "The panel tells each player about the optional client mod, and how to install it", "Yes", "No" },
    pt = { "Otimizador do Servidor",
        "Deixa o servidor mais leve e põe um medidor na tela, com um menu para cada jogador. Só o servidor instala: quem entra recebe tudo sozinho.\n\nPara mim: medidor do servidor e do ping, aviso quando ele pesar, juntar ou não o que você larga no chão, e a compensação de atraso.\nMundo e Tela: desligue, um por um ou com presets, o que atrapalha: neve, chuva, árvores balançando, cores da sanidade, noite escura. Só na sua tela.\nMods: ligue ou desligue os seus mods de cliente e volte ao mesmo lugar, sem passar pelo menu.\nServidor: quanto ele está trabalhando agora.\nPara todos: só o administrador vê; liga e desliga as otimizações na hora.\n\nSegure o ícone e arraste para mudar de lugar. Também abre com /painel no chat.",
        "Cortar contas repetidas", "Contas que o jogo repete 30 vezes por segundo sem precisar rodam menos vezes, com o mesmo resultado", "Juntar itens do chão", "Itens iguais que caem perto viram uma pilha só", "Ligado", "Desligado",
        "Atualizações por segundo", "Quantas vezes por segundo um mundo aberto neste PC manda novidades aos jogadores. Movimento mais liso para todos, mais internet e processador. Vale para todos os mundos abertos aqui, até você mudar", "Não mexer", "Sugerir o mod de cliente", "O painel conta a cada jogador sobre o mod de cliente, que é opcional, e como instalar", "Sim", "Não" },
    es = { "Optimizador del servidor",
        "Aligera el servidor y pone un medidor en pantalla, con un menú para cada jugador. Solo lo instala el servidor: quien entra lo recibe todo automáticamente.\n\nPara mí: medidor del servidor y del ping, aviso cuando va cargado, juntar o no lo que sueltas y la compensación de retardo.\nMundo y Pantalla: quita, uno por uno o con preajustes, lo que te estorbe: nieve, lluvia, árboles meciéndose, colores de la cordura, noches oscuras. Solo en tu pantalla.\nMods: activa o desactiva tus mods de cliente y vuelve al mismo sitio, sin pasar por el menú.\nServidor: cuánto trabaja ahora mismo.\nPara todos: solo lo ve el administrador; activa y desactiva las optimizaciones al momento.\n\nMantén pulsado el icono y arrástralo para moverlo. También se abre con /panel en el chat.",
        "Menos cálculos repetidos", "Lo que el juego repite 30 veces por segundo sin necesidad se hace menos veces, con el mismo resultado", "Juntar objetos del suelo", "Los objetos iguales que caen cerca forman una sola pila", "Activado", "Desactivado",
        "Actualizaciones por segundo", "Cuántas veces por segundo un mundo abierto en este PC envía novedades a los jugadores. Movimiento más fluido para todos, más internet y procesador. Vale para todos los mundos abiertos aquí, hasta que lo cambies", "No tocar", "Sugerir el mod de cliente", "El panel le cuenta a cada jugador sobre el mod de cliente, que es opcional, y cómo instalarlo", "Sí", "No" },
    fr = { "Optimiseur de serveur",
        "Allège le serveur et affiche un indicateur à l'écran, avec un menu pour chaque joueur. Seul le serveur l'installe : les joueurs reçoivent tout automatiquement en se connectant.\n\nPour moi : charge du serveur et ping, avertissement quand il peine, regrouper ou non ce que vous lâchez, et compensation de décalage.\nMonde et Écran : retirez, un par un ou avec des préréglages, ce qui vous gêne : neige, pluie, arbres qui bougent, couleurs de la folie, nuits noires. Seulement sur votre écran.\nMods : activez ou désactivez vos mods client et revenez au même endroit, sans passer par le menu.\nServeur : sa charge en ce moment.\nPour tous : visible par l'admin seulement ; active et désactive les optimisations en direct.\n\nMaintenez l'icône et faites-la glisser pour la déplacer. S'ouvre aussi avec /panel dans le chat.",
        "Moins de calculs répétés", "Ce que le jeu répète 30 fois par seconde sans raison est fait moins souvent, avec le même résultat", "Regrouper les objets au sol", "Les objets identiques tombés côte à côte forment une seule pile", "Activé", "Désactivé",
        "Mises à jour par seconde", "Combien de fois par seconde un monde ouvert sur ce PC envoie les nouvelles aux joueurs. Mouvements plus fluides pour tous, plus de réseau et de processeur. Vaut pour tous les mondes ouverts ici, jusqu'au prochain changement", "Ne pas toucher", "Suggérer le mod client", "Le panneau parle à chaque joueur du mod client, facultatif, et de son installation", "Oui", "Non" },
    de = { "Server-Optimierer",
        "Entlastet den Server und zeigt eine Anzeige im Spiel, mit einem Menü für jeden Spieler. Nur der Server installiert es: Wer beitritt, bekommt alles automatisch.\n\nFür mich: Serverlast und Ping, Warnung bei hoher Last, ob Abgelegtes gestapelt wird, und Verzögerungskompensierung.\nWelt und Bildschirm: Schalte einzeln oder per Voreinstellung aus, was stört: Schnee, Regen, wiegende Bäume, Wahnsinnsfarben, dunkle Nächte. Nur auf deinem Bildschirm.\nMods: Schalte deine Client-Mods ein oder aus und komm ohne das Menü an dieselbe Stelle zurück.\nServer: wie stark er gerade ausgelastet ist.\nFür alle: nur für den Admin sichtbar; schaltet die Optimierungen im laufenden Spiel ein und aus.\n\nSymbol halten und ziehen, um es zu verschieben. Öffnet sich auch mit /panel im Chat.",
        "Weniger Doppelarbeit", "Was das Spiel unnötig 30-mal pro Sekunde wiederholt, läuft seltener, mit demselben Ergebnis", "Gegenstände am Boden stapeln", "Gleiche Gegenstände, die nah beieinander landen, werden ein Stapel", "An", "Aus",
        "Aktualisierungen pro Sekunde", "Wie oft pro Sekunde eine auf diesem PC geöffnete Welt den Spielern Neues schickt. Flüssigere Bewegung für alle, mehr Internet und Prozessor. Gilt für alle hier geöffneten Welten, bis du es änderst", "Nicht ändern", "Client-Mod vorschlagen", "Das Panel erzählt jedem Spieler vom optionalen Client-Mod und wie man ihn installiert", "Ja", "Nein" },
    it = { "Ottimizzatore del server",
        "Alleggerisce il server e mostra un indicatore a schermo, con un menu per ogni giocatore. Lo installa solo il server: chi entra riceve tutto in automatico.\n\nPer me: carico del server e ping, avviso quando fatica, unire o no ciò che lasci cadere e compensazione del ritardo.\nMondo e Schermo: togli, uno per uno o con i preset, quello che dà fastidio: neve, pioggia, alberi che ondeggiano, colori della follia, notti buie. Solo sul tuo schermo.\nMod: attiva o disattiva le tue mod client e torna nello stesso posto, senza passare dal menu.\nServer: quanto sta lavorando adesso.\nPer tutti: lo vede solo l'amministratore; attiva e disattiva le ottimizzazioni all'istante.\n\nTieni premuta l'icona e trascinala per spostarla. Si apre anche con /panel in chat.",
        "Meno calcoli ripetuti", "Ciò che il gioco ripete 30 volte al secondo senza motivo viene fatto meno spesso, con lo stesso risultato", "Unisci oggetti a terra", "Gli oggetti uguali che cadono vicini diventano una sola pila", "Attivo", "Disattivo",
        "Aggiornamenti al secondo", "Quante volte al secondo un mondo aperto su questo PC invia novità ai giocatori. Movimento più fluido per tutti, più internet e processore. Vale per tutti i mondi aperti qui, finché non lo cambi", "Non toccare", "Suggerisci la mod client", "Il pannello parla a ogni giocatore della mod client, facoltativa, e di come installarla", "Sì", "No" },
    pl = { "Optymalizator serwera",
        "Odciąża serwer i pokazuje miernik na ekranie, z menu dla każdego gracza. Instaluje go tylko serwer: gracze dostają wszystko automatycznie po wejściu.\n\nDla mnie: obciążenie serwera i ping, ostrzeżenie, gdy nie wyrabia, łączenie upuszczonych rzeczy oraz kompensacja lagów.\nŚwiat i Ekran: wyłącz po kolei albo zestawem to, co przeszkadza: śnieg, deszcz, kołyszące się drzewa, kolory szaleństwa, ciemne noce. Tylko na twoim ekranie.\nMody: włącz lub wyłącz swoje mody klienta i wróć w to samo miejsce, bez menu.\nSerwer: jak bardzo jest teraz obciążony.\nDla wszystkich: widzi to tylko administrator; włącza i wyłącza optymalizacje w trakcie gry.\n\nPrzytrzymaj ikonę i przeciągnij, aby ją przenieść. Otwiera się też przez /panel na czacie.",
        "Mniej zbędnych obliczeń", "To, co gra niepotrzebnie powtarza 30 razy na sekundę, działa rzadziej, z tym samym wynikiem", "Łącz leżące przedmioty", "Takie same przedmioty, które spadną blisko siebie, tworzą jeden stos", "Wł.", "Wył.",
        "Aktualizacje na sekundę", "Ile razy na sekundę świat otwarty na tym komputerze wysyła graczom nowości. Płynniejszy ruch dla wszystkich, więcej internetu i procesora. Dotyczy wszystkich światów otwieranych tutaj, aż to zmienisz", "Nie zmieniaj", "Proponuj mod klienta", "Panel mówi każdemu graczowi o opcjonalnym modzie klienta i jak go zainstalować", "Tak", "Nie" },
    ru = { "Оптимизатор сервера",
        "Разгружает сервер и выводит индикатор на экран, с меню для каждого игрока. Устанавливает только сервер: игроки получают всё автоматически при входе.\n\nДля меня: нагрузка сервера и пинг, предупреждение о перегрузке, складывать ли то, что вы бросаете, и компенсация лагов.\nМир и Экран: уберите по одному или набором то, что мешает: снег, дождь, качание деревьев, цвета безумия, тёмные ночи. Только на вашем экране.\nМоды: включайте и выключайте свои клиентские моды и возвращайтесь на то же место без меню.\nСервер: насколько он загружен сейчас.\nДля всех: видит только админ; включает и выключает оптимизации на ходу.\n\nУдерживайте значок и тяните, чтобы переместить. Открывается и командой /panel в чате.",
        "Меньше повторных вычислений", "То, что игра без нужды повторяет 30 раз в секунду, выполняется реже, а результат тот же", "Складывать предметы на земле", "Одинаковые предметы, упавшие рядом, становятся одной стопкой", "Вкл.", "Выкл.",
        "Обновлений в секунду", "Сколько раз в секунду мир, открытый на этом компьютере, отправляет новости игрокам. Движение плавнее для всех, но интернета и процессора нужно больше. Действует на все миры, открытые здесь, пока вы не измените", "Не менять", "Предлагать клиентский мод", "Панель расскажет каждому игроку о необязательном клиентском моде и как его установить", "Да", "Нет" },
    ko = { "서버 최적화",
        "서버를 가볍게 하고 화면에 표시기를 보여 주며, 플레이어마다 메뉴가 있습니다. 서버만 설치하면 됩니다. 접속하는 사람은 모두 자동으로 받습니다.\n\n나에게만: 서버 부하와 핑, 과부하 알림, 버린 것 합치기 여부, 지연 보상.\n세계와 화면: 눈, 비, 흔들리는 나무, 정신력 색상, 어두운 밤 등 방해되는 것을 하나씩 또는 프리셋으로 끕니다. 내 화면에만 적용됩니다.\n모드: 내 클라이언트 모드를 켜고 끈 뒤 메뉴 없이 같은 자리로 돌아옵니다.\n서버: 지금 얼마나 바쁜지.\n모두에게: 관리자만 볼 수 있으며, 최적화를 바로 켜고 끕니다.\n\n아이콘을 누른 채 끌면 옮길 수 있습니다. 채팅에서 /panel로도 열립니다.",
        "반복 작업 줄이기", "게임이 불필요하게 초당 30번 반복하는 작업을 덜 실행합니다. 결과는 같습니다", "떨어진 아이템 합치기", "가까이 떨어진 같은 아이템이 한 더미가 됩니다", "켜짐", "꺼짐",
        "초당 업데이트", "이 PC에서 연 세계가 플레이어에게 초당 몇 번 소식을 보내는지. 모두의 움직임이 더 부드러워지고 인터넷과 CPU를 더 씁니다. 바꿀 때까지 여기서 연 모든 세계에 적용됩니다", "그대로 두기", "클라이언트 모드 추천", "패널이 각 플레이어에게 선택 사항인 클라이언트 모드와 설치 방법을 알려 줍니다", "예", "아니요" },
    zh = { "服务器优化器",
        "减轻服务器负担，并在屏幕上显示指示器，每位玩家都有自己的菜单。只需服务器安装：玩家进入时会自动获得全部内容。\n\n仅自己：服务器负载和延迟、过载提醒、是否合并你丢下的物品，以及延迟补偿。\n世界和屏幕：逐项或用预设关掉妨碍你的东西：雪、雨、摇摆的树木、理智颜色、漆黑的夜晚。只影响你的屏幕。\n模组：开启或关闭你的客户端模组，不经主菜单回到同一位置。\n服务器：当前的繁忙程度。\n所有人：仅管理员可见；可随时开关各项优化。\n\n按住图标并拖动可移动位置。也可在聊天中输入 /panel 打开。",
        "减少重复计算", "游戏每秒不必要地重复 30 次的计算会减少执行次数，结果不变", "合并掉落物品", "掉落在一起的相同物品会合成一堆", "开启", "关闭",
        "每秒更新次数", "在这台电脑上打开的世界每秒向玩家发送多少次更新。所有人的移动更流畅，占用更多网络和处理器。对在此打开的所有世界有效，直到你更改", "不改动", "推荐客户端模组", "面板会向每位玩家介绍可选的客户端模组及其安装方法", "是", "否" },
    zht = { "伺服器最佳化",
        "減輕伺服器負擔，並在螢幕上顯示指示器，每位玩家都有自己的選單。只需伺服器安裝：玩家進入時會自動獲得全部內容。\n\n僅自己：伺服器負載和延遲、過載提醒、是否合併你丟下的物品，以及延遲補償。\n世界和螢幕：逐項或用預設組合關掉妨礙你的東西：雪、雨、搖擺的樹木、理智顏色、漆黑的夜晚。只影響你的螢幕。\n模組：開啟或關閉你的客戶端模組，不經主選單回到同一位置。\n伺服器：目前的繁忙程度。\n所有人：僅管理員可見；可隨時開關各項最佳化。\n\n按住圖示並拖曳可移動位置。也可在聊天中輸入 /panel 開啟。",
        "減少重複計算", "遊戲每秒不必要地重複 30 次的計算會減少執行次數，結果不變", "合併掉落物品", "掉落在一起的相同物品會合成一堆", "開啟", "關閉",
        "每秒更新次數", "在這台電腦上開啟的世界每秒向玩家傳送多少次更新。所有人的移動更流暢，占用更多網路和處理器。對在此開啟的所有世界有效，直到你變更", "不變更", "推薦客戶端模組", "面板會向每位玩家介紹可選的客戶端模組及其安裝方法", "是", "否" },
}
local APELIDOS = { br = "pt", mex = "es", zhr = "zh", cn = "zh", chs = "zh", tw = "zht", cht = "zht" }
local L = locale ~= nil and (TEXTO[locale] or TEXTO[APELIDOS[locale]]) or TEXTO.en

name = L[1]
description = L[2]
author = "C0FFiz"
version = "1.5.3"

api_version = 10
dst_compatible = true

-- Mod de servidor. Pela Oficina, o jogo entrega a tela a quem entra, como em qualquer mod de servidor com tela.
client_only_mod = false
all_clients_require_mod = true

-- Fora da Oficina o jogo não tem de onde baixar e barraria todo mundo. Nesta pasta só a parte do servidor trabalha.
if folder_name == "otimizador-servidor" then
    all_clients_require_mod = false
end

icon_atlas = "modicon.xml"
icon = "modicon.tex"
server_filter_tags = {}

-- O que começa ligado. No servidor do autor quem decide é o painel do site (data/otimizador/ligadas.lua).
local LIGA = { { description = L[7], data = true }, { description = L[8], data = false } }
configuration_options = {
    { name = "LEVE", label = L[3], hover = L[4], options = LIGA, default = true },
    { name = "JUNTAR", label = L[5], hover = L[6], options = LIGA, default = false },
    { name = "REDE", label = L[9], hover = L[10], options = { { description = L[11], data = 0 }, { description = "15", data = 15 }, { description = "30", data = 30 },
        { description = "60", data = 60 } }, default = 0 }, -- ver modservercreationmain.lua
    { name = "CLIENTE", label = L[12], hover = L[13], options = { { description = L[14], data = true }, { description = L[15], data = false } }, default = true },
}

# Jak włączyć dodatkowe optymalizacje

[English](en.md) · [Português](pt.md) · [Español](es.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · **Polski** · [Русский](ru.md) · [한국어](ko.md) · [简体中文](zh.md) · [繁體中文](zht.md)

Mod [Optymalizator serwera](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545) już sam odciąża serwer. Optymalizacje z tej strony są w osobnym programie, którego mod nie może zainstalować.

**Instaluje go tylko ten, kto hostuje serwer lub świat.** Kto tylko dołącza do gry, nie musi nic robić.

| Co włącza | Co się zmienia | Windows | Linux |
| --- | --- | --- | --- |
| **Szybszy silnik** | Gra liczy szybciej: dużo stworzeń, mody i duże walki mniej obciążają serwer. | tak | tak |
| **Zapis bez zacięć** | Świat zapisuje się bez zatrzymywania gry. | nie | tak |
| **Duże strony pamięci** | Procesor traci mniej czasu na obsługę pamięci. | nie | tak |

Silnik to oficjalny [StarveJIT](https://github.com/f1sherb0y/StarveJIT) autorstwa f1sherb0y, na licencji MIT. Instalator pobiera go ze strony autora i pomija program, który wysyła mu raporty o awariach: nic nie jest wysyłane.

> Darmowy program o otwartym kodzie, niezwiązany z Klei Entertainment i **bez gwarancji**: używasz go na własne ryzyko. Zanim zaczniesz, zrób kopię folderu ze swoimi światami.

<a name="windows"></a>
## Windows

1. Zamknij grę i serwery działające na tym komputerze.
2. Pobierz [dst-server-turbo-windows-x64.zip](https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-windows-x64.zip) i rozpakuj go do dowolnego folderu.
3. Kliknij dwukrotnie `install_windows.bat`. Sam znajdzie folder gry. Dla serwera dedykowanego przeciągnij folder serwera na ten plik.
4. Otwórz grę i wejdź do swojego świata. W panelu strona **Serwer** powinna pokazywać **Szybszy silnik: Wł.**.

Aby usunąć, zamknij wszystko i kliknij dwukrotnie `uninstall_windows.bat`.

- Windows lub antywirus może zgłosić plik `dbghelp.dll`, bo nie ma on podpisu cyfrowego. Pobieraj go tylko z linku na tej stronie.
- Jeśli używasz innego programu, który umieszcza pliki `.dll` w folderze `bin64` gry, na przykład do odblokowania FPS, silnik włącza tylko część dla skryptów, żeby programy się nie gryzły. Nadal pomaga, ale mniej.

<a name="linux"></a>
## Linux

Dla 64-bitowych serwerów dedykowanych na Ubuntu 20.04, Debianie 11 lub nowszych (glibc 2.29 lub nowsza). Nie wymaga roota i nie zmienia folderu gry.

1. W terminalu serwera, jako ten sam użytkownik, który uruchamia grę:

   ```sh
   curl -LO https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-linux-x64.tar.gz
   tar -xzf dst-server-turbo-linux-x64.tar.gz
   sh dst-server-turbo-linux/install.sh
   ```

2. Uruchom świat poleceniem, które instalator pokaże na końcu. Ctrl+C zapisuje i zamyka wszystko.

   ```sh
   ~/.local/share/dst-server-turbo/start.sh Cluster_1
   ```

3. Jeśli masz już skrypt uruchamiający serwer, wstaw `turbo` przed poleceniem, które w nim jest:

   ```sh
   ~/.local/share/dst-server-turbo/turbo ./dontstarve_dedicated_server_nullrenderer_x64 -cluster Cluster_1 -shard Master
   ```

4. Wejdź do gry. W panelu strona **Serwer** powinna pokazywać trzy optymalizacje jako **Wł.**.

- Aby wyłączyć tylko jedną część, zmień 1 na 0 w `~/.local/share/dst-server-turbo/turbo.conf` i uruchom serwer ponownie.
- Aby usunąć: `sh dst-server-turbo-linux/install.sh --uninstall`. Potem wróć do starego polecenia.
- Wynajęty serwer: zadziała tylko wtedy, gdy firma pozwala zmienić polecenie uruchamiające serwer. Pokaż tę stronę jej pomocy technicznej.

## Gdy gra zostanie zaktualizowana

Silnik włącza się tylko w wersjach gry, które zna. Po aktualizacji sam pozostaje wyłączony, a gra działa jak zwykle, dopóki autor nie wyda nowej wersji, co może potrwać kilka dni. Wtedy wystarczy ponownie uruchomić instalator: zawsze pobiera najnowszą. Znane mu wersje są na [stronie autora](https://github.com/f1sherb0y/StarveJIT/releases).

## Jeśli coś nie działa

- **Nadal „Nieaktywne”:** być może gra została niedawno zaktualizowana. Uruchom instalator ponownie, a jeśli nic się nie zmieni, spróbuj jeszcze raz za kilka dni. Reszta działa dalej.
- **Serwer się nie uruchamia albo się wyłącza:** usuń program i sprawdź, czy to pomogło. Potem [opisz, co się stało](https://github.com/C0ffiz/dst-server-turbo/issues), podając wersję gry i to, co pojawiło się na ekranie.

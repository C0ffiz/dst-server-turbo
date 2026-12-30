# Come attivare le ottimizzazioni extra

[English](en.md) · [Português](pt.md) · [Español](es.md) · [Français](fr.md) · [Deutsch](de.md) · **Italiano** · [Polski](pl.md) · [Русский](ru.md) · [한국어](ko.md) · [简体中文](zh.md) · [繁體中文](zht.md)

La mod [Ottimizzatore del server](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545) alleggerisce già il server da sola. Le ottimizzazioni di questa pagina stanno in un programma a parte, che una mod non può installare.

**Lo installa solo chi ospita il server o il mondo.** Chi entra soltanto per giocare non deve fare nulla.

| Cosa attiva | Cosa cambia | Windows | Linux |
| --- | --- | --- | --- |
| **Motore accelerato** | Il gioco fa i calcoli più in fretta: tante creature, mod e grandi combattimenti pesano meno. | sì | sì |
| **Salva senza blocchi** | Il mondo viene salvato senza fermare la partita. | no | sì |
| **Pagine grandi** | Il processore perde meno tempo con la memoria. | no | sì |

> Programma gratuito e open source, non legato a Klei Entertainment e **senza garanzia**: lo usi a tuo rischio. Prima di iniziare, fai una copia della cartella dei tuoi mondi.

## Prima di tutto: controlla la versione del gioco

Il numero è nell'angolo in basso della schermata iniziale (per esempio, 770015). La [tabella delle versioni](VERSIONS.md) dice quale file va bene. Se il tuo numero non c'è, il motore accelerato non si attiva e il gioco funziona come sempre: aspetta una nuova versione.

<a name="windows"></a>
## Windows

1. Chiudi il gioco e i server aperti su questo PC.
2. Nella [tabella delle versioni](VERSIONS.md), scarica il file della colonna Windows ed estrailo in una cartella qualsiasi.
3. Fai doppio clic su `install_windows.bat`. Trova da solo la cartella del gioco. Per un server dedicato, trascina la cartella del server su quel file.
4. Apri il gioco ed entra nel tuo mondo. Nel pannello, la pagina **Server** deve mostrare **Motore accelerato: Attivo**.

Per rimuoverlo, chiudi tutto e fai doppio clic su `uninstall_windows.bat`.

- Windows o l'antivirus può insospettirsi per il file `dbghelp.dll`, perché non ha una firma digitale. Scaricalo solo dai link della tabella.
- Se usi un altro programma che mette file `.dll` nella cartella `bin64` del gioco, come uno sblocca-FPS, il motore attiva solo la parte degli script, per evitare conflitti. Aiuta ancora, ma meno.
- Il nostro pacchetto non invia nulla. Il pacchetto ufficiale di StarveJIT invia segnalazioni quando il gioco va in crash, e possono contenere il registro e la chat della partita. Per non inviarle, apri `bin64\StarveJIT\StarveJITReporter.exe` nella cartella del gioco e clicca su **No**.

<a name="linux"></a>
## Linux

Per server dedicati a 64 bit, su Ubuntu 20.04, Debian 11 o sistemi più recenti (glibc 2.29 o più recente). Non serve root e la cartella del gioco non viene toccata.

1. Nel terminale del server, con lo stesso utente che esegue il gioco:

   ```sh
   curl -LO https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-linux-x64.tar.gz
   tar -xzf dst-server-turbo-linux-x64.tar.gz
   sh dst-server-turbo-linux/install.sh
   ```

2. Avvia il mondo con il comando che l'installatore mostra alla fine. Ctrl+C salva e chiude tutto.

   ```sh
   ~/.local/share/dst-server-turbo/start.sh Cluster_1
   ```

3. Se hai già uno script che avvia il server, metti `turbo` davanti al comando che contiene:

   ```sh
   ~/.local/share/dst-server-turbo/turbo ./dontstarve_dedicated_server_nullrenderer_x64 -cluster Cluster_1 -shard Master
   ```

4. Entra nel gioco. Nel pannello, la pagina **Server** deve mostrare le tre ottimizzazioni come **Attivo**.

- Per disattivare solo una parte, cambia 1 in 0 in `~/.local/share/dst-server-turbo/turbo.conf` e riavvia il server.
- Per rimuoverlo: `sh dst-server-turbo-linux/install.sh --uninstall`. Poi torna a usare il vecchio comando.
- Server a noleggio: funziona solo se l'azienda permette di cambiare il comando che avvia il server. Mostra questa pagina alla loro assistenza.

## Se qualcosa va storto

- **Resta "Inattivo":** controlla la versione del gioco nella tabella. Dopo un aggiornamento del gioco, il motore resta spento finché non esce una versione che lo riconosce. Il resto continua a funzionare.
- **Il server non parte o va in crash:** rimuovilo e vedi se si risolve. Poi [raccontaci cos'è successo](https://github.com/C0ffiz/dst-server-turbo/issues), con la versione del gioco e quello che è apparso sullo schermo.

Il motore è [StarveJIT](https://github.com/f1sherb0y/StarveJIT), di f1sherb0y, con licenza MIT.

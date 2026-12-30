# Comment activer les optimisations supplémentaires

[English](en.md) · [Português](pt.md) · [Español](es.md) · **Français** · [Deutsch](de.md) · [Italiano](it.md) · [Polski](pl.md) · [Русский](ru.md) · [한국어](ko.md) · [简体中文](zh.md) · [繁體中文](zht.md)

Le mod [Optimiseur du serveur](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545) allège déjà le serveur à lui seul. Les optimisations de cette page viennent d'un programme séparé, qu'un mod ne peut pas installer.

**Seule la personne qui héberge le serveur ou le monde l'installe.** Ceux qui rejoignent simplement la partie n'ont rien à faire.

| Ce que ça active | Ce qui change | Windows | Linux |
| --- | --- | --- | --- |
| **Moteur accéléré** | Le jeu calcule plus vite : beaucoup de créatures, de mods et les gros combats pèsent moins. | oui | oui |
| **Sauvegarde fluide** | Le monde est sauvegardé sans arrêter la partie. | non | oui |
| **Grandes pages** | Le processeur perd moins de temps avec la mémoire. | non | oui |

> Programme gratuit et open source, sans lien avec Klei Entertainment et **sans garantie** : vous l'utilisez à vos risques. Avant de commencer, faites une copie du dossier de vos mondes.

## D'abord : vérifiez la version de votre jeu

Le numéro est affiché dans le coin inférieur de l'écran d'accueil (par exemple, 770015). Le [tableau des versions](VERSIONS.md) indique quel fichier lui convient. Si votre numéro n'y est pas, le moteur accéléré ne s'active pas et le jeu tourne comme d'habitude : attendez une nouvelle version.

<a name="windows"></a>
## Windows

1. Fermez le jeu et les serveurs ouverts sur ce PC.
2. Dans le [tableau des versions](VERSIONS.md), téléchargez le fichier de la colonne Windows et extrayez-le dans un dossier quelconque.
3. Double-cliquez sur `install_windows.bat`. Il trouve tout seul le dossier du jeu. Pour un serveur dédié, faites glisser le dossier du serveur sur ce fichier.
4. Ouvrez le jeu et entrez dans votre monde. Dans le panneau, la page **Serveur** doit afficher **Moteur accéléré : Activé**.

Pour le retirer, fermez tout et double-cliquez sur `uninstall_windows.bat`.

- Windows ou l'antivirus peut se méfier du fichier `dbghelp.dll`, car il n'a pas de signature numérique. Téléchargez-le uniquement depuis les liens du tableau.
- Si vous utilisez un autre programme qui place des fichiers `.dll` dans le dossier `bin64` du jeu, comme un débloqueur de FPS, le moteur n'active que la partie des scripts, pour éviter un conflit. Cela aide encore, mais moins.
- Notre paquet n'envoie rien. Le paquet officiel de StarveJIT envoie des rapports quand le jeu plante, et ils peuvent contenir le journal et la discussion de la partie. Pour ne rien envoyer, ouvrez `bin64\StarveJIT\StarveJITReporter.exe` dans le dossier du jeu et cliquez sur **No**.

<a name="linux"></a>
## Linux

Pour les serveurs dédiés 64 bits, sous Ubuntu 20.04, Debian 11 ou plus récent (glibc 2.29 ou plus récente). Pas besoin de root, et le dossier du jeu n'est pas modifié.

1. Dans le terminal du serveur, avec l'utilisateur qui lance le jeu :

   ```sh
   curl -LO https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-linux-x64.tar.gz
   tar -xzf dst-server-turbo-linux-x64.tar.gz
   sh dst-server-turbo-linux/install.sh
   ```

2. Lancez le monde avec la commande que l'installateur affiche à la fin. Ctrl+C sauvegarde et ferme tout.

   ```sh
   ~/.local/share/dst-server-turbo/start.sh Cluster_1
   ```

3. Si vous avez déjà un script qui lance le serveur, mettez `turbo` devant la commande qu'il contient :

   ```sh
   ~/.local/share/dst-server-turbo/turbo ./dontstarve_dedicated_server_nullrenderer_x64 -cluster Cluster_1 -shard Master
   ```

4. Entrez dans le jeu. Dans le panneau, la page **Serveur** doit afficher les trois optimisations comme **Activé**.

- Pour désactiver une seule partie, remplacez 1 par 0 dans `~/.local/share/dst-server-turbo/turbo.conf` et redémarrez le serveur.
- Pour le retirer : `sh dst-server-turbo-linux/install.sh --uninstall`. Reprenez ensuite votre ancienne commande.
- Serveur loué : cela ne marche que si l'entreprise permet de changer la commande qui lance le serveur. Montrez cette page à son support.

## Si quelque chose ne va pas

- **Toujours « Inactif » :** vérifiez la version du jeu dans le tableau. Après une mise à jour du jeu, le moteur reste désactivé jusqu'à la sortie d'une version qui la connaît. Le reste continue de fonctionner.
- **Le serveur ne démarre pas ou plante :** retirez-le et voyez si cela règle le problème. Ensuite, [dites-nous ce qui s'est passé](https://github.com/C0ffiz/dst-server-turbo/issues), avec la version du jeu et ce qui s'est affiché à l'écran.

Le moteur est [StarveJIT](https://github.com/f1sherb0y/StarveJIT), de f1sherb0y, sous licence MIT.

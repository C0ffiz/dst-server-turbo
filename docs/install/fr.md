# Comment activer les optimisations supplémentaires

[English](en.md) · [Português](pt.md) · [Español](es.md) · **Français** · [Deutsch](de.md) · [Italiano](it.md) · [Polski](pl.md) · [Русский](ru.md) · [한국어](ko.md) · [简体中文](zh.md) · [繁體中文](zht.md)

Le mod [Optimiseur du serveur](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545) allège déjà le serveur à lui seul. Les optimisations de cette page viennent d'un programme séparé, qu'un mod ne peut pas installer.

**Seule la personne qui héberge le serveur ou le monde l'installe.** Ceux qui rejoignent simplement la partie n'ont rien à faire.

| Ce que ça active | Ce qui change | Windows | Linux |
| --- | --- | --- | --- |
| **Moteur accéléré** | Le jeu calcule plus vite : beaucoup de créatures, de mods et les gros combats pèsent moins. | oui | oui |
| **Sauvegarde fluide** | Le monde est sauvegardé sans arrêter la partie. | non | oui |
| **Grandes pages** | Le processeur perd moins de temps avec la mémoire. | non | oui |

Le moteur est le [StarveJIT](https://github.com/f1sherb0y/StarveJIT) officiel, de f1sherb0y, sous licence MIT. L'installateur le télécharge depuis la page de l'auteur et laisse de côté le programme qui lui envoie des rapports de plantage : rien n'est envoyé.

> Programme gratuit et open source, sans lien avec Klei Entertainment et **sans garantie** : vous l'utilisez à vos risques. Avant de commencer, faites une copie du dossier de vos mondes.

<a name="windows"></a>
## Windows

1. Fermez le jeu et les serveurs ouverts sur ce PC.
2. Téléchargez [dst-server-turbo-windows-x64.zip](https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-windows-x64.zip) et extrayez-le dans un dossier quelconque.
3. Double-cliquez sur `install_windows.bat`. Il trouve tout seul le dossier du jeu. Pour un serveur dédié, faites glisser le dossier du serveur sur ce fichier.
4. Ouvrez le jeu et entrez dans votre monde. Dans le panneau, la page **Serveur** doit afficher **Moteur accéléré : Activé**.

Pour le retirer, fermez tout et double-cliquez sur `uninstall_windows.bat`.

- Windows ou l'antivirus peut se méfier du fichier `dbghelp.dll`, car il n'a pas de signature numérique. Téléchargez-le uniquement depuis le lien de cette page.
- Si vous utilisez un autre programme qui place des fichiers `.dll` dans le dossier `bin64` du jeu, comme un débloqueur de FPS, le moteur n'active que la partie des scripts, pour éviter un conflit. Cela aide encore, mais moins.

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

## Quand le jeu est mis à jour

Le moteur ne s'active que dans les versions du jeu qu'il connaît. Après une mise à jour, il reste désactivé de lui-même et le jeu tourne comme d'habitude, jusqu'à ce que l'auteur publie une nouvelle version, ce qui peut prendre quelques jours. Il suffit alors de relancer l'installateur : il télécharge toujours la plus récente. Les versions qu'il connaît sont sur la [page de l'auteur](https://github.com/f1sherb0y/StarveJIT/releases).

## Si quelque chose ne va pas

- **Toujours « Inactif » :** le jeu a peut-être été mis à jour récemment. Relancez l'installateur et, si rien ne change, réessayez dans quelques jours. Le reste continue de fonctionner.
- **Le serveur ne démarre pas ou plante :** retirez-le et voyez si cela règle le problème. Ensuite, [dites-nous ce qui s'est passé](https://github.com/C0ffiz/dst-server-turbo/issues), avec la version du jeu et ce qui s'est affiché à l'écran.

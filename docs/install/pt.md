# Como ativar as otimizações extras

[English](en.md) · **Português** · [Español](es.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Polski](pl.md) · [Русский](ru.md) · [한국어](ko.md) · [简体中文](zh.md) · [繁體中文](zht.md)

O mod [Otimizador do Servidor](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545) já deixa o servidor mais leve sozinho. As otimizações desta página vêm num programa à parte, que um mod não pode instalar.

**Só quem hospeda o servidor ou o mundo instala.** Quem entra para jogar não precisa fazer nada.

| O que ativa | O que muda | Windows | Linux |
| --- | --- | --- | --- |
| **Motor acelerado** | O jogo faz as contas mais rápido: muitos bichos, mods e brigas grandes pesam menos. | sim | sim |
| **Salvar sem travar** | O mundo é salvo sem parar a partida. | não | sim |
| **Páginas grandes** | O processador perde menos tempo com a memória. | não | sim |

> Programa gratuito e de código aberto, sem ligação com a Klei Entertainment e **sem garantia**: o uso é por sua conta. Antes de começar, faça uma cópia da pasta dos seus mundos.

## Primeiro: veja a versão do seu jogo

O número aparece no canto de baixo da tela inicial (por exemplo, 770015). A [tabela de versões](VERSIONS.md) diz qual arquivo serve para ele. Se o seu número não estiver lá, o motor acelerado não liga e o jogo roda como sempre: espere uma versão nova.

<a name="windows"></a>
## Windows

1. Feche o jogo e os servidores abertos neste PC.
2. Na [tabela de versões](VERSIONS.md), baixe o arquivo da coluna Windows e extraia numa pasta qualquer.
3. Dê dois cliques em `install_windows.bat`. Ele acha a pasta do jogo sozinho. Para um servidor dedicado, arraste a pasta do servidor para cima desse arquivo.
4. Abra o jogo e entre no seu mundo. No painel, a página **Servidor** deve mostrar **Motor acelerado: Ligado**.

Para remover, feche tudo e dê dois cliques em `uninstall_windows.bat`.

- O Windows ou o antivírus pode estranhar o arquivo `dbghelp.dll`, porque ele não tem assinatura digital. Baixe só pelos links da tabela.
- Se você usa outro programa que põe arquivos `.dll` na pasta `bin64` do jogo, como um desbloqueador de FPS, o motor liga só a parte dos scripts, para os dois não brigarem. Ainda ajuda, mas menos.
- O nosso pacote não envia nada. O pacote oficial do StarveJIT envia relatórios quando o jogo cai, e eles podem levar o registro e a conversa da partida. Para não enviar, abra `bin64\StarveJIT\StarveJITReporter.exe` na pasta do jogo e clique em **No**.

<a name="linux"></a>
## Linux

Para servidores dedicados de 64 bits, no Ubuntu 20.04, no Debian 11 ou em sistemas mais novos (glibc 2.29 ou mais nova). Não precisa de root e não mexe na pasta do jogo.

1. No terminal do servidor, com o mesmo usuário que roda o jogo:

   ```sh
   curl -LO https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-linux-x64.tar.gz
   tar -xzf dst-server-turbo-linux-x64.tar.gz
   sh dst-server-turbo-linux/install.sh
   ```

2. Ligue o mundo com o comando que o instalador mostrar no fim. Ctrl+C salva e fecha tudo.

   ```sh
   ~/.local/share/dst-server-turbo/start.sh Cluster_1
   ```

3. Se você já tem um script que liga o servidor, ponha o `turbo` na frente do comando que está nele:

   ```sh
   ~/.local/share/dst-server-turbo/turbo ./dontstarve_dedicated_server_nullrenderer_x64 -cluster Cluster_1 -shard Master
   ```

4. Entre no jogo. No painel, a página **Servidor** deve mostrar as três otimizações como **Ligado**.

- Para desligar só uma parte, troque 1 por 0 em `~/.local/share/dst-server-turbo/turbo.conf` e reinicie o servidor.
- Para remover: `sh dst-server-turbo-linux/install.sh --uninstall`. Depois, volte a usar o comando antigo.
- Servidor alugado: só dá para usar se a empresa deixar trocar o comando que liga o servidor. Mostre esta página ao suporte dela.

## Se algo não der certo

- **Continua "Inativo":** confira a versão do jogo na tabela. Depois de uma atualização do jogo, o motor fica desligado até sair uma versão que a conheça. O resto continua funcionando.
- **O servidor não liga ou cai:** remova e veja se resolve. Depois, [conte o que houve](https://github.com/C0ffiz/dst-server-turbo/issues), com a versão do jogo e o que apareceu na tela.

O motor é o [StarveJIT](https://github.com/f1sherb0y/StarveJIT), de f1sherb0y, com licença MIT.

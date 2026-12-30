# Otimizador do Servidor (DST Server Turbo)

[English](README.md)

O mod único do servidor de *Don't Starve Together*. Junta as otimizações, o medidor na tela e o menu de cada jogador.
**Só o servidor instala.** Nenhum jogador precisa procurar, ligar ou configurar mod.

- **Otimizações**: contas repetidas, juntar itens no chão e salvar sem travar.
- **Para mim**: medidor na tela, aviso quando o servidor pesar, juntar ou não o que o jogador larga, compensação de atraso e
  tamanho do ícone. Fica no PC de cada um e vai ao servidor sempre que ele entra.
- **Mundo** e **Tela**: 28 coisas que cada jogador desliga ou muda, só na tela dele: neve, chuva, árvores balançando, cores da
  sanidade, molduras, o quanto a noite parece clara, o giro da câmera. Uma por uma ou com quatro presets.
- **Mods**: os mods de cliente do próprio jogador, para ligar e desligar no meio da partida. "Reconectar e aplicar" sai e volta ao mesmo
  lugar já com a troca, sem passar pelo menu; a senha é pedida na janela do jogo e nunca é guardada.
- **Servidor**: carga, tempo por ciclo, velocidade do jogo, memória, ping, FPS e o que está ligado.
- **Para todos**: só o administrador. Liga e desliga na hora, na superfície e nas cavernas, até o servidor reiniciar.

Não muda o limite de FPS de ninguém: isso é do PC de cada um, fora do alcance de um mod de servidor. Girar a vista é o que mais derruba o
FPS, e a opção "Giro da câmera" ajuda aí.

## De onde ele roda

| Lugar | O que funciona |
| --- | --- |
| Oficina da Steam, item 3866275545 | tudo. Quem entra recebe a tela sozinho, como nos outros mods de servidor |
| `mods/otimizador-servidor` | tudo do lado do servidor, sem o ícone: o jogo só entrega telas de mods da Oficina |

Os arquivos são os mesmos: o `modinfo.lua` decide pelo nome da pasta.

Num servidor qualquer, "Cortar contas repetidas" começa ligado e "Juntar itens do chão" começa desligado; os dois mudam nas opções do mod.
O medidor funciona em qualquer servidor, Windows ou Linux (`partes/medidor.lua`). O "salvar sem travar" e a memória no medidor precisam da parte em
`servidor/`, que só existe para servidor dedicado no Linux de 64 bits; sem ela, o menu nem mostra essas linhas.

## Onde mexer

| Arquivo | O que tem |
| --- | --- |
| `modmain.lua` | liga as partes ao jogo; a tabela `OTIMIZADOR` (`estado`, `ligar`, `medida`, `info`) |
| `partes/` | `turbo.lua`, `itens.lua` e `salvar.lua`, as otimizações; `medidor.lua`, a carga medida só com os scripts |
| `scripts/painel_servidor/servidor.lua` | escolhas de cada um, medidas, pedidos do administrador |
| `scripts/painel_servidor/cliente.lua` | opções do jogador, conversa com o servidor, avisos |
| `scripts/painel_servidor/graficos.lua` | os gráficos de cada jogador: o que cada opção muda no jogo, e os presets |
| `scripts/painel_servidor/mods.lua`, `reconectar.lua` | a lista de mods de cliente, e sair e voltar ao servidor sem o menu |
| `scripts/painel_servidor/icone.lua`, `tela.lua` | o ícone com o medidor, e o menu |
| `scripts/painel_servidor/textos/` | um arquivo por idioma, os 11 do jogo. O que faltar aparece em inglês |
| `servidor/` | `otimizador.py` liga o jogo com as otimizações; `nativo.c` mede e copia o processo para salvar; `testes/` |
| `scripts/painel_servidor/proteger.lua` | um erro nosso vira uma linha no registro, em vez de fechar o jogo |
| `arte/` | `desenhar.py` faz os PNG; `converter.mjs` faz os `.tex` |

Regras do jogo, medidas aqui:
- `Widget:GetWorldScale` está no código do jogo, mas o programa não o tem: chamar derruba a partida. A bancada do Workshop Weaver o
  inventa. Função nova do jogo: procure o nome dentro do `dontstarve_steam_x64.exe` antes de usar.
- O valor `false` se perde nos recados entre servidor e jogadores (chega `nil`): sim e não viajam como 1 e 0.
- O programa do jogo guarda as funções principais (`Update`) ao ligar: trocá-las depois não faz efeito. As que elas chamam pelo nome, sim.
- O jogo aberto não vê arquivo novo na pasta de um mod da Oficina até a Steam entregar o mod de novo. Numa atualização normal isso acontece
  sozinho (visto na 1.2.0); trocando os arquivos à mão, não.
- As cavernas têm uma senha interna: só se entra nelas pela superfície.
- Um mod só lê arquivos de mods ligados. Por isso a lista do que fica ligado está em `data/otimizador/ligadas.lua`.

- Os gráficos não gravam nada nas opções do jogo: o que o jogo pede passa por um filtro, e ao sair do servidor tudo volta. Só as texturas
  pequenas são a opção do próprio jogo, e por isso ficam fora dos presets.
- O programa do jogo não oferece aos scripts nenhum controle do limite de FPS.
- Medido no jogo do dono, com 460 coisas na tela, girando sem parar: 61 FPS no giro normal, 93 no rápido e 105 no direto. Esconder
  todos os bichos e árvores, a interface, a neve ou os efeitos quase não muda esse número; todo o resto do Mínimo junto dá 4 FPS.
- `HandleAllSnowSymbols` e `HideAnimOnEntitiesWithTag` não fazem efeito no programa do jogador: a neve sai de cada coisa, uma por uma.
- Uma animação pausada continua pausada quando o servidor manda outra: é preciso soltar, ou a árvore é cortada sem se mexer.

## Testar

As telas, contra os scripts do jogo: na pasta do Workshop Weaver, `python tests/game/run.py --mod <cópia>`; `idioma --lang ru` confere se
tudo cabe num idioma. A bancada abre só o menu principal, que não carrega mods de servidor: na cópia, troque `client_only_mod` para `true`.

O servidor de verdade, isolado: `servidor/testes/painel.sh`, com `painel_prova.lua`, `painel_largar.lua` (49 s), `painel_pausa.lua` e
`painel_graficos.lua`, que confere se as funções do programa usadas nos gráficos existem de verdade. Com
`OFICINA=999999999`, prova o mod no lugar de onde a Steam o poria.

## Publicar

Com a Steam aberta na conta do autor: `python oficina/publicar.py` mostra o que vai; com `--enviar`, publica. Depois, `sudo dstctl atualizar` no servidor:
de item só com link a Steam não informa a data, e o início rápido não percebe a versão nova sozinho.

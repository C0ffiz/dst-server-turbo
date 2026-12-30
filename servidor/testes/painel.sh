# Bancada do mod do servidor: um mundo com superfície e cavernas, os mods de verdade e o otimizador novo, tudo isolado
# (usuário dstteste, sem rede, sem token). Uso, como root, com os arquivos novos em $NOVO:
#   . bancada.sh; . painel.sh; montar_painel; ligar_painel; diga2 Master 'print(OTIMIZADOR.lista())'; parar_painel
# OFICINA=999999999 antes de montar põe o mod onde a Steam poria a cópia da Oficina, para provar que funciona de lá também.
NOVO=${NOVO:-/tmp/novo}
P=$B/casa-painel
CONFIG=${CONFIG:-$(cat /home/dst/config/otimizador.json)}  # as mesmas otimizações do servidor de verdade
MODN=otimizador-servidor; [ -z "${OFICINA:-}" ] || MODN=workshop-$OFICINA
por_mod() {
  rm -rf $B/mods/otimizador-servidor $B/mods/$MODN; cp -r $NOVO/otimizador-servidor $B/mods/$MODN; rm -rf $B/mods/$MODN/{tests,arte,oficina,servidor,.git,README.md,README.pt-BR.md}
  cp $NOVO/otimizador-servidor/servidor/testes/painel_*.lua $B/mods/$MODN/; }  # o jogo só lê arquivos de mods ligados
montar_painel() {
  preparar_bancada
  install -d -o dst -g dst /home/dst/server/data/otimizador  # o ponto de montagem; o de verdade não é escrito
  rm -rf $P $B/mods $B/ligadas; mkdir -p $P/{config,otimizador,.klei} $B/mods $B/ligadas
  cp -a /home/dst/server/mods/. $B/mods/; rm -rf $B/mods/painel_servidor; local N=$NOVO/otimizador-servidor/servidor
  por_mod
  cp $N/otimizador.py $N/nativo.so $B/lib/; cp -r /home/dst/otimizador/motor $P/otimizador/
  echo "$CONFIG" > $P/config/otimizador.json
  local w=$P/.klei/DoNotStarveTogether/painel s; mkdir -p $w/{Master,Caves}
  printf '[GAMEPLAY]\ngame_mode = survival\nmax_players = 6\npause_when_empty = false\n[NETWORK]\ncluster_name = teste\noffline_cluster = true\nlan_only_cluster = true\ntick_rate = 60\n[MISC]\nconsole_enabled = true\n[SHARD]\nshard_enabled = true\nbind_ip = 127.0.0.1\nmaster_ip = 127.0.0.1\nmaster_port = 10888\ncluster_key = teste\n' > $w/cluster.ini
  printf '[NETWORK]\nserver_port = 10999\n[SHARD]\nis_master = true\n[STEAM]\nmaster_server_port = 27016\nauthentication_port = 8766\n' > $w/Master/server.ini
  printf '[NETWORK]\nserver_port = 10998\n[SHARD]\nis_master = false\nname = Caves\n[STEAM]\nmaster_server_port = 27017\nauthentication_port = 8767\n' > $w/Caves/server.ini
  printf 'return { override_enabled = true, preset = "SURVIVAL_TOGETHER", overrides = { prefabswaps_start = "classic", world_size = "small", day = "onlyday" } }\n' > $w/Master/worldgenoverride.lua
  printf 'return { override_enabled = true, preset = "DST_CAVE", overrides = { world_size = "small" } }\n' > $w/Caves/worldgenoverride.lua
  for s in Master Caves; do  # sem a cópia publicada, que carregaria no lugar da que está em teste
    grep -v 'painel_servidor\|otimizador-servidor\|workshop-3866275545\|^return mods$' /home/dst/.klei/DoNotStarveTogether/$(sed -n 's/^MUNDO=//p' /home/dst/mundo_ativo)/$s/modoverrides.lua > $w/$s/modoverrides.lua
    printf 'mods["%s"] = { enabled = true }\nreturn mods\n' $MODN >> $w/$s/modoverrides.lua
    rm -f $B/$s.fifo; mkfifo $B/$s.fifo
  done
  cat > $B/dois.sh <<'X'
cd $DST_CASA/server/bin64
for s in Master Caves; do
  python3 -I /opt/dstteste/lib/otimizador.py iniciar $s -persistent_storage_root $DST_CASA/.klei -conf_dir DoNotStarveTogether -cluster painel -shard $s -ugc_directory $DST_CASA/ugc -skip_update_server_mods <> /opt/dstteste/$s.fifo &
done
wait
X
  mkdir -p $P/server $P/ugc; chown -R dstteste: $P $B/mods $B/ligadas $B/*.fifo $B/dois.sh; chmod -R a+rX $B/lib; }
ligar_painel() {
  systemd-run -q --collect --unit=bancada-painel -p User=dstteste -p PrivateNetwork=yes -p NoNewPrivileges=yes -p ProtectSystem=strict -p ReadWritePaths=$B \
    -p BindReadOnlyPaths="/home/dst/server:$P/server /home/dst/ugc:$P/ugc" -p BindPaths="$B/mods:$P/server/mods $B/ligadas:$P/server/data/otimizador" -p TemporaryFileSystem=/home \
    -p MemoryMax=5G -p CPUQuota=${COTA:-180%} -p CPUWeight=10 -p Nice=15 -p RuntimeMaxSec=3000 -E HOME=$P -E DST_CASA=$P -E DST_LIB=$B/lib bash $B/dois.sh; }
reg2() { echo $P/.klei/DoNotStarveTogether/painel/$1/server_log.txt; }
diga2() { timeout 3 sh -c 'cat > "$1"' _ $B/$1.fifo <<< "$2"; }
espera2() { local i; for i in $(seq 1 ${3:-120}); do grep -a -q -- "$2" $(reg2 $1) 2>/dev/null && return 0; sleep 1; done; echo "$1: não apareceu: $2"; return 1; }
parar_painel() { systemctl stop bancada-painel 2>/dev/null; true; }
# Põe os arquivos novos na bancada já montada e liga de novo, sem gerar outro mundo.
trocar_painel() { parar_painel; por_mod; cp $NOVO/otimizador-servidor/servidor/{otimizador.py,nativo.so} $B/lib/; chown -R dstteste: $B/mods; chmod -R a+rX $B/lib; rm -f $(reg2 Master) $(reg2 Caves); ligar_painel; }
no_ar2() { local i; for i in $(seq 1 50); do diga2 Caves 'print("NOAR",TheWorld and TheWorld.state.cycles)'; diga2 Master 'print("NOAR",TheWorld and TheWorld.state.cycles)'; sleep 1; grep -a -q '\]: NOAR.[0-9]' $(reg2 Master) 2>/dev/null && grep -a -q '\]: NOAR.[0-9]' $(reg2 Caves) 2>/dev/null && return 0; done; echo "não subiu"; return 1; }
prova2() { diga2 Master "kleiloadlua(\"../mods/$MODN/$1.lua\")()"; local i; for i in $(seq 1 ${3:-60}); do grep -a -q "\]: $2" $(reg2 Master) && return 0; sleep 1; done; echo "$1 não terminou"; }

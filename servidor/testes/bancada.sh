# Bancada de testes do otimizador: servidores descartáveis, sem rede e sem acesso ao token nem aos mundos reais.
# Uso (como root):  . bancada.sh; novo a 768999; ligar a VAR=valor ...; lua a 'print("oi")'; desligar a
B=/opt/dstteste
# Recria a bancada do zero. Os testes da 770015 usavam uma cópia do servidor em $B/v770015; com o jogo já nessa versão, basta
# apontar para ele. Para outra versão: steamcmd +force_install_dir $B/vNNNNNN +login anonymous +app_update 343050 +quit
preparar_bancada() {
  id dstteste >/dev/null 2>&1 || useradd --system --create-home --home-dir $B --shell /usr/sbin/nologin dstteste
  mkdir -p $B/{c,med,lib,sj70}; cp /home/dst/otimizador/motor/*/libstarvejit*.so /usr/local/lib/dst/nativo.so $B/sj70/ 2>/dev/null; cp /usr/local/lib/dst/{otimizador.py,nativo.so} $B/lib/
  chown dstteste: $B $B/c $B/med; chmod 750 $B; chmod -R a+rX $B/lib $B/sj70; }
desmontar_bancada() { systemctl stop 'bancada-*' 2>/dev/null; sleep 1; rm -rf /opt/dstteste; userdel dstteste 2>/dev/null; true; }
novo() { # nome versao
  local p=$B/c/$1; rm -rf "$p"; mkdir -p "$p/Master"
  printf '[GAMEPLAY]\ngame_mode = survival\nmax_players = 6\npause_when_empty = false\n[NETWORK]\ncluster_name = teste\noffline_cluster = true\nlan_only_cluster = true\ntick_rate = 30\n[MISC]\nconsole_enabled = true\n[SHARD]\nshard_enabled = false\n' > "$p/cluster.ini"
  printf '[NETWORK]\nserver_port = 10999\n' > "$p/Master/server.ini"
  printf 'return { override_enabled = true, preset = "SURVIVAL_TOGETHER", overrides = { prefabswaps_start = "classic", day = "onlyday" } }\n' > "$p/Master/worldgenoverride.lua"
  echo "$2" > "$p/versao"; chown -R dstteste:dstteste "$p"; }
jogo() { local v=$(cat $B/c/$1/versao); [ "$v" = "$(cat /home/dst/server/version.txt)" ] && echo /home/dst/server || echo $B/v$v; }  # a versão em uso, ou uma baixada à parte
ligar() { # nome VAR=valor...
  local n=$1 e=(); shift; for v in "$@"; do e+=(-E "$v"); done
  local d=$(jogo $n); : > $B/$n.cmd; chown dstteste: $B/$n.cmd; rm -f $B/c/$n/Master/server_log.txt
  systemd-run -q --collect --unit=bancada-$n -p User=dstteste -p PrivateNetwork=yes -p NoNewPrivileges=yes -p ProtectSystem=strict -p ReadWritePaths=$B \
    -p TemporaryFileSystem=/home -p BindReadOnlyPaths="$d:/home/jogo /home/dst/ugc:/home/ugc" -p MemoryMax=4G -p RuntimeMaxSec=1500 -p WorkingDirectory=/home/jogo/bin64 -E HOME=$B "${e[@]}" ${PROPS:-} \
    bash -c "tail -n0 -f $B/$n.cmd | env ${PRE:+LD_PRELOAD=$PRE} ./dontstarve_dedicated_server_nullrenderer_x64 -persistent_storage_root $B -conf_dir c -cluster $n -shard Master -ugc_directory /home/ugc -skip_update_server_mods"; }
reg() { echo $B/c/$1/Master/server_log.txt; }
lua() { echo "$2" >> $B/$1.cmd; }
espera() { local i; for i in $(seq 1 ${3:-60}); do grep -a -q "$2" $(reg $1) 2>/dev/null && return 0; sleep 1; done; echo "$1: não apareceu: $2"; return 1; }
pid() { systemctl show -p MainPID --value bancada-$1 | xargs -I{} pgrep -P {} -f nullrenderer_x64 | head -1; }
desligar() { for n in "$@"; do systemctl stop bancada-$n 2>/dev/null; done; true; }
# n criaturas que não morrem nem dormem, brigando perto do portal
BRIGA='local n=%d local x,y,z=TheWorld.components.playerspawner:GetAnySpawnPoint() local L={"beefalo","pigman","spider","hound","bee","killerbee","merm","tallbird"} math.randomseed(7) local k=0 for i=1,n do local p=SpawnPrefab(L[(i-1)%%#L+1]) if p then local a=i*2.399963 local r=2+math.sqrt(i)*1.6 p.Transform:SetPosition(x+r*math.cos(a),0,z+r*math.sin(a)) p.entity:SetCanSleep(false) p.persists=false if p.components.health then p.components.health:SetMinHealth(1) end k=k+1 end end print("BRIGA "..k)'
# cópia do mundo real (do backup, sem token), para testar com o mapa e os mods de verdade
copia() { # nome versao arquivo.tgz [shard]
  novo $1 $2; local p=$B/c/$1; mkdir -p $p/x; tar -xzf "$3" -C $p/x --exclude='cluster_token.txt' --exclude='*/backup'
  rm -rf $p/Master/*; cp -r $p/x/${4:-Master}/{save,modoverrides.lua,worldgenoverride.lua} $p/Master/; rm -rf $p/x
  printf '[NETWORK]\nserver_port = 10999\n[ACCOUNT]\nencode_user_path = true\n' > $p/Master/server.ini; chown -R dstteste:dstteste $p; }

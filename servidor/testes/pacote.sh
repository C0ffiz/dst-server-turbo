# Prova do pacote para Linux como outra pessoa usaria: um usuário novo, sem rede (menos para instalar), com um servidor que só tem o mod.
# Uso, como root: . pacote.sh; montar_pacote PACOTE.tar.gz PASTA_DO_MOD; instalar_pacote; ligar_pacote; ver_pacote; parar_pacote; limpar_pacote
# N=2 antes de carregar roda outra prova ao mesmo tempo, em outra pasta.
T=/opt/turboteste${N:-}; C=$T/casa; L=$C/.klei/DoNotStarveTogether/Mundo_1; U="sudo -u dstteste env HOME=$C"
unidade() { systemd-run -q --collect --unit=turbo-teste${N:-} -p User=dstteste -p PrivateNetwork=${REDE:-yes} -p NoNewPrivileges=yes -p ProtectSystem=strict -p ReadWritePaths=$T \
  -p BindReadOnlyPaths=/home/dst/server:$C/servidor -p BindPaths="$T/mods:$C/servidor/mods $T/vazio:$C/servidor/data/otimizador" -p TemporaryFileSystem=/home -p MemoryMax=5G -p CPUQuota=180% -p CPUWeight=10 -p Nice=15 \
  -p RuntimeMaxSec=900 -p StandardOutput=append:$T/saida.txt -p StandardError=append:$T/saida.txt -E HOME=$C "$@"; }
montar_pacote() {
  id dstteste >/dev/null 2>&1 || useradd -r -M -s /usr/sbin/nologin dstteste
  mkdir -p $C/servidor $C/baixado $T/vazio $T/mods/prova $L/Master $L/Caves
  tar -xzf "$1" -C $C/baixado; cp -r "$2" $T/mods/workshop-3866275545; : > $T/mods/dedicated_server_mods_setup.lua
  printf '[GAMEPLAY]\ngame_mode = survival\nmax_players = 6\npause_when_empty = false\n[NETWORK]\ncluster_name = teste\noffline_cluster = true\nlan_only_cluster = true\n[SHARD]\nshard_enabled = true\nbind_ip = 127.0.0.1\nmaster_ip = 127.0.0.1\nmaster_port = 10888\ncluster_key = teste\n' > $L/cluster.ini
  printf '[NETWORK]\nserver_port = 10999\n[SHARD]\nis_master = true\n[STEAM]\nmaster_server_port = 27016\nauthentication_port = 8766\n' > $L/Master/server.ini
  printf '[NETWORK]\nserver_port = 10998\n[SHARD]\nis_master = false\nname = Caves\n[STEAM]\nmaster_server_port = 27017\nauthentication_port = 8767\n' > $L/Caves/server.ini
  printf 'return { override_enabled = true, preset = "SURVIVAL_TOGETHER", overrides = { world_size = "small" } }\n' > $L/Master/worldgenoverride.lua
  printf 'return { override_enabled = true, preset = "DST_CAVE", overrides = { world_size = "small" } }\n' > $L/Caves/worldgenoverride.lua
  for s in Master Caves; do printf 'return { ["workshop-3866275545"] = { enabled = true }, ["prova"] = { enabled = true } }\n' > $L/$s/modoverrides.lua; done
  printf 'name = "prova" description = "" author = "" version = "1" api_version = 10 dst_compatible = true client_only_mod = false all_clients_require_mod = false\n' > $T/mods/prova/modinfo.lua
  cat > $T/mods/prova/modmain.lua <<'X'
local G = GLOBAL
AddSimPostInit(function()
    if G.TheWorld == nil then return end
    G.TheWorld:DoStaticTaskInTime(20, function()
        local i, s = G.OTIMIZADOR.info, {}
        for k, v in G.pairs(i) do s[#s + 1] = k .. "=" .. G.tostring(v) end
        G.table.sort(s)
        print("PROVA info " .. G.table.concat(s, " ") .. " | " .. G.OTIMIZADOR.lista())
        G.TheWorld:PushEvent("ms_save")
    end)
    G.TheWorld:DoStaticTaskInTime(40, function() print("PROVA salvar " .. G.tostring(G.OTIMIZADOR.prova())) print("PROVA fim") end)
end)
X
  chown -R dstteste: $T; }
instalar_pacote() { REDE=no unidade --wait -p WorkingDirectory=$C/baixado/dst-server-turbo-linux sh install.sh "$@"; cat $T/saida.txt; }
ligar_pacote() { : > $T/saida.txt; unidade $C/.local/share/dst-server-turbo/start.sh Mundo_1; }
esperar_pacote() { local i; for i in $(seq 1 ${1:-90}); do [ "$(grep -a -l 'PROVA fim' $L/*/server_log.txt 2>/dev/null | wc -l)" = 2 ] && return 0; sleep 1; done; echo "não terminou"; }
ver_pacote() { cat $T/saida.txt | grep -a '^.turbo'; for s in Master Caves; do echo "== $s"; grep -a ': PROVA\|LUA ERROR\|: \[otimizador\]' $L/$s/server_log.txt | cut -c1-260 | head -${1:-14}; done; }
parar_pacote() { systemctl kill --kill-whom=${1:-main} -s INT turbo-teste${N:-} 2>/dev/null; local i; for i in $(seq 1 40); do systemctl is-active -q turbo-teste${N:-} || break; sleep 1; done; echo "fechou em $i s: $(systemctl is-active turbo-teste${N:-})"; grep -a -c 'Shutting down' $L/Master/server_log.txt $L/Caves/server_log.txt; }
ligar_sem_pacote() { : > $T/saida.txt; unidade -p WorkingDirectory=$C/servidor/bin64 sh -c 'for s in Master Caves; do ./dontstarve_dedicated_server_nullrenderer_x64 -cluster Mundo_1 -shard $s < /dev/null & done; wait'; }

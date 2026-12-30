#!/usr/bin/env python3
"""Tenta quebrar o salvamento em segundo plano com superfície e cavernas ligadas, numa cópia do mundo.
Uso (como root): prova_salvar.py ARQUIVO.tgz [motor] [tudo]      Tudo em /opt/dstteste, sem rede e sem token."""
import glob, json, os, re, shutil, signal, subprocess, sys, time
B, C = "/opt/dstteste", "/opt/dstteste/c/par"
JOGO, SJ = B + "/v770015", B + "/sj70"
motor = "motor" in sys.argv
falhas = []


def sh(*a, **k): return subprocess.run(a, capture_output=True, text=True, **k)


def preparar(tgz):
    shutil.rmtree(C, ignore_errors=True)
    os.makedirs(C)
    subprocess.check_call(["tar", "-xzf", tgz, "-C", C, "--exclude=cluster_token.txt", "--exclude=*/backup"])
    open(C + "/cluster.ini", "w").write("[GAMEPLAY]\ngame_mode = survival\nmax_players = 6\npause_when_empty = false\n[NETWORK]\ncluster_name = teste\noffline_cluster = true\n"
        "lan_only_cluster = true\ntick_rate = 30\n[MISC]\nconsole_enabled = true\nmax_snapshots = 10\n[SHARD]\nshard_enabled = true\nbind_ip = 127.0.0.1\nmaster_ip = 127.0.0.1\nmaster_port = 10888\ncluster_key = teste\n")
    for i, s in enumerate(("Master", "Caves")):
        velho = open(f"{C}/{s}/server.ini").read()
        idm = re.search(r"^\s*id\s*=\s*(\d+)", velho, re.M)
        open(f"{C}/{s}/server.ini", "w").write(f"[NETWORK]\nserver_port = {10999 - i}\n[SHARD]\nis_master = {'false' if i else 'true'}\nname = {s}\n"
            + (f"id = {idm[1]}\n" if idm else "") + f"[STEAM]\nmaster_server_port = {27016 + i}\nauthentication_port = {8766 + i}\n[ACCOUNT]\nencode_user_path = true\n")
        m = f"{C}/{s}/modoverrides.lua"
        t = open(m).read()
        if "otimizador-servidor" not in t:
            open(m, "w").write(re.sub(r"\nreturn mods\s*$", '\nmods["otimizador-servidor"] = { enabled = true }\nreturn mods\n', t))
        os.path.exists(f"{B}/par{s}.fifo") or os.mkfifo(f"{B}/par{s}.fifo")
    sh("chown", "-R", "dstteste:", C, B + "/parMaster.fifo", B + "/parCaves.fifo")


def ligar():
    pre = f"{SJ}/nativo.so" + (f":{SJ}/libstarvejit_dst.so" if motor else "")
    cmd = "; ".join(f"(LD_PRELOAD={pre} OTIMIZADOR_SAIDA={B}/med/par{s} ./dontstarve_dedicated_server_nullrenderer_x64 -persistent_storage_root {B} -conf_dir c -cluster par -shard {s} -ugc_directory /home/ugc -skip_update_server_mods <> {B}/par{s}.fifo) &" for s in ("Master", "Caves")).replace(";", "") + " wait"
    for s in ("Master", "Caves"):
        if os.path.exists(f"{C}/{s}/server_log.txt"): os.remove(f"{C}/{s}/server_log.txt")
    subprocess.check_call(["systemd-run", "-q", "--collect", "--unit=bancada-par", "-p", "User=dstteste", "-p", "PrivateNetwork=yes", "-p", "NoNewPrivileges=yes", "-p", "ProtectSystem=strict",
        "-p", "ReadWritePaths=" + B, "-p", "TemporaryFileSystem=/home", "-p", f"BindReadOnlyPaths={JOGO}:/home/jogo /home/dst/ugc:/home/ugc", "-p", "RuntimeMaxSec=2400", "-p", "WorkingDirectory=/home/jogo/bin64",
        "-p", "Nice=10", "-p", "CPUWeight=10",  # pode ter gente jogando na mesma máquina
        "-E", "HOME=" + B, "-E", "STARVEJIT_REPORTS=0", "-E", "STARVEJIT_EAGER_THP=1", "-E", "OTIMIZADOR_SALVAR=1", "-E", "OTIMIZADOR_PAGINAS=1", "-E", "GLIBC_TUNABLES=glibc.malloc.hugetlb=1", "bash", "-c", cmd])
    global regs
    regs = {}
    for s in ("Master", "Caves"):
        fim = time.time() + 120
        while time.time() < fim and not os.path.exists(f"{C}/{s}/server_log.txt"): time.sleep(.2)
        regs[s] = open(f"{C}/{s}/server_log.txt", "rb")
    espera("Master", rb"World \d+\(Caves\) is now connected|\[Shard\] Secondary Caves\S* ready", 150)
    time.sleep(3)


def espera(s, padrao, seg):
    fim, resto = time.time() + seg, b""
    while time.time() < fim:
        resto += regs[s].read()
        partes = resto.split(b"\n")
        resto = partes.pop()
        for l in partes:
            if re.search(padrao, l) and b"RemoteCommandInput" not in l: return l.decode("utf8", "replace")
        time.sleep(.02)
    return None


def lua(s, c):
    with open(f"{B}/par{s}.fifo", "w") as f: f.write(c + "\n")


def pergunta(s, expr, seg=25):
    global nq
    nq = globals().get("nq", 0) + 1
    lua(s, f'print("RSP{nq}",{expr})')
    r = espera(s, rb"\]: RSP%d\b" % nq, seg)
    return r.split("\t", 1)[1].strip() if r else None


def conta(s, padrao): return len(re.findall(padrao, open(f"{C}/{s}/server_log.txt", "rb").read()))


def ligadas(texto):
    """A pasta do jogo da bancada pode ser feita de ligações para a de verdade: apaga antes, para nunca escrever nela."""
    d = JOGO + "/data/otimizador"
    if os.path.lexists(d): shutil.rmtree(d)
    os.makedirs(d)
    open(d + "/ligadas.lua", "w").write(texto)


def certo(nome, ok, extra=""):
    print(("ok   " if ok else "FALHA") + f" {nome} {extra}", flush=True)
    if not ok: falhas.append(nome)


def filhos():
    r = {}
    for p in sh("pgrep", "-f", "nullrenderer_x64.*-cluster par ").stdout.split():
        try:
            pai = open(f"/proc/{p}/stat").read().rsplit(")", 1)[1].split()[1]
            c = open(f"/proc/{p}/cmdline").read().split("\0")
            if "nullrenderer" in open(f"/proc/{pai}/cmdline").read().split("\0")[0]: r[c[c.index("-shard") + 1]] = int(p)
        except (OSError, ValueError, IndexError): pass
    return r


def pega_filho(s, seg=5):
    fim = time.time() + seg
    while time.time() < fim:
        f = filhos().get(s)
        if f: return f


SNAP, OK = "TheNet:GetCurrentSnapshot()", rb"mundo salvo sem travar: ok"
CONTAGEM = 'local c={} local n=0 for _,v in pairs(Ents) do if v.persists and v.prefab then n=n+1 c[v.prefab]=(c[v.prefab] or 0)+1 end end print("CNT",TheWorld.state.cycles+1,n,c.evergreen or 0,c.treasurechest or 0,c.sapling or 0,c.log or 0)'


def contagem(s):
    lua(s, CONTAGEM)
    r = espera(s, rb"\]: CNT", 20)
    return r.split("\t")[1:7] if r else None


def arquivo(s, n):
    a = [f for f in glob.glob(f"{C}/{s}/save/session/*/{n:010d}")]
    return os.path.getsize(a[0]) if a else 0


def salvar(nome, segura=True):
    """Salva pelas mesmas portas do jogo (o que o amanhecer e o c_save usam) e confere as duas partes."""
    a = {s: int(pergunta(s, SNAP)) for s in regs}
    k = {s: conta(s, OK) for s in regs}
    lua("Master", 'TheWorld:PushEvent("ms_save")')
    time.sleep(4.5)
    d = {s: int(pergunta(s, SNAP)) for s in regs}
    ok = all(d[s] == a[s] + 1 and arquivo(s, a[s]) > 1_000_000 for s in regs) and d["Master"] == d["Caves"]
    if segura: ok = ok and all(conta(s, OK) == k[s] + 1 for s in regs)
    if nome or not ok: certo(nome or "salvamento", ok, f"{a} -> {d}")
    return ok


def main():
    preparar(sys.argv[1])
    ligadas("return { salvar_sem_travar = true, " + "".join(f"{k} = true, " for k in ("fabricacao", "setas", "umidade", "malbatroz", "camera", "juntar_itens") if "tudo" in sys.argv) + "}\n")
    ligar()
    certo("as duas partes ligaram com a função", all("salvar_sem_travar=sim" in (pergunta(s, "OTIMIZADOR.lista()") or "") for s in regs), "com motor" if motor else "jogo original")
    for s in regs: certo(f"prova em {s}", (pergunta(s, "OTIMIZADOR.prova()", 60) or "").startswith("IDENTICOS"))
    # a prova conta um salvamento em cada parte sem passar pelo jogo; daqui para frente é o caminho normal
    t0 = time.time()
    certo("20 salvamentos seguidos", all([salvar("") for _ in range(20)]), pergunta("Master", SNAP) or "")
    for s in regs:
        L = [json.loads(l) for l in open(f"{B}/med/par{s}.jsonl")]
        L = [l for l in L if l["t"] > t0 + 10]
        print(f"     {s}: pior ciclo em cada 10 s durante os 20 salvamentos: {[round(l['max']) for l in L]} ms", flush=True)
    for s in ("Master", "Caves"):
        a, n = int(pergunta(s, SNAP)), conta(s, rb"confirmou o salvamento")
        lua("Master", 'TheWorld:PushEvent("ms_save")')
        p = pega_filho(s)
        if p: os.kill(p, signal.SIGKILL)
        time.sleep(5)
        certo(f"cópia morta no meio em {s}: salvou do jeito normal", bool(p) and conta(s, rb"confirmou o salvamento") == n + 1 and int(pergunta(s, SNAP)) == a + 1 and arquivo(s, a) > 1_000_000, f"cópia {p}, salvamento {a} -> {pergunta(s, SNAP)}")
    a = int(pergunta("Master", SNAP))
    lua("Master", 'TheWorld:PushEvent("ms_save")')
    p = pega_filho("Master")
    if p: os.kill(p, signal.SIGSTOP)
    n, g = conta("Master", rb"confirmou o salvamento"), conta("Master", rb"\]: Serializing world")
    time.sleep(33)
    # o amanhecer pode cair nesse meio-tempo: o número avança um para cada mundo gravado no registro
    d, g = int(pergunta("Master", SNAP)), conta("Master", rb"\]: Serializing world") - g
    certo("cópia congelada: desistiu no prazo e salvou do jeito normal", bool(p) and conta("Master", rb"confirmou o salvamento") == n + 1 and a < d <= a + g and arquivo("Master", a) > 1_000_000 and not filhos(), f"salvamento {a} -> {d}, {g} gravações")
    salvar("depois das falhas continua normal")
    # jogador saindo durante a cópia: o arquivo dele tem de ficar no salvamento seguinte
    lua("Master", 'local w=SpawnPrefab("wilson") w.userid="KU_provaprova" _PROVA=w print("RSPJ")'); espera("Master", rb"RSPJ", 10)
    a = int(pergunta("Master", SNAP))
    lua("Master", 'ShardGameIndex:SaveCurrent() SerializeUserSession(_PROVA) print("RSPK",TheNet:GetCurrentSnapshot())'); r = espera("Master", rb"\]: RSPK", 30)
    u = sorted(int(os.path.basename(f)) for f in glob.glob(f"{C}/Master/save/session/*/*/0*") if not f.endswith(".meta") and re.search(r"/\d+$", f) and int(os.path.basename(f)) >= a)
    certo("jogador que sai durante a cópia vai para o salvamento seguinte", r is not None and r.split("\t")[1].strip() == str(a + 1) and a in u and a + 1 in u, str(u[-4:]))
    lua("Master", "_PROVA:Remove()"); time.sleep(1)
    # voltar no tempo com um salvamento em andamento
    lua("Master", 'TheWorld:PushEvent("ms_save")'); time.sleep(5)  # as cavernas se acertam com o salvamento avulso acima
    salvar("antes de voltar"); antes = int(pergunta("Master", SNAP))
    lua("Master", 'ShardGameIndex:SaveCurrent() TheNet:SendWorldRollbackRequestToServer(1)')
    r = espera("Master", rb"Truncating to snapshot|world rollback request", 30); t0 = time.time()
    v = None
    while time.time() - t0 < 90 and not v: v = pergunta("Master", SNAP, 5)
    time.sleep(20); v = [int(pergunta(s, SNAP) or -1) for s in regs]
    certo("voltar no tempo durante a cópia", r is not None and abs(v[0] - antes) <= 1 and not filhos(), f"salvamento {antes} -> {v}")
    salvar("depois de voltar"); salvar("e mais um")
    # desligar com um salvamento em andamento e religar
    c1 = {s: contagem(s) for s in regs}
    for s in regs: lua(s, "ShardGameIndex:SaveCurrent() c_shutdown(true)")
    t0 = time.time()
    while time.time() - t0 < 60 and sh("pgrep", "-f", "nullrenderer_x64.*-cluster par ").stdout: time.sleep(.5)
    certo("desligar durante a cópia", not sh("pgrep", "-f", "nullrenderer_x64.*-cluster par ").stdout, f"{time.time() - t0:.0f} s")
    sh("systemctl", "stop", "bancada-par"); time.sleep(2)
    # religa sem a função, no jogo original, para provar que os arquivos são do jogo
    ligadas("return {}\n")
    globals()["motor"] = False
    ligar()
    c2 = {s: contagem(s) for s in regs}
    for s in regs: certo(f"mundo aberto no jogo original em {s}", c1[s] is not None and c2[s] is not None and all(abs(int(x) - int(y)) <= max(3, int(x) // 200) for x, y in zip(c1[s], c2[s])), f"{c1[s]} -> {c2[s]}")
    for s in regs: certo(f"nenhum erro de Lua em {s}", conta(s, rb"LUA ERROR") == 0)
    sh("systemctl", "stop", "bancada-par")
    print("RESULTADO:", "TUDO CERTO" if not falhas else "FALHAS: " + ", ".join(falhas))


main()

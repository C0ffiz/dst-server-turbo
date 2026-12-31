#!/usr/bin/env python3
"""Otimizador do servidor de DST: escolhe o que carregar com o jogo, vigia quedas e acelera o início.

O systemd chama `iniciar` no lugar do jogo e `terminou` quando ele fecha. Se algo aqui falhar, o jogo liga normal.
  otimizador.py iniciar SHARD [argumentos do jogo]   troca este processo pelo jogo
  otimizador.py terminou SHARD                       registra a queda e suspende o motor se for preciso
  otimizador.py em_dia                               sai com 0 se o jogo e os mods não precisam de atualização
  otimizador.py marcar_em_dia                        guarda o que acabou de ser atualizado
  otimizador.py procurar                             baixa a versão nova do motor, sem passar a usar
"""
import hashlib
import json
import mmap
import os
import re
import struct
import sys
import tarfile
import tempfile
import time
import urllib.request
from pathlib import Path

CASA = Path(os.environ.get("DST_CASA", "/home/dst"))
LIB = Path(os.environ.get("DST_LIB", "/usr/local/lib/dst"))
JOGO = CASA / "server"
EXE = JOGO / "bin64/dontstarve_dedicated_server_nullrenderer_x64"
CONFIG = CASA / "config/otimizador.json"
PASTA = CASA / "otimizador"
MOTORES, MEDIDAS = PASTA / "motor", PASTA / "medidas"
ESTADO, QUEDAS, EM_DIA = PASTA / "estado.json", PASTA / "quedas.json", PASTA / "em_dia.json"
NATIVO = LIB / "nativo.so"
LIGADAS = JOGO / "data/otimizador/ligadas.lua"  # fora de mods: o jogo só deixa ler arquivos de mods ligados
MOTOR_SO, MOTOR_VM = "libstarvejit_dst.so", "libstarvejit.so"  # a primeira carrega a segunda, que fica ao lado dela
VERSAO = re.compile(r"\d+(?:\.\d+){1,3}")
# leve = as partes quentes em Lua (mod_turbo.lua); as outras chaves têm o nome da opção no painel
PADRAO = {"motor": False, "versao": "", "medidor": False, "paginas": False, "salvar": False, "leve": False, "inicio_rapido": False, "juntar_itens": False,
          "painel": False, "oficina": ""}
LEVE = ("fabricacao", "setas", "umidade", "malbatroz", "camera")
OPCOES = ("motor", "paginas", "salvar", "leve", "medidor", "inicio_rapido", "juntar_itens", "painel")  # o que o painel do site liga e desliga
NO_MOD = ("salvar", "leve", "juntar_itens", "painel")  # estas são do mod do servidor. painel = o medidor e o menu dentro do jogo
# oficina = número do mod na Oficina da Steam. Com ele o servidor usa a cópia de lá, e quem entra recebe a tela sozinho.
CEDO, JANELA = 600, 7200  # queda antes de 10 min, ou duas em 2 h, suspende o motor
REPO = "https://api.github.com/repos/f1sherb0y/StarveJIT/releases/latest"
VERSOES_KLEI = "https://s3.amazonaws.com/dstbuilds/builds.json"
WORKSHOP = "https://api.steampowered.com/ISteamRemoteStorage/GetPublishedFileDetails/v1/"


def ler(arq, padrao):
    try:
        v = json.loads(Path(arq).read_text("utf-8"))
        return v if isinstance(v, type(padrao)) else padrao
    except (OSError, ValueError):
        return padrao


def gravar(arq, valor):
    arq = Path(arq)
    arq.parent.mkdir(parents=True, exist_ok=True)
    novo = arq.with_name(f"{arq.name}.{os.getpid()}")
    novo.write_text(json.dumps(valor, ensure_ascii=False, indent=1), "utf-8")
    os.replace(novo, arq)


def config():
    c = ler(CONFIG, {})
    return {k: c[k] if isinstance(c.get(k), type(v)) else v for k, v in PADRAO.items()}


def versao_jogo():
    try:
        return (JOGO / "version.txt").read_text().strip()
    except OSError:
        return ""


# ---------- motor (StarveJIT) ----------

def identidade(exe):
    """GNU Build-ID do executável. O motor só conhece alguns."""
    with open(exe, "rb") as f:
        b = f.read(65536)
    if b[:5] != b"\x7fELF\x02":
        return b""
    inicio, (tam, n) = struct.unpack_from("<Q", b, 32)[0], struct.unpack_from("<HH", b, 54)
    for i in range(n):
        tipo, _, pos, _, _, bytes_, *_ = struct.unpack_from("<IIQQQQQQ", b, inicio + i * tam)
        fim = pos + bytes_
        while tipo == 4 and pos + 12 <= min(fim, len(b)):
            nome, desc, t = struct.unpack_from("<III", b, pos)
            d = pos + 12 + (nome + 3 & ~3)
            if t == 3 and b[pos + 12:pos + 16] == b"GNU\0":
                return b[d:d + desc]
            pos = d + (desc + 3 & ~3)
    return b""


def motores():
    """Versões baixadas, da mais nova para a mais velha."""
    v = [p.parent.name for p in MOTORES.glob("*/" + MOTOR_SO) if VERSAO.fullmatch(p.parent.name) and (p.parent / MOTOR_VM).exists()]
    return sorted(v, key=lambda x: [int(n) for n in x.split(".")], reverse=True)


def aceita(versao):
    """O motor traz dentro dele a identidade de cada versão do jogo que conhece."""
    try:
        ident = identidade(EXE)
        with open(MOTORES / versao / MOTOR_SO, "rb") as f, mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ) as m:
            return len(ident) >= 16 and m.find(ident) >= 0
    except (OSError, ValueError, struct.error):
        return False


def situacao_motor(c=None):
    """(situação, versão). Só 'pronto' carrega o motor."""
    c, v = c or config(), motores()
    # Vale a escolha da pessoa. Se ela não conhece esta versão do jogo (a Klei atualizou), ou se não há escolha, vale a mais nova que conhece.
    escolha = c["versao"] if c["versao"] in v else ""
    versao = escolha if escolha and aceita(escolha) else next(filter(aceita, v), escolha or (v[0] if v else ""))
    if not versao:
        return "sem_motor", ""
    if not aceita(versao):
        return "sem_suporte", versao
    s = ler(ESTADO, {}).get("suspenso") or {}
    if s.get("motor") == versao and s.get("jogo") == versao_jogo():
        return "suspenso", versao
    return "pronto", versao


def baixar(url, limite, dados=None, espera=20):
    p = urllib.request.Request(url, data=dados, headers={"User-Agent": "dst-otimizador"})
    with urllib.request.urlopen(p, timeout=espera) as r:
        b = r.read(limite + 1)
    if len(b) > limite:
        raise ValueError("arquivo maior do que o esperado")
    return b


def instalar_motor(pacote, versao):
    """Tira do pacote só as bibliotecas e a licença. O programa que envia relatórios fica de fora."""
    destino = MOTORES / versao
    MOTORES.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=MOTORES) as t, tarfile.open(pacote) as z:
        for m in z:
            nome = m.name.split("/")[-1]
            if m.isfile() and m.name.count("/") == 1 and nome in (MOTOR_SO, MOTOR_VM, "LICENSE") and m.size < 50_000_000:
                (Path(t) / nome).write_bytes(z.extractfile(m).read())
                os.chmod(Path(t) / nome, 0o644)
        if any(not (Path(t) / n).exists() or (Path(t) / n).read_bytes()[:5] != b"\x7fELF\x02" for n in (MOTOR_SO, MOTOR_VM)):
            raise ValueError("o pacote não tem as bibliotecas esperadas")
        destino.mkdir(exist_ok=True)
        for f in Path(t).iterdir():
            os.replace(f, destino / f.name)


def procurar():
    """Baixa a versão mais nova e confere com o resumo publicado. Quem decide usar é a pessoa, no painel."""
    r = json.loads(baixar(REPO, 2_000_000))
    versao = str(r.get("tag_name", "")).removeprefix("v")
    if not VERSAO.fullmatch(versao):
        raise ValueError("não entendi a versão publicada")
    if versao not in motores():
        nome = f"StarveJIT-v{versao}-linux-x64-dst-server.tar.gz"
        arq = next((a for a in r.get("assets", []) if a.get("name") == nome), None)
        resumo = str((arq or {}).get("digest") or "").removeprefix("sha256:")
        if not arq or not re.fullmatch(r"[0-9a-f]{64}", resumo):
            raise ValueError("a versão nova não tem pacote para servidor Linux")
        b = baixar(f"https://github.com/f1sherb0y/StarveJIT/releases/download/v{versao}/{nome}", 50_000_000, espera=60)
        if hashlib.sha256(b).hexdigest() != resumo:
            raise ValueError("o arquivo baixado não confere com o publicado")
        with tempfile.NamedTemporaryFile(suffix=".tgz") as t:
            t.write(b)
            t.flush()
            instalar_motor(t.name, versao)
    e = ler(ESTADO, {})
    e["procurado"] = int(time.time())
    gravar(ESTADO, e)
    return versao


# ---------- ligar e desligar o jogo ----------

def envios(args):
    """Quantas vezes por segundo o servidor manda novidades aos jogadores (tick_rate do mundo). 0 = não achei."""
    try:
        mundo = args[args.index("-cluster") + 1]
        texto = (CASA / ".klei/DoNotStarveTogether" / mundo / "cluster.ini").read_text("utf-8")
        return int(re.search(r"^\s*tick_rate\s*=\s*(\d+)", texto, re.M)[1])
    except (ValueError, IndexError, OSError, TypeError):
        return 0


def ligadas_do_mod(c, info):
    """O mod lê ligadas.lua ao carregar. Escrito a cada início, para nunca ficar de uma configuração antiga."""
    l = ["salvar_sem_travar"] * c["salvar"] + ["juntar_itens"] * c["juntar_itens"] + list(LEVE) * c["leve"] + ["painel"] * c["painel"]
    # Textos, números e verdadeiro/falso se escrevem igual em JSON e em Lua.
    return "return { " + "".join(f"{k} = true, " for k in l) + "info = { " + ", ".join(f"{k} = {json.dumps(v)}" for k, v in info.items()) + " } }\n"


def iniciar(shard, args):
    env, pre, info = dict(os.environ), [], {}
    try:
        c = config()
        situacao, versao = situacao_motor(c) if c["motor"] else ("desligado", "")
        nativo = NATIVO.exists() and (c["medidor"] or c["salvar"] or c["paginas"])
        if any(c[k] for k in NO_MOD):
            LIGADAS.parent.mkdir(exist_ok=True)
            novo = LIGADAS.with_name(f"ligadas.{shard}")
            novo.write_text(ligadas_do_mod(c, {"motor": versao if situacao == "pronto" else "", "paginas": bool(nativo and c["paginas"]),
                                               "medidor": bool(nativo and c["medidor"]), "rede": envios(args)}), "utf-8")
            os.replace(novo, LIGADAS)
        if nativo:
            pre.append(str(NATIVO))
            if c["medidor"]:
                MEDIDAS.mkdir(parents=True, exist_ok=True)
                env["OTIMIZADOR_SAIDA"] = str(MEDIDAS / shard)
            if c["salvar"]:
                env["OTIMIZADOR_SALVAR"] = "1"
            if c["paginas"]:
                env["OTIMIZADOR_PAGINAS"] = "1"
        if c["paginas"]:
            env["GLIBC_TUNABLES"] = ":".join(filter(None, (env.get("GLIBC_TUNABLES"), "glibc.malloc.hugetlb=1")))
        if situacao == "pronto":
            pre.append(str(MOTORES / versao / MOTOR_SO))
            env["STARVEJIT_REPORTS"] = "0"  # sem relatórios: eles levam registro, conversa e pilhas
            if c["paginas"]:
                env["STARVEJIT_EAGER_THP"] = "1"
        info = {"inicio": int(time.time()), "motor": versao if situacao == "pronto" else "", "situacao": situacao, "jogo": versao_jogo(),
                "medidor": bool(nativo and c["medidor"]), "opcoes": [k for k in ("medidor", "paginas", "salvar", "leve", "juntar_itens") if c[k]]}
        gravar(PASTA / f"rodando-{shard}.json", info)
        print(f"[otimizador] {shard}: motor {situacao} {versao}, opções: {', '.join(info['opcoes']) or 'nenhuma'}", flush=True)
    except Exception as e:
        print(f"[otimizador] {shard}: ligando sem otimizações ({type(e).__name__}: {e})", flush=True)
        env, pre = dict(os.environ), []
    if pre:
        env["LD_PRELOAD"] = ":".join(pre)
    os.execve(EXE, [str(EXE), *args], env)


def terminou(shard):
    """O systemd diz em SERVICE_RESULT como o jogo fechou."""
    resultado = os.environ.get("SERVICE_RESULT", "")
    rodando = PASTA / f"rodando-{shard}.json"
    i = ler(rodando, {})
    rodando.unlink(missing_ok=True)
    if resultado not in ("exit-code", "signal", "core-dump") or not i:
        return
    agora = int(time.time())
    q = ler(QUEDAS, [])
    q.append({"quando": agora, "onde": shard, "durou": agora - i.get("inicio", agora), "motor": i.get("motor", ""), "jogo": i.get("jogo", ""),
              "como": f"{os.environ.get('EXIT_CODE', '')} {os.environ.get('EXIT_STATUS', '')}".strip()})
    gravar(QUEDAS, q[-50:])
    if not i.get("motor"):
        return
    mesmas = [x for x in q if x["motor"] == i["motor"] and x["jogo"] == i["jogo"] and x["quando"] > agora - JANELA]
    if q[-1]["durou"] < CEDO or len(mesmas) >= 2:
        e = ler(ESTADO, {})
        e["suspenso"] = {"motor": i["motor"], "jogo": i["jogo"], "quando": agora}
        gravar(ESTADO, e)
        print(f"[otimizador] {shard}: o jogo caiu com o motor {i['motor']}. Volta sem ele.", flush=True)


# ---------- início rápido ----------

def mods_pedidos():
    return sorted(set(re.findall(r"\d{6,}", (CASA / "mods_setup.lua").read_text("utf-8")))) if (CASA / "mods_setup.lua").exists() else []


def datas_mods(ids):
    if not ids:
        return {}
    corpo = "&".join([f"itemcount={len(ids)}"] + [f"publishedfileids%5B{n}%5D={i}" for n, i in enumerate(ids)]).encode()
    r = json.loads(baixar(WORKSHOP, 2_000_000, corpo, 5))["response"]["publishedfiledetails"]
    d = {x["publishedfileid"]: x["time_updated"] for x in r if x.get("result") == 1}
    nosso = config()["oficina"]
    if nosso in ids:  # publicado só com link, a Steam não informa a data. Versão nova dele entra com "dstctl atualizar"
        d.setdefault(nosso, 0)
    if sorted(d) != ids:
        raise ValueError("a Workshop não respondeu por todos os mods")
    return d


def tem_mod(i):
    return any((p / "modinfo.lua").exists() for p in (JOGO / f"mods/workshop-{i}", CASA / f"ugc/content/322330/{i}"))


def em_dia():
    """Na dúvida responde que não, e o jogo passa pela atualização completa."""
    e = ler(EM_DIA, {})
    if not config()["inicio_rapido"] or not 0 <= time.time() - e.get("quando", 0) < 26 * 3600:
        return False
    ids = mods_pedidos()
    if e.get("jogo") != versao_jogo() or sorted(e.get("mods", {})) != ids or not all(map(tem_mod, ids)):
        return False
    if max(map(int, json.loads(baixar(VERSOES_KLEI, 5_000_000, espera=5))["release"])) != int(versao_jogo()):
        return False
    return datas_mods(ids) == e["mods"]


def main():
    a = sys.argv[1:]
    if a[:1] == ["iniciar"] and len(a) > 1:
        iniciar(a[1], a[2:])
    elif a[:1] == ["terminou"] and len(a) == 2:
        terminou(a[1])
    elif a == ["em_dia"]:
        sys.exit(0 if em_dia() else 1)
    elif a == ["marcar_em_dia"]:
        ids = mods_pedidos()
        if all(map(tem_mod, ids)):
            gravar(EM_DIA, {"quando": int(time.time()), "jogo": versao_jogo(), "mods": datas_mods(ids)})
    elif a == ["procurar"]:
        print("Versão mais nova do motor:", procurar())
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()

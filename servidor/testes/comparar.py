#!/usr/bin/env python3
"""Mede otimizações do módulo Lua ligando e desligando no mesmo servidor da bancada (como root).
Uso: comparar.py NOME PID SEGUNDOS RODADAS opcao[+opcao...] ...     'nada' mede o ruído (não muda nada)."""
import statistics, sys, time
B = "/opt/dstteste"
nome, pid, seg, rodadas, grupos = sys.argv[1], sys.argv[2], float(sys.argv[3]), int(sys.argv[4]), sys.argv[5:]
reg = open(f"{B}/c/{nome}/Master/server_log.txt", "rb")
cmd = open(f"{B}/{nome}.cmd", "a", buffering=1)


def cpu():
    return int(open(f"/proc/{pid}/task/{pid}/schedstat").read().split()[0]) / 1e6


def lua(codigo, marca):
    reg.seek(0, 2)
    cmd.write(codigo + "\n")
    fim, resto = time.time() + 20, b""
    while time.time() < fim:
        resto += reg.read()
        for l in resto.split(b"\n")[:-1]:
            if b"]: " + marca in l:
                return l.split(marca, 1)[1].split()
        time.sleep(.002)
    raise SystemExit("o servidor não respondeu: " + codigo)


def janela():
    a, k = cpu(), int(lua('print("TQ",GetTick())', b"TQ")[0])
    time.sleep(seg)
    b, m = cpu(), int(lua('print("TQ",GetTick())', b"TQ")[0])
    return (b - a) / (m - k)


def mudar(grupo, ligar):
    for o in grupo.split("+"):
        if o != "nada":
            lua(f'print("MUD",OTIMIZADOR.ligar("{o}",{"true" if ligar else "false"}))', b"MUD")
    time.sleep(.5)


for g in grupos:
    pares = []
    for r in range(rodadas):
        v = {}
        for ligado in ((False, True) if r % 2 == 0 else (True, False)):
            mudar(g, ligado)
            v[ligado] = janela()
        pares.append((v[False], v[True]))
    mudar(g, False)
    d = [(a - b) / a * 100 for a, b in pares]
    print(f"{g:60s} desligada {statistics.mean(a for a, _ in pares):6.2f} ms  ligada {statistics.mean(b for _, b in pares):6.2f} ms  ganho {statistics.mean(d):5.1f}%  (rodadas: {' '.join(f'{x:.1f}' for x in d)})", flush=True)

#!/usr/bin/env python3
"""Mede servidores da bancada: python3 medir.py SEGUNDOS nome=pid ... (como root)."""
import json, sys, time
B = "/opt/dstteste"


def cpu(p):
    s = open(f"/proc/{p}/task/{p}/stat").read().rsplit(")", 1)[1].split()
    return (int(s[11]) + int(s[12])) / 100


def tique(n):
    """Pede o número do ciclo ao jogo e devolve (número, hora em que chegou no registro)."""
    f = open(f"{B}/c/{n}/Master/server_log.txt", "rb")
    f.seek(0, 2)
    open(f"{B}/{n}.cmd", "a").write('print("TIQUE",GetTick())\n')
    fim, resto = time.time() + 20, b""
    while time.time() < fim:
        resto += f.read()
        for l in resto.split(b"\n")[:-1]:
            if b"]: TIQUE" in l:
                return int(l.split()[-1]), time.time()
        time.sleep(.002)
    raise SystemExit(f"{n} não respondeu")


seg, alvos = float(sys.argv[1]), dict(a.split("=") for a in sys.argv[2:])
ini = {n: (cpu(p), *tique(n)) for n, p in alvos.items()}
t0 = time.time()
time.sleep(seg)
for n, p in alvos.items():
    c, (k, t) = cpu(p), tique(n)
    c0, k0, tt = ini[n]
    d = k - k0
    print(f"{n:14s} {d / (t - tt):5.1f} ciclos/s | {(c - c0) / d * 1000:6.2f} ms por ciclo | {(c - c0) / (t - tt) * 100:5.1f}% de um núcleo", end="")
    try:
        L = [json.loads(l) for l in open(f"{B}/med/{n}.jsonl")]
        L = [l for l in L if l["t"] > t0 + l["seg"]]
        print(f" | medidor: média {sum(l['media'] * l['ciclos'] for l in L) / sum(l['ciclos'] for l in L):.1f}  p99 {max(l['p99'] for l in L):.0f}  máx {max(l['max'] for l in L):.0f} ms  >33: {sum(l['acima33'] for l in L)}/{sum(l['ciclos'] for l in L)}  atraso {L[-1]['atraso_us']:.0f} us", end="")
    except (OSError, ZeroDivisionError, ValueError, IndexError):
        pass
    print()

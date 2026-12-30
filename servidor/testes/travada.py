#!/usr/bin/env python3
"""Mede a travada de cada salvamento: travada.py NOME VEZES sim|nao [pausa]   (o servidor tem de estar com OTIMIZADOR_TRAVA_MS=12)"""
import json, os, sys, time
B, nome, vezes, sim = "/opt/dstteste", sys.argv[1], int(sys.argv[2]), sys.argv[3] == "sim"
pausa = float(sys.argv[4]) if len(sys.argv) > 4 else 4
def lua(c): open(f"{B}/{nome}.cmd", "a").write(c + "\n")
tr = f"{B}/med/{nome}.travas"
def tam(): return os.path.getsize(tr) if os.path.exists(tr) else 0
lua(f'OTIMIZADOR.ligar("salvar_sem_travar",{"true" if sim else "false"})'); time.sleep(1.5)
r = []
for _ in range(vezes):
    a = tam(); lua('ShardGameIndex:SaveCurrent()'); time.sleep(pausa)
    L = [json.loads(x)["ms"] for x in open(tr).read()[a:].splitlines()] if tam() > a else []
    r.append((max(L or [0]), sum(L), len(L)))
print(f"{nome:6s} segundo plano={'sim' if sim else 'nao'}: maior pausa {[round(x[0]) for x in r]} ms | soma das pausas acima de 12 ms {[round(x[1]) for x in r]} ms em {[x[2] for x in r]} vezes")

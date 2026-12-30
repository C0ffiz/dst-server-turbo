#!/usr/bin/env python3
"""Cronometra o início de um servidor da bancada pelo registro: inicio.py NOME [segundos]   (chame logo depois de ligar)"""
import os, sys, time
r, fim = f"/opt/dstteste/c/{sys.argv[1]}/Master/server_log.txt", time.time() + float(sys.argv[2] if len(sys.argv) > 2 else 40)
while not os.path.exists(r) and time.time() < fim: time.sleep(.002)
t0, f, resto, m, ult = time.time(), open(r, "rb"), b"", [], None
marcos = [b"LOADING LUA", b"LoadPOFile", b"taskgrouplist:\tdefault", b"OnFilesLoaded", b"Load FE: done", b"Starting Dedicated", b"lua_close", b"Reconstructing topology", b"Reset() returning", b"Sim paused", b"Skipping portal"]
while time.time() < fim:
    d = f.read()
    if not d: time.sleep(.003); continue
    t = time.time() - t0
    resto += d
    p = resto.split(b"\n"); resto = p.pop()
    for l in p:
        for k in marcos:
            if k in l and b"Remote" not in l and (k, 1) not in [(x[0], x[2]) for x in m[-1:]]: m.append((k, t, 1))
        if ult and t - ult[0] > .35: print(f"   {ult[0]:5.2f} -> {t:5.2f}  ({t - ult[0]:.2f} s) depois de: {ult[1][:70].decode('utf8', 'replace')}")
        ult = (t, l.split(b"]: ", 1)[-1])
        if b"]: NOAR" in l: print(f"NO AR em {t:.2f} s"); sys.exit()

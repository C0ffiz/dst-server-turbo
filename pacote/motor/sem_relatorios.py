"""Desliga por padrão os relatórios de erro do StarveJIT: um motor modificado por nós não deve mandar nada ao autor dele, e o relatório leva
registro e conversa da partida. Quem quiser liga com STARVEJIT_REPORTS=1. Uso: sem_relatorios.py REPO"""
import pathlib, sys
for nome in ("sj_reporter_win64.h", "sj_reporter_linux.h"):
    f = pathlib.Path(sys.argv[1], "dst/telemetry", nome)
    t = f.read_text("utf-8"); i = t.index("static int sj_report_is_enabled"); j = t.index("\n}", i)
    assert t.count("return 1;", i, j) >= 1, nome
    k = t.rindex("return 1;", i, j)
    f.write_text(t[:k] + "return 0;" + t[k + 9:], "utf-8", newline="\n")
print("relatórios desligados por padrão")

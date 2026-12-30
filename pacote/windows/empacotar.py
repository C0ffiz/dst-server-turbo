"""Monta o zip do Windows. Uso, na raiz do repositório: python3 pacote/windows/empacotar.py PASTA_DO_MOTOR SAIDA.zip"""
import pathlib, sys, tempfile, zipfile
from textos import escrever
AQUI = pathlib.Path(__file__).resolve().parent
motor, saida = map(pathlib.Path, sys.argv[1:3])
motor = max((d for d in motor.iterdir() if d.is_dir() and (d / "dbghelp.dll").exists()), key=lambda d: [int(n) for n in d.name.split(".")])
def crlf(t): return t.replace("\r\n", "\n").replace("\n", "\r\n").encode("utf-8")
with tempfile.TemporaryDirectory() as t:
    escrever(AQUI / "setup.ps1", pathlib.Path(t, "setup.ps1"))
    setup = pathlib.Path(t, "setup.ps1").read_bytes()
nosso = (AQUI.parent.parent / "LICENSE").read_text("utf-8")
arquivos = {"setup.ps1": setup, "dbghelp.dll": (motor / "dbghelp.dll").read_bytes(),
            "LICENSE.txt": crlf(nosso + "\n\ndbghelp.dll, StarveJIT:\n\n" + (motor / "LICENSE").read_text("utf-8"))}
for nome in ("install_windows.bat", "uninstall_windows.bat", "game-versions.txt", "README.txt"):
    arquivos[nome] = crlf((AQUI / nome).read_text("utf-8"))
with zipfile.ZipFile(saida, "w") as z:
    for nome in sorted(arquivos):
        i = zipfile.ZipInfo("dst-server-turbo-windows/" + nome, (2026, 1, 1, 0, 0, 0))
        i.compress_type, i.external_attr, i.create_system = zipfile.ZIP_DEFLATED, 0o644 << 16, 3
        z.writestr(i, arquivos[nome], compresslevel=9)

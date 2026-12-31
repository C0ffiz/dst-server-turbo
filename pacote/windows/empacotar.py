"""Monta o zip do Windows. Uso, na raiz do repositório: python3 pacote/windows/empacotar.py SAIDA.zip"""
import pathlib, sys, tempfile, zipfile
from textos import escrever
AQUI = pathlib.Path(__file__).resolve().parent
saida = pathlib.Path(sys.argv[1])
def crlf(t): return t.replace("\r\n", "\n").replace("\n", "\r\n").encode("utf-8")
with tempfile.TemporaryDirectory() as t:
    escrever(AQUI.parent.parent / "install.ps1", pathlib.Path(t, "install.ps1"))
    instalador = pathlib.Path(t, "install.ps1").read_bytes()
arquivos = {"install.ps1": instalador, "LICENSE.txt": crlf((AQUI.parent.parent / "LICENSE").read_text("utf-8"))}
for nome in ("install_windows.bat", "uninstall_windows.bat", "README.txt"):
    arquivos[nome] = crlf((AQUI / nome).read_text("utf-8"))
with zipfile.ZipFile(saida, "w") as z:
    for nome in sorted(arquivos):
        i = zipfile.ZipInfo("dst-server-turbo-windows/" + nome, (2026, 1, 1, 0, 0, 0))
        i.compress_type, i.external_attr, i.create_system = zipfile.ZIP_DEFLATED, 0o644 << 16, 3
        z.writestr(i, arquivos[nome], compresslevel=9)

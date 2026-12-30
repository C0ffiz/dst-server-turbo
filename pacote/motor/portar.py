"""Do primeiro port, de 29/12/2026, só para o servidor Linux. O de Windows e Linux juntos termina em ativar.py.
Porta só o servidor Linux do StarveJIT para um build novo do DST, com os verificadores do próprio projeto.
Os dois papéis de Windows usam o mesmo arquivo como origem e destino: ficam iguais e não entram na biblioteca do Linux.
Uso: portar.py REPO DE PARA PASTA_DE PASTA_PARA RELATORIO.json [--ativar]"""
import pathlib, sys
repo, de, para, pde, ppara, rel = sys.argv[1:7]
sys.path.insert(0, repo); sys.path.insert(0, repo + "/tools")
from tools.dst_build import cli, port
original = port.identify_known_build
port.identify_known_build = lambda img, role, repo=port.DEFAULT_REPO: None if role.startswith("windows") else original(img, role, repo=repo)
a = ["--repo", repo, "port", "--from", de, "--to", para, "--dst-dir", ppara, "--from-dst-dir", pde, "--json", rel]
raise SystemExit(cli.main(a + sys.argv[7:]))

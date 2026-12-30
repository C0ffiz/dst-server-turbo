"""Depois do port: exige que o relatório esteja aprovado, invalida os papéis de Windows do perfil novo e ativa."""
import json, pathlib, sys
repo, para, rel = sys.argv[1:4]
r = json.load(open(rel))
assert r["ready_to_activate"] is True and not r["unresolved_rvas"] and not r["verification_errors"] and not r["critical_semantic_changes"], "port não aprovado"
p = pathlib.Path(repo, "dst/builds", para, "build.json")
m = json.loads(p.read_text("utf-8"))
for i, papel in enumerate(("windows_server", "windows_client"), 1):
    m["roles"][papel].update(timestamp="0x%08x" % i, size_of_image="0x%08x" % (0x1000 * i), entry_point="0x%06x" % i, sha256="%064x" % i)
    m["roles"][papel].pop("alt_sha256", None)
p.write_text(json.dumps(m, indent=2) + "\n", "utf-8")
sys.path.insert(0, repo); sys.path.insert(0, repo + "/tools")
from tools.dst_build import cli
raise SystemExit(cli.main(["--repo", repo, "generate", "--build", para, "--set-active"]))

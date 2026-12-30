"""Ativa o perfil da 770015 depois do port, só se o que a ferramenta deixou para revisar for exatamente o que foi revisado à mão.
Uso: ativar.py REPO RASCUNHO RELATORIO.json SERVIDOR_WINDOWS_343050.exe [SERVIDOR_WINDOWS_322330.exe]

O que foi revisado, da 768999 para a 770015:
- linux_server, 4 erros p_bsw1..4: a mesma chamada a BitStream::Write com outra distância. Quem corrige é ajuste770015.py.
- windows_server vec_insert_n e vec_reserve, windows_client fn_anim_set_csbo: o corpo é igual e só muda o endereço de uma função
  chamada. As chamadas foram comparadas até três níveis abaixo, e também são iguais.
- phys_motion_vtbl: o StarveJIT 1.2.13 aponta, na 768999, 0x18 bytes antes da tabela de verdade, no servidor e no cliente. O atalho que
  a usa nunca vale, e o jogo segue o caminho normal. Aqui fica igual, de propósito. As tabelas de verdade da 770015 são 0x45c140
  (servidor) e 0x4d3c40 (cliente): a mesma em duas funções pareadas, com os três métodos iguais aos da 768999.
"""
import hashlib, json, pathlib, shutil, struct, sys
repo, rascunho, rel = map(pathlib.Path, sys.argv[1:4])
r = json.loads(rel.read_text("utf-8"))
assert [(u["role"], u["symbol"]) for u in r["unresolved_rvas"]] == [("windows_server", "engine.bullet.phys_motion_vtbl")], r["unresolved_rvas"]
assert len(r["verification_errors"]) == 8 and all("linux_engine" in e and "p_bsw" in e for e in r["verification_errors"]), r["verification_errors"]
criticos = {(c["role"], c["symbol"], c["old_rva"], c["new_rva"]) for c in r["critical_semantic_changes"]}
assert criticos == {("windows_server", "engine.spatial.vec_insert_n", "0x1377b0", "0x107460"), ("windows_server", "engine.spatial.vec_reserve", "0x14d900", "0x132140"),
                    ("windows_client", "engine.direct.fn_anim_set_csbo", "0x46c70", "0x47970")}, criticos
assert not r["contract_diffs"] and not r["layout_diffs"] and not r["luna_table_diffs"] and not r["layout_warnings"]
destino = repo / "dst/builds/770015"
if destino.exists(): shutil.rmtree(destino)
shutil.copytree(rascunho, destino)
f = destino / "bindings.json"
b = json.loads(f.read_text("utf-8"))
p = b["win64_engine_profiles"]
assert p["windows_server"]["bullet"]["phys_motion_vtbl"] == "0x45c2b8" and p["windows_client"]["bullet"]["phys_motion_vtbl"] == "0x4d3bd8"
p["windows_server"]["bullet"]["phys_motion_vtbl"], p["windows_client"]["bullet"]["phys_motion_vtbl"] = "0x45c128", "0x4d3c28"
f.write_text(json.dumps(b, indent=2) + "\n", "utf-8")
# O servidor dedicado (343050) e o que vem no jogo (322330) são o mesmo programa com assinaturas digitais diferentes.
if len(sys.argv) > 5:
    a, c = (pathlib.Path(x).read_bytes() for x in sys.argv[4:6])
    def sem_assinatura(x):
        e = struct.unpack_from("<I", x, 0x3c)[0]; o = e + 24
        tam = struct.unpack_from("<I", x, o + 112 + 8 * 4)[0]  # posição da assinatura no arquivo
        x = bytearray(x[:tam]); x[o + 64:o + 68] = bytes(4); x[o + 112 + 32:o + 112 + 40] = bytes(8)
        return bytes(x)
    assert sem_assinatura(a) == sem_assinatura(c), "não são o mesmo programa"
    g = destino / "build.json"
    m = json.loads(g.read_text("utf-8")); w = m["roles"]["windows_server"]
    assert w["sha256"] == hashlib.sha256(c).hexdigest()
    w["alt_sha256"] = [hashlib.sha256(a).hexdigest()]
    g.write_text(json.dumps(m, indent=2) + "\n", "utf-8")
sys.path.insert(0, str(repo)); sys.path.insert(0, str(repo / "tools"))
from tools.dst_build import cli
raise SystemExit(cli.main(["--repo", str(repo), "generate", "--build", "770015", "--set-active"]))

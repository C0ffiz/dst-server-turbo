"""Ajusta os 4 bytes de chamada que dependem da distância entre as funções. Confere contra o executável antes de gravar."""
import struct, sys
repo, exe = sys.argv[1:3]
f = repo + "/dst/opt/linux/17a_wake_pacing.inc"
t = open(f, encoding="utf-8").read()
b = open(exe, "rb").read()
fn, sites = 0x2f4d20, (0x3136d2, 0x31375c, 0x3137b1, 0x313820)
# segmentos ELF: endereço virtual -> posição no arquivo
ph, (sz, n) = struct.unpack_from("<Q", b, 32)[0], struct.unpack_from("<HH", b, 54)
seg = [struct.unpack_from("<IIQQQQQQ", b, ph + i * sz) for i in range(n)]
def ler(v, k):
    for tp, _, off, va, _, fs, _, _ in seg:
        if tp == 1 and va <= v < va + fs: return b[off + v - va:off + v - va + k]
novas = []
for i, s in enumerate(sites, 1):
    got = ler(s, 5)
    assert got[0] == 0xE8 and s + 5 + struct.unpack("<i", got[1:])[0] == fn, (hex(s), got.hex())
    novas.append("    static const uint8_t p_bsw%d[5] = { %s };" % (i, ",".join("0x%02x" % c for c in got)))
antigas = [l for l in t.split("\n") if l.strip().startswith("static const uint8_t p_bsw")]
assert len(antigas) == 4
bloco = "\n".join(antigas)
assert t.count(bloco) == 1
t = t.replace(bloco, "#if SJ_DST_TARGET_BUILD_NUM >= 770015\n" + "\n".join(novas) + "\n#else\n" + bloco + "\n#endif")
open(f, "w", encoding="utf-8", newline="\n").write(t)
print("ok"); print("\n".join(novas))

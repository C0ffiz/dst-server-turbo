"""Desenha o ícone do mod (arte/modicon.png), as quatro posições do ícone na tela (arte/painel_servidor.png) e a capa da
Oficina (oficina/capa.png). Precisa de Pillow e numpy. Os .tex saem dos PNG com arte/converter.mjs."""
import math
import os
import sys
from pathlib import Path

if os.environ.get("WW_PIL_DIR"):
    sys.path.insert(0, os.environ["WW_PIL_DIR"])
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

AQUI = Path(__file__).resolve().parent
N = 1024
OURO, OURO_CLARO, PRETO, MARFIM = (214, 163, 84), (244, 208, 140), (16, 12, 9), (240, 230, 208)
VERDE, AMARELO, VERMELHO = (112, 178, 82), (232, 178, 66), (205, 72, 58)
rng = np.random.default_rng(7)


def tremer(img, forca, grao):
    """Entorta um pouco cada traço, como desenho à mão."""
    a = np.asarray(img)
    h, w = a.shape[:2]
    def ruido():
        r = Image.fromarray((rng.random((grao, grao)) * 255).astype(np.uint8)).resize((w, h), Image.Resampling.BICUBIC)
        return np.asarray(r).astype(np.float32) / 127.5 - 1
    y, x = np.mgrid[0:h, 0:w]
    return Image.fromarray(a[(y + ruido() * forca).round().astype(int).clip(0, h - 1), (x + ruido() * forca).round().astype(int).clip(0, w - 1)])


def ponto(cx, cy, r, graus):
    return cx + r * math.cos(math.radians(graus)), cy - r * math.sin(math.radians(graus))


def engrenagem(d, cx, cy, r, dentes, cor, borda):
    for extra, c in ((borda, PRETO), (0, cor)):
        for i in range(dentes):
            g, m = 360 / dentes * i, 360 / dentes * .27
            d.polygon([ponto(cx, cy, r * .8, g - m * 1.5 - extra * .1), ponto(cx, cy, r * 1.22 + extra, g - m - extra * .06),
                       ponto(cx, cy, r * 1.22 + extra, g + m + extra * .06), ponto(cx, cy, r * .8, g + m * 1.5 + extra * .1)], fill=c)
        d.ellipse([cx - r - extra, cy - r - extra, cx + r + extra, cy + r + extra], fill=c)


def medidor(fundo=True, ponteiro=146, apagado=False):
    """ponteiro em graus: 180 é a esquerda, 90 em cima, 0 a direita. apagado = o servidor não mede"""
    img = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if fundo:
        d.rounded_rectangle([14, 14, N - 14, N - 14], 120, fill=PRETO)
        d.rounded_rectangle([40, 40, N - 40, N - 40], 100, fill=OURO)
        d.rounded_rectangle([72, 72, N - 72, N - 72], 78, fill=(47, 34, 23))
        d.rounded_rectangle([88, 88, N - 88, N - 88], 66, fill=(33, 24, 17))
    cx, cy, r, g = N / 2, N * .60, 340, 112
    caixa = [cx - r, cy - r, cx + r, cy + r]
    d.arc([cx - r - 24, cy - r - 24, cx + r + 24, cy + r + 24], 180 - 16, 360 + 16, fill=PRETO, width=g + 48)
    for ini, fim, cor in ((180 - 12, 180 + 66, VERDE), (180 + 72, 180 + 124, AMARELO), (180 + 130, 360 + 12, VERMELHO)):
        if apagado:
            cor = (118, 108, 96)
        d.arc(caixa, ini, fim, fill=cor, width=g)
        d.arc([cx - r + 14, cy - r + 14, cx + r - 14, cy + r - 14], ini + 2, fim - 2, fill=tuple(min(255, int(c * 1.18) + 12) for c in cor), width=22)
    a = ponteiro
    p, b1, b2 = ponto(cx, cy, r - 26, a), ponto(cx, cy, 46, a + 90), ponto(cx, cy, 46, a - 90)
    d.line([p, b1, b2, p], fill=PRETO, width=46, joint="curve")
    engrenagem(d, cx, cy, 118, 8, OURO, 26)
    d.polygon([p, b1, b2], fill=MARFIM)
    d.ellipse([cx - 66, cy - 66, cx + 66, cy + 66], fill=PRETO)
    d.ellipse([cx - 40, cy - 40, cx + 40, cy + 40], fill=OURO_CLARO)
    global rng
    rng = np.random.default_rng(7)  # todas as posições com o mesmo traço
    return tremer(img, 5, 14)


POSICOES = {"leve": 146, "puxado": 82, "pesado": 26, "apagado": 146}


def atlas():
    """As quatro posições numa imagem só, de 256 x 256, com o medidor ocupando a célula inteira."""
    folha = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    xml = ['<Atlas><Texture filename="painel_servidor.tex" /><Elements>']
    corte = medidor(False).getbbox()
    for i, (nome, graus) in enumerate(POSICOES.items()):
        m = medidor(False, graus, nome == "apagado").crop(corte)
        k = 124 / max(m.size)
        m = m.resize((round(m.width * k), round(m.height * k)), Image.Resampling.LANCZOS)
        x, y = i % 2 * 128, i // 2 * 128
        folha.alpha_composite(m, (x + (128 - m.width) // 2, y + (128 - m.height) // 2))
        # meio pixel para dentro, para a borda não pegar cor da vizinha; v conta de baixo para cima
        u1, u2, v1, v2 = (x + .5) / 256, (x + 127.5) / 256, 1 - (y + 127.5) / 256, 1 - (y + .5) / 256
        xml.append(f'<Element name="{nome}.tex" u1="{u1}" u2="{u2}" v1="{v1}" v2="{v2}" />')
    folha.save(AQUI / "painel_servidor.png")
    (AQUI.parent / "images/painel_servidor.xml").write_text("".join(xml) + "</Elements></Atlas>", "utf-8")


def main():
    icone = medidor()
    icone.resize((128, 128), Image.Resampling.LANCZOS).save(AQUI / "modicon.png")
    icone.resize((512, 512), Image.Resampling.LANCZOS).save(AQUI.parent / "oficina" / "capa.png")
    atlas()


if __name__ == "__main__":
    main()

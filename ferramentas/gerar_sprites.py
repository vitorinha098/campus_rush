"""
Gera os sprites em pixel art do Elemento 2 (assets/images/).
Os sprites livros.png, cadeira.png, credito*.png e impacto.png são do
Elemento 3 e não são gerados por este script.

(As funções sebentas() e moeda() ficaram como alternativa, mas não são usadas.)

Os desenhos são feitos pixel a pixel numa grelha pequena (ex.: 16x24) e depois
ampliados 4x sem suavização (nearest neighbour), para manter o aspeto retro.
O contorno escuro é calculado automaticamente à volta de cada forma.

Paleta: "Sweetie 16" (GrafxKid, uso livre) + 3 tons de pele/cabelo.

Correr:  python ferramentas/gerar_sprites.py
Requer:  pip install pillow
"""

from pathlib import Path

from PIL import Image

ESCALA = 4
SAIDA = Path(__file__).resolve().parent.parent / "assets" / "images"

# ---------------------------------------------------------------- paleta
P = {
    "contorno": (26, 28, 44),
    "roxo": (93, 39, 93),
    "vermelho": (177, 62, 83),
    "laranja": (239, 125, 87),
    "amarelo": (255, 205, 117),
    "verde_claro": (167, 240, 112),
    "verde": (56, 183, 100),
    "verde_escuro": (37, 113, 121),
    "azul_escuro": (41, 54, 111),
    "azul": (59, 93, 201),
    "azul_claro": (65, 166, 246),
    "ciano": (115, 239, 247),
    "branco": (244, 244, 244),
    "cinza_claro": (148, 176, 194),
    "cinza": (86, 108, 134),
    "cinza_escuro": (51, 60, 87),
    "pele": (244, 192, 154),
    "pele_sombra": (212, 141, 106),
    "cabelo": (107, 62, 46),
    "cabelo_brilho": (150, 95, 70),
    "madeira": (133, 76, 48),
    "madeira_clara": (180, 112, 70),
    "madeira_escura": (90, 50, 35),
}


class Tela:
    """Grelha de píxeis com primitivas simples."""

    def __init__(self, largura, altura):
        self.l, self.a = largura, altura
        self.px = [[None] * largura for _ in range(altura)]

    def ponto(self, x, y, cor):
        if 0 <= x < self.l and 0 <= y < self.a:
            self.px[y][x] = P[cor] if isinstance(cor, str) else cor

    def ret(self, x0, y0, x1, y1, cor):
        """Retângulo preenchido, limites inclusivos."""
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.ponto(x, y, cor)

    def elipse(self, cx, cy, rx, ry, cor):
        for y in range(self.a):
            for x in range(self.l):
                if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1:
                    self.ponto(x, y, cor)

    def contorno(self, cor="contorno"):
        """Pinta de escuro os píxeis vazios encostados (4 vizinhos) a uma forma."""
        novos = []
        for y in range(self.a):
            for x in range(self.l):
                if self.px[y][x] is not None:
                    continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < self.l and 0 <= ny < self.a and self.px[ny][nx] not in (None, P[cor]):
                        novos.append((x, y))
                        break
        for x, y in novos:
            self.px[y][x] = P[cor]
        return self

    def imagem(self):
        img = Image.new("RGBA", (self.l, self.a), (0, 0, 0, 0))
        for y in range(self.a):
            for x in range(self.l):
                if self.px[y][x] is not None:
                    img.putpixel((x, y), self.px[y][x] + (255,))
        return img.resize((self.l * ESCALA, self.a * ESCALA), Image.NEAREST)


def folha(frames, nome):
    """Junta várias telas numa spritesheet horizontal e grava."""
    imgs = [f.imagem() for f in frames]
    w, h = imgs[0].size
    out = Image.new("RGBA", (w * len(imgs), h), (0, 0, 0, 0))
    for i, im in enumerate(imgs):
        out.paste(im, (i * w, 0))
    out.save(SAIDA / nome)
    return out


# ================================================================ ESTUDANTE
# Vista de cima/costas (corre para cima do ecrã). Grelha 18x24.
# Frames: 0-3 corrida, 4 salto, 5 tropeção.

def estudante(pernas, bracos, olhar_cima=False, estrelas=False):
    t = Tela(18, 24)
    cx = 9

    # Pernas: (topo, fundo) de cada perna. Perna "levantada" é mais curta.
    for x0, fundo in ((cx - 3, pernas[0]), (cx + 1, pernas[1])):
        t.ret(x0, 16, x0 + 1, fundo - 2, "azul_escuro")
        t.ret(x0, fundo - 1, x0 + 1, fundo, "branco")  # sapatilhas
        t.ponto(x0 + 1, fundo, "cinza_claro")

    # Calções/anca
    t.ret(cx - 4, 15, cx + 3, 16, "azul_escuro")

    # Braços (mangas + mão). bracos = (y_mao_esq, y_mao_dir)
    for x0, ymao in ((cx - 7, bracos[0]), (cx + 5, bracos[1])):
        topo = min(9, ymao - 3)
        t.ret(x0, topo, x0 + 1, ymao - 1, "azul")
        t.ret(x0, ymao, x0 + 1, ymao + 1, "pele")

    # Tronco (camisola com capuz)
    t.ret(cx - 5, 8, cx + 4, 15, "azul")
    t.ret(cx - 5, 15, cx + 4, 15, "azul_escuro")

    # Mochila
    t.ret(cx - 3, 9, cx + 2, 14, "laranja")
    t.ret(cx - 3, 9, cx + 2, 10, "vermelho")  # aba
    t.ret(cx - 2, 12, cx + 1, 13, "vermelho")  # bolso
    t.ponto(cx - 1, 12, "amarelo")  # fecho
    t.ret(cx - 4, 8, cx - 4, 9, "cinza_escuro")  # alças
    t.ret(cx + 3, 8, cx + 3, 9, "cinza_escuro")

    # Capuz caído
    t.ret(cx - 3, 7, cx + 2, 8, "azul_escuro")

    # Cabeça (de costas: quase só cabelo) + orelhas
    t.elipse(cx, 4, 4, 4, "cabelo")
    t.ret(cx - 2, 1, cx, 1, "cabelo_brilho")
    t.ponto(cx - 3, 2, "cabelo_brilho")
    t.ponto(cx - 4, 4, "pele")
    t.ponto(cx + 3, 4, "pele")
    if olhar_cima:
        t.ret(cx - 2, 6, cx + 1, 6, "pele_sombra")  # nuca visível

    t.contorno()

    if estrelas:  # tonto depois de tropeçar
        for x, y in ((2, 1), (15, 0), (16, 3)):
            t.ponto(x, y, "amarelo")
    return t


def gerar_estudante():
    frames = [
        estudante(pernas=(19, 22), bracos=(14, 11)),  # perna esq. levantada
        estudante(pernas=(22, 22), bracos=(13, 12)),
        estudante(pernas=(22, 19), bracos=(11, 14)),  # perna dir. levantada
        estudante(pernas=(22, 22), bracos=(12, 13)),
        estudante(pernas=(19, 19), bracos=(7, 7), olhar_cima=True),  # salto
        estudante(pernas=(22, 20), bracos=(9, 15), estrelas=True),  # tropeção
    ]
    return folha(frames, "estudante.png")


# ================================================================ OBSTÁCULOS

def poca():
    t = Tela(16, 10)
    t.elipse(8, 5, 8, 4.6, "azul")
    t.elipse(8, 5.2, 6.5, 3.4, "azul_claro")
    t.ret(4, 3, 6, 3, "ciano")
    t.ret(10, 6, 11, 6, "ciano")
    t.ponto(12, 3, "branco")
    return t


def sebentas():
    t = Tela(14, 13)
    livros = [(1, 9, "verde", 0), (0, 5, "vermelho", 1), (2, 1, "azul", 0)]
    for x0, y0, cor, d in livros:
        t.ret(x0 + d, y0, x0 + d + 11, y0 + 3, cor)
        t.ret(x0 + d + 1, y0 + 1, x0 + d + 10, y0 + 1, "branco")  # páginas
        t.ret(x0 + d, y0, x0 + d, y0 + 3, "contorno")  # lombada
    t.contorno()
    return t


def sinal():
    t = Tela(12, 16)
    for y in range(1, 14):
        meia = (y + 1) // 2
        t.ret(6 - meia, y, 5 + meia, y, "amarelo")
    t.ret(0, 14, 11, 14, "laranja")
    # ponto de exclamação
    t.ret(5, 4, 6, 9, "contorno")
    t.ret(5, 11, 6, 12, "contorno")
    t.contorno()
    return t


def colega(passo):
    """Colega de frente (vem na nossa direção), distraído ao telemóvel."""
    t = Tela(16, 22)
    cx = 8
    pe_esq, pe_dir = (20, 18) if passo == 0 else (18, 20)
    for x0, fundo in ((cx - 3, pe_esq), (cx + 1, pe_dir)):
        t.ret(x0, 14, x0 + 1, fundo - 1, "cinza_escuro")
        t.ret(x0, fundo, x0 + 1, fundo, "contorno")
    t.ret(cx - 5, 7, cx + 4, 14, "roxo")
    t.ret(cx - 5, 14, cx + 4, 14, "vermelho")
    # braços dobrados a segurar o telemóvel
    t.ret(cx - 6, 8, cx - 6, 11, "roxo")
    t.ret(cx + 5, 8, cx + 5, 11, "roxo")
    t.ret(cx - 2, 10, cx + 1, 12, "pele")
    t.ret(cx - 1, 9, cx, 11, "contorno")
    t.ponto(cx - 1, 10, "ciano")  # ecrã
    t.ponto(cx, 10, "ciano")
    # cabeça a olhar para baixo
    t.elipse(cx, 3.5, 4, 3.8, "pele")
    t.ret(cx - 4, 0, cx + 3, 2, "contorno")
    t.ret(cx - 3, 0, cx + 2, 1, "cabelo")
    t.ret(cx - 2, 4, cx - 2, 4, "contorno")  # olhos para baixo
    t.ret(cx + 1, 4, cx + 1, 4, "contorno")
    t.contorno()
    return t


def carrinho():
    t = Tela(18, 14)
    t.ret(1, 4, 14, 10, "cinza")
    t.ret(1, 4, 14, 4, "cinza_claro")
    t.ret(3, 5, 8, 9, "azul")  # balde
    t.ret(4, 6, 7, 7, "azul_claro")
    t.ret(10, 0, 11, 9, "amarelo")  # cabo da esfregona
    t.ret(9, 9, 12, 10, "branco")
    for x in (2, 13):
        t.ret(x, 11, x + 1, 12, "contorno")
    t.contorno()
    return t


def moeda(largura):
    """Moeda ECTS a girar: largura 10, 6, 2, 6."""
    t = Tela(12, 12)
    cx = 6
    if largura <= 2:
        t.ret(cx - 1, 1, cx, 10, "laranja")
    else:
        t.elipse(cx, 6, largura / 2, 5, "laranja")
        t.elipse(cx - 0.4, 5.8, largura / 2 - 1, 4, "amarelo")
        if largura >= 8:  # letra E
            t.ret(cx - 2, 3, cx - 2, 8, "laranja")
            for y in (3, 5, 8):
                t.ret(cx - 2, y, cx + 1, y, "laranja")
        else:
            t.ret(cx - 1, 3, cx - 1, 8, "branco")
    t.contorno()
    return t


def porta():
    t = Tela(28, 18)
    t.ret(0, 6, 27, 17, "madeira_escura")  # parede/aro
    t.ret(8, 6, 19, 17, "madeira")
    t.ret(13, 6, 14, 17, "madeira_escura")  # porta dupla
    t.ret(10, 8, 11, 12, "madeira_clara")
    t.ret(16, 8, 17, 12, "madeira_clara")
    t.ponto(12, 12, "amarelo")
    t.ponto(15, 12, "amarelo")
    t.ret(7, 0, 20, 4, "verde")  # placa "SALA" (o texto é desenhado no jogo)
    t.ret(8, 1, 19, 3, "verde_claro")
    t.contorno()
    return t


# ================================================================ CENÁRIOS
# Chão 16x16 (repete-se a descer) e bermas 8x16 (lados da pista).

def chao(nivel):
    t = Tela(16, 16)
    if nivel == 1:  # Pátio: calçada portuguesa
        t.ret(0, 0, 15, 15, "cinza_claro")
        for y in range(0, 16, 4):
            off = 2 if (y // 4) % 2 else 0
            for x in range(-4, 16, 4):
                t.ret(x + off, y, x + off + 2, y + 2, "branco")
        t.ret(5, 9, 6, 10, "cinza_escuro")  # pedra preta solta (padrão)
    elif nivel == 2:  # Corredores: linóleo em xadrez
        for y in range(16):
            for x in range(16):
                t.ponto(x, y, "branco" if (x // 8 + y // 8) % 2 == 0 else "cinza_claro")
        t.ponto(3, 3, "cinza")
        t.ponto(12, 11, "branco")
    elif nivel == 3:  # Anfiteatro: alcatifa vermelha
        t.ret(0, 0, 15, 15, "vermelho")
        for y in range(0, 16, 2):
            for x in range((y // 2) % 2, 16, 4):
                t.ponto(x, y, "roxo")
    elif nivel == 4:  # Biblioteca: parquet
        for y in range(16):
            for x in range(16):
                bloco = ((x // 4) + (y // 8)) % 2
                t.ponto(x, y, "madeira" if bloco else "madeira_clara")
        for x in range(0, 16, 4):
            t.ret(x, 0, x, 15, "madeira_escura")
    else:  # Exames: chão escuro de sala com linhas de aviso
        t.ret(0, 0, 15, 15, "cinza_escuro")
        for y in range(0, 16, 8):
            t.ret(0, y, 15, y, "cinza")
        t.ponto(4, 4, "vermelho")
        t.ponto(11, 12, "vermelho")
    return t


def berma(nivel):
    t = Tela(8, 16)
    if nivel == 1:  # relva com flores
        t.ret(0, 0, 7, 15, "verde")
        for x, y in ((1, 2), (5, 6), (2, 11), (6, 14)):
            t.ponto(x, y, "verde_claro")
        t.ponto(4, 3, "amarelo")
        t.ponto(1, 8, "vermelho")
    elif nivel == 2:  # cacifos
        t.ret(0, 0, 7, 15, "azul_claro")
        t.ret(0, 0, 0, 15, "azul")
        t.ret(0, 7, 7, 8, "azul")
        t.ret(5, 3, 5, 4, "cinza_escuro")
        t.ret(5, 11, 5, 12, "cinza_escuro")
    elif nivel == 3:  # filas de cadeiras
        t.ret(0, 0, 7, 15, "cinza_escuro")
        for y in (1, 9):
            t.ret(1, y, 6, y + 5, "roxo")
            t.ret(1, y, 6, y + 1, "vermelho")
    elif nivel == 4:  # estantes com livros
        t.ret(0, 0, 7, 15, "madeira_escura")
        cores = ["vermelho", "verde", "azul", "amarelo", "roxo", "laranja"]
        for i, y in enumerate((1, 9)):
            for x in range(1, 7):
                t.ret(x, y, x, y + 5, cores[(x + i * 2) % len(cores)])
    else:  # mesas de exame
        t.ret(0, 0, 7, 15, "cinza")
        t.ret(1, 2, 6, 6, "madeira_clara")
        t.ret(2, 3, 4, 5, "branco")  # enunciado
        t.ret(1, 10, 6, 14, "madeira_clara")
        t.ret(3, 11, 5, 13, "branco")
    return t


# ================================================================ main

def main():
    SAIDA.mkdir(parents=True, exist_ok=True)
    gerar_estudante()
    folha([poca()], "poca.png")
    folha([sinal()], "sinal.png")
    folha([colega(0), colega(1)], "colega.png")
    folha([carrinho()], "carrinho.png")
    folha([porta()], "porta.png")
    for n in range(1, 6):
        folha([chao(n)], f"chao_{n}.png")
        folha([berma(n)], f"berma_{n}.png")
    print("Sprites gerados em", SAIDA)


if __name__ == "__main__":
    main()

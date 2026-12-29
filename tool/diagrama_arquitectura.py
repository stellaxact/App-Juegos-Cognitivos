"""Genera docs/img/arquitectura.svg con trazo a mano, estilo Excalidraw.

Uso, desde la raíz del repositorio: python tool/diagrama_arquitectura.py
"""
import math
import random
from html import escape

random.seed(7)
TINTA, ACENTO, GRIS = "#1e1e1e", "#6d4aff", "#8a8a94"
ANCHO, ALTO = 1240, 1015
W, H = 210, 136  # tamaño de las cajas
out = []


def j(n=1.6):
    return random.uniform(-n, n)


def trazo(d, color=TINTA, grosor=1.7, extra=""):
    out.append(f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{grosor}" '
               f'stroke-linecap="round" stroke-linejoin="round" {extra}/>')


def linea(x1, y1, x2, y2, color=TINTA, grosor=1.7, extra="", pasadas=2, n=1.4):
    for _ in range(pasadas):
        mx, my = (x1 + x2) / 2 + j(n), (y1 + y2) / 2 + j(n)
        trazo(f"M{x1+j(n):.1f} {y1+j(n):.1f}Q{mx:.1f} {my:.1f} {x2+j(n):.1f} {y2+j(n):.1f}",
              color, grosor, extra)


def poli(puntos, color=TINTA, grosor=1.6, cerrar=False, n=.7):
    if cerrar:
        puntos = puntos + puntos[:1]
    for a, b in zip(puntos, puntos[1:]):
        linea(*a, *b, color, grosor, pasadas=1, n=n)


def elipse(cx, cy, rx, ry, color=TINTA, grosor=1.6, a0=0, a1=360):
    p = [(cx + (rx + j(.5)) * math.cos(math.radians(a)), cy + (ry + j(.5)) * math.sin(math.radians(a)))
         for a in range(a0, a1 + 1, 15)]
    trazo("M" + "L".join(f"{x:.1f} {y:.1f}" for x, y in p), color, grosor)


def texto(x, y, t, tam=17, color=TINTA, peso=400, fondo=False):
    halo = ' stroke="#fff" stroke-width="7" stroke-linejoin="round" paint-order="stroke"' if fondo else ""
    out.append(f'<text x="{x}" y="{y}" font-size="{tam}" font-weight="{peso}" fill="{color}" '
               f'text-anchor="middle"{halo}>{escape(t)}</text>')


def caja(cx, cy, titulo, sub, icono, acento=False, pendiente=False):
    color = ACENTO if acento else GRIS if pendiente else TINTA
    x, y, r = cx - W / 2, cy - H / 2, 14
    if acento:
        ident = f"c{int(cx)}{int(cy)}"
        out.append(f'<clipPath id="{ident}"><rect x="{x}" y="{y}" width="{W}" height="{H}" rx="{r}"/></clipPath>'
                   f'<rect x="{x}" y="{y}" width="{W}" height="{H}" rx="{r}" fill="#f3f0ff"/>'
                   f'<g clip-path="url(#{ident})" opacity=".28">')
        for k in range(-H, W, 9):
            linea(x + k, y + H, x + k + H, y, ACENTO, 1, pasadas=1)
        out.append("</g>")
    for _ in range(2):
        a = [j() for _ in range(8)]
        trazo(f"M{x+r+a[0]:.1f} {y+a[1]:.1f}L{x+W-r:.1f} {y+a[2]:.1f}Q{x+W+a[3]:.1f} {y:.1f} {x+W+a[3]:.1f} {y+r:.1f}"
              f"L{x+W+a[4]:.1f} {y+H-r:.1f}Q{x+W:.1f} {y+H+a[5]:.1f} {x+W-r:.1f} {y+H+a[5]:.1f}"
              f"L{x+r:.1f} {y+H+a[6]:.1f}Q{x+a[7]:.1f} {y+H:.1f} {x+a[7]:.1f} {y+H-r:.1f}"
              f"L{x+a[0]:.1f} {y+r:.1f}Q{x:.1f} {y+a[1]:.1f} {x+r+a[0]:.1f} {y+a[1]:.1f}",
              color, 1.9, 'stroke-dasharray="9 7"' if pendiente else "")
    icono(cx, cy - 32, color)
    for dx, t, tam, peso, c in ((0, titulo, 18, 700, TINTA), (22, sub, 15, 400, "#55555f")):
        halo = ' stroke="#f3f0ff" stroke-width="6" stroke-linejoin="round" paint-order="stroke"' if acento else ""
        out.append(f'<text x="{cx}" y="{cy+24+dx}" font-size="{tam}" font-weight="{peso}" fill="{c}" '
                   f'text-anchor="middle"{halo}>{escape(t)}</text>')


def flecha(x1, y1, x2, y2, rotulo="", curva=0, pos=.5, dx=0, dy=0, pendiente=False, doble=False):
    largo = math.hypot(x2 - x1, y2 - y1)
    cx = (x1 + x2) / 2 - (y2 - y1) / largo * curva
    cy = (y1 + y2) / 2 + (x2 - x1) / largo * curva
    color = GRIS if pendiente else TINTA
    for _ in range(2):
        trazo(f"M{x1+j():.1f} {y1+j():.1f}Q{cx+j(2):.1f} {cy+j(2):.1f} {x2:.1f} {y2:.1f}", color, 1.8,
              'stroke-dasharray="8 7"' if pendiente else "")
    for px, py in ((x2, y2), (x1, y1))[:2 if doble else 1]:
        a = math.atan2(py - cy, px - cx)
        for g in (-.45, .45):
            linea(px, py, px - 15 * math.cos(a + g), py - 15 * math.sin(a + g), color, 1.9, n=.6)
    if rotulo:
        t = pos
        bx = (1 - t) ** 2 * x1 + 2 * t * (1 - t) * cx + t * t * x2 + dx
        by = (1 - t) ** 2 * y1 + 2 * t * (1 - t) * cy + t * t * y2 + dy
        texto(bx, by, rotulo, 15, "#3a3a44", fondo=True)


# Iconos -------------------------------------------------------------------
def i_ventana(x, y, c):
    poli([(x-24, y-17), (x+24, y-17), (x+24, y+17), (x-24, y+17)], c, cerrar=True)
    linea(x-24, y-8, x+24, y-8, c, 1.5, pasadas=1, n=.5)
    for k in (-18, -12, -6):
        elipse(x + k, y - 12.5, 1.3, 1.3, c, 1.2)


def i_mando(x, y, c):
    trazo(f"M{x-15} {y-13}Q{x} {y-9} {x+15} {y-13}Q{x+27} {y-12} {x+29} {y+9}Q{x+28} {y+20} {x+18} {y+13}"
          f"L{x+11} {y+6}Q{x} {y+8} {x-11} {y+6}L{x-18} {y+13}Q{x-28} {y+20} {x-29} {y+9}"
          f"Q{x-27} {y-12} {x-15} {y-13}", c, 1.9)
    linea(x-18, y-2, x-8, y-2, c, 1.7, pasadas=1, n=.3)
    linea(x-13, y-7, x-13, y+3, c, 1.7, pasadas=1, n=.3)
    elipse(x+10, y+1, 2, 2, c)
    elipse(x+17, y-5, 2, 2, c)


def i_monedas(x, y, c):
    for k in (12, 5, -2):
        elipse(x-9, y+k, 15, 5.5, c, 1.5, 0, 180)
    elipse(x-9, y-9, 15, 5.5, c, 1.5)
    linea(x-24, y-9, x-24, y+12, c, 1.5, pasadas=1, n=.4)
    linea(x+6, y-9, x+6, y+12, c, 1.5, pasadas=1, n=.4)
    elipse(x+18, y+6, 11, 11, c, 1.6)
    linea(x+18, y+1, x+18, y+11, c, 1.5, pasadas=1, n=.3)


def i_copa(x, y, c):
    trazo(f"M{x-13} {y-18}L{x+13} {y-18}Q{x+13} {y+4} {x} {y+6}Q{x-13} {y+4} {x-13} {y-18}", c, 1.8)
    trazo(f"M{x-13} {y-13}Q{x-25} {y-13} {x-10} {y+1}M{x+13} {y-13}Q{x+25} {y-13} {x+10} {y+1}", c, 1.6)
    linea(x, y+6, x, y+14, c, 1.7, pasadas=1, n=.4)
    linea(x-11, y+16, x+11, y+16, c, 1.8, n=.5)


def i_estrella(x, y, c):
    p = []
    for k in range(10):
        r, a = (21 if k % 2 == 0 else 9), math.radians(-90 + 36 * k)
        p.append((x + r * math.cos(a), y + 1 + r * math.sin(a)))
    poli(p, c, 1.8, True, .5)


def i_peon(x, y, c):
    elipse(x, y-11, 7.5, 7.5, c, 1.8)
    trazo(f"M{x-7} {y-2}L{x+7} {y-2}M{x-4} {y-1}Q{x-4} {y+8} {x-11} {y+13}L{x+11} {y+13}Q{x+4} {y+8} {x+4} {y-1}", c, 1.8)
    linea(x-14, y+18, x+14, y+18, c, 1.8, n=.5)


def i_senal(x, y, c):
    for r in (9, 18, 27):
        elipse(x, y+13, r, r, c, 1.8, 225, 315)
    elipse(x, y+13, 2, 2, c, 2.2)


def i_disco(x, y, c):
    elipse(x, y-13, 19, 6, c, 1.7)
    for k in (-3, 7, 16):
        elipse(x, y+k, 19, 6, c, 1.6, 0, 180)
    linea(x-19, y-13, x-19, y+16, c, 1.7, pasadas=1, n=.4)
    linea(x+19, y-13, x+19, y+16, c, 1.7, pasadas=1, n=.4)


def i_nube(x, y, c):
    trazo(f"M{x-18} {y+13}Q{x-32} {y+11} {x-28} {y-1}Q{x-24} {y-9} {x-15} {y-6}Q{x-11} {y-21} {x+4} {y-18}"
          f"Q{x+15} {y-15} {x+15} {y-6}Q{x+29} {y-7} {x+29} {y+4}Q{x+28} {y+13} {x+17} {y+13}Z", c, 1.9)


def i_persona(x, y, c):
    elipse(x, y-9, 9, 9, c, 1.8)
    trazo(f"M{x-19} {y+18}Q{x-19} {y+4} {x} {y+4}Q{x+19} {y+4} {x+19} {y+18}Z", c, 1.8)


def i_llama(x, y, c):
    trazo(f"M{x-2} {y-23}Q{x+17} {y-7} {x+16} {y+6}Q{x+15} {y+20} {x} {y+20}Q{x-16} {y+20} {x-16} {y+5}"
          f"Q{x-15} {y-3} {x-9} {y-9}Q{x-6} {y-2} {x-2} {y-3}Q{x+2} {y-12} {x-2} {y-23}Z", c, 1.9)
    trazo(f"M{x-6} {y+19}Q{x-8} {y+9} {x+1} {y+3}Q{x+9} {y+11} {x+6} {y+19}", c, 1.6)


def i_servidor(x, y, c):
    for k in (-18, 2):
        poli([(x-23, y+k), (x+23, y+k), (x+23, y+k+16), (x-23, y+k+16)], c, 1.7, True)
        elipse(x-15, y+k+8, 2, 2, c)
        linea(x-3, y+k+8, x+16, y+k+8, c, 1.5, pasadas=1, n=.4)


# Dibujo -------------------------------------------------------------------
C1, C2, C3, C4 = 135, 445, 775, 1105
F0, F1, F2, F3 = 240, 455, 670, 885
out.append(f'<text x="{ANCHO/2}" y="66" font-size="38" font-weight="800" text-anchor="middle" fill="{TINTA}">'
           f'Arquitectura de <tspan fill="{ACENTO}">Númina</tspan></text>')

elipse(C1, F1-38, 13, 13, grosor=1.9)
trazo(f"M{C1-24} {F1+12}Q{C1-24} {F1-18} {C1} {F1-18}Q{C1+24} {F1-18} {C1+24} {F1+12}Z", grosor=1.9)
texto(C1, F1+38, "Jugador", 17, peso=700)
flecha(C1, F1+52, C1, F2-H/2-8, "toca y juega", pos=.42)

caja(C2, F0, "Cuenta", "opcional: Google o correo", i_persona)
caja(C3, F0, "Sincronización", "dispositivo y nube", i_nube)
caja(C4, F0, "Firebase", "cuentas y Firestore", i_llama)
caja(C1, F2, "Pantallas", "web, Windows y Android", i_ventana)
caja(C2, F1, "Tienda y anuncios", "adornos y desbloqueos", i_monedas)
caja(C2, F2, "14 juegos", "20 niveles y 51 retos", i_mando, acento=True)
caja(C2, F3, "Comunidad", "Top mundial y 1 vs 1", i_copa)
caja(C3, F1, "Progreso", "XP, niveles, monedas", i_estrella, acento=True)
caja(C3, F2, "Motor de ajedrez", "reglas, bots, puzzles", i_peon)
caja(C3, F3, "Conexión", "cuenta anónima", i_senal)
caja(C4, F1, "Datos guardados", "en el dispositivo", i_disco)
caja(C4, F3, "Servidor", "pendiente", i_servidor, pendiente=True)

m = W / 2 + 8
flecha(C1+m, F2-52, C2-m, F0+34, curva=-14)
flecha(C2+60, F0-H/2-8, C4-60, F0-H/2-8, "inicia sesión", curva=-62)
flecha(C2+m, F0, C3-m, F0, "jugador", dy=-12)
flecha(C3+m, F0, C4-m, F0, "guarda", dy=-12, doble=True)
flecha(C3, F1-H/2-8, C3, F0+H/2+8, "copia y recupera", doble=True, dy=5)
flecha(C1+m, F2-32, C2-m, F1+30, curva=-18)
flecha(C1+m, F2, C2-m, F2)
flecha(C1+m, F2+32, C2-m, F3-30, curva=18)
flecha(C2+m, F1, C3-m, F1, "monedas", dy=-12)
flecha(C2+m, F2-32, C3-m, F1+38, "premios", curva=16)
flecha(C2+m, F2, C3-m, F2, "ajedrez", dy=26)
flecha(C2+m, F3-32, C3-m, F2+38, "partidas", curva=16)
flecha(C2+m, F3, C3-m, F3, "en línea", dy=26)
flecha(C3+m, F1, C4-m, F1, "guarda", dy=-12)
flecha(C3+m, F3-34, C3+m, F1+40, "sincroniza", curva=95)
flecha(C3+m, F3, C4-m, F3, "WebSocket", dy=28, pendiente=True)

svg = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {ANCHO} {ALTO}" role="img" '
       f'font-family="Helvetica Neue, Helvetica, Arial, sans-serif"><title>Arquitectura de Númina</title>'
       f'<rect width="{ANCHO}" height="{ALTO}" rx="18" fill="#fff"/>' + "\n".join(out) + "</svg>\n")
with open("docs/img/arquitectura.svg", "w", encoding="utf8", newline="\n") as f:
    f.write(svg)

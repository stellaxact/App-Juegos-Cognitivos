"""Genera el icono de Númina para Android: una N hecha de nodos conectados.

Uso, desde la raíz del repositorio: python tool/icono_android.py (necesita Pillow)
"""
from pathlib import Path

from PIL import Image, ImageDraw

RES = Path("android/app/src/main/res")
FONDO = "#0F1220"
CLARO, OSCURO = (0x8B, 0xF5, 0xE6), (0x1F, 0x9A, 0x93)
NODOS = [(38, 71), (38, 37), (70, 71), (70, 37)]  # sobre un lienzo de 108
TRAZO, RADIO = 7, 6.5


def dibuja(lado, margen=0.0, redondo=False):
    """Icono de `lado` px. `margen` recorta el lienzo de 108 por cada borde."""
    n = lado * 4  # se dibuja a 4x para suavizar los bordes
    e = n / (108 - 2 * margen)
    p = [((x - margen) * e, (y - margen) * e) for x, y in NODOS]
    mascara = Image.new("L", (n, n))
    d = ImageDraw.Draw(mascara)
    d.line(p, fill=255, width=round(TRAZO * e), joint="curve")
    for x, y in p:
        r = RADIO * e
        d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    tono = Image.linear_gradient("L").resize((n, n))
    canales = [tono.point([round(a + (b - a) * k / 255) for k in range(256)])
               for a, b in zip(CLARO, OSCURO)]
    img = Image.new("RGBA", (n, n))
    fondo = ImageDraw.Draw(img)
    if redondo:
        fondo.rounded_rectangle((0, 0, n - 1, n - 1), n * .22, fill=FONDO)
    else:
        fondo.rectangle((0, 0, n, n), fill=FONDO)
    img.paste(Image.merge("RGB", canales), (0, 0), mascara)
    return img.resize((lado, lado), Image.LANCZOS)


for carpeta, lado in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
    dibuja(lado, 18, True).save(RES / f"mipmap-{carpeta}/ic_launcher.png", optimize=True)

circulos = "".join(
    f"M{x - RADIO},{y}a{RADIO},{RADIO} 0,1 1,{2 * RADIO} 0a{RADIO},{RADIO} 0,1 1,{-2 * RADIO} 0z"
    for x, y in NODOS)
linea = "M" + "L".join(f"{x},{y}" for x, y in NODOS)
color = "#{:02X}{:02X}{:02X}"


def degradado(atributo):
    return f"""        <aapt:attr name="android:{atributo}">
            <gradient android:type="linear" android:startX="54" android:startY="30"
                android:endX="54" android:endY="78"
                android:startColor="{color.format(*CLARO)}" android:endColor="{color.format(*OSCURO)}"/>
        </aapt:attr>"""


ficheros = {
    "drawable/ic_launcher_foreground.xml": f"""<?xml version="1.0" encoding="utf-8"?>
<!-- Generado por tool/icono_android.py -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:aapt="http://schemas.android.com/aapt"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <path android:pathData="{linea}" android:strokeWidth="{TRAZO}"
        android:strokeLineJoin="round" android:strokeLineCap="round">
{degradado("strokeColor")}
    </path>
    <path android:pathData="{circulos}">
{degradado("fillColor")}
    </path>
</vector>
""",
    "mipmap-anydpi-v26/ic_launcher.xml": """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/fondo"/>
    <foreground android:drawable="@drawable/ic_launcher_foreground"/>
</adaptive-icon>
""",
    "values/colors.xml": f"""<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="fondo">{FONDO}</color>
</resources>
""",
}
for ruta, contenido in ficheros.items():
    (RES / ruta).parent.mkdir(exist_ok=True)
    (RES / ruta).write_text(contenido, encoding="utf8", newline="\n")

if __name__ == "__main__":
    import sys
    if len(sys.argv) > 1:  # vista previa opcional
        dibuja(432, 18, True).save(sys.argv[1])

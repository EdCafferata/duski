#!/usr/bin/env python3
"""Maakt de 1.6-store-screenshots: ruwe schermen (schiet.sh) + nachtelijke achtergrond + koptekst.
Uit: AppStore/1.6/<iphone-6.9|ipad-13>/<taal>/0N.png  (iPhone 1320x2868, iPad 2064x2752)
en Android/Play: AppStore/1.6/play/<taal>/0N.png (1080x2160, van de iPhone-set)."""
import os, random
from PIL import Image, ImageDraw, ImageFont, ImageFilter

HIER = os.path.dirname(os.path.abspath(__file__))
TOP, ONDER = (18, 22, 58), (45, 35, 95)
LATIJN = "/System/Library/Fonts/SFNSRounded.ttf"
JA_ZWAAR, JA_LICHT = "/System/Library/Fonts/ヒラギノ角ゴシック W8.ttc", "/System/Library/Fonts/ヒラギノ角ゴシック W4.ttc"

T = {  # per scène: koptekst | ondertitel
 "nl": ["499 rustgevende geluiden|12 rijen: regen, water, natuur, muziek en meer", "Slaap sneller in|Eén tik: een mix voor jouw leeftijd",
        "Veilig voor je baby|Begrensd volume en baarmoedergeluiden", "Vind elk geluid|Zoek op naam, in elke taal",
        "Je favorieten bovenaan|Houd een geluid ingedrukt om het te bewaren", "Eerst even luisteren|30 seconden voorproef van elk geluid",
        "Sleeptimer|Dooft zacht uit terwijl je slaapt", "Voor elke leeftijd|Van baby tot 65+"],
 "en": ["499 soothing sounds|12 rows: rain, water, nature, music and more", "Fall asleep faster|One tap: a mix for your age",
        "Safe for your baby|Limited volume and womb sounds", "Find any sound|Search by name, in any language",
        "Your favourites on top|Press and hold a sound to keep it", "Listen before you choose|A 30-second preview of every sound",
        "Sleep timer|Fades out gently while you sleep", "For every age|From baby to 65+"],
 "de": ["499 beruhigende Klänge|12 Reihen: Regen, Wasser, Natur, Musik und mehr", "Schneller einschlafen|Ein Tipp: ein Mix für dein Alter",
        "Sicher für dein Baby|Begrenzte Lautstärke und Mutterleibgeräusche", "Jeden Klang finden|Suche nach Namen, in jeder Sprache",
        "Deine Favoriten oben|Halte einen Klang gedrückt, um ihn zu merken", "Erst mal reinhören|30 Sekunden Vorschau für jeden Klang",
        "Sleeptimer|Blendet sanft aus, während du schläfst", "Für jedes Alter|Vom Baby bis 65+"],
 "fr": ["499 sons apaisants|12 rangées : pluie, eau, nature, musique et plus", "Endors-toi plus vite|Un geste : un mélange pour ton âge",
        "Sûr pour ton bébé|Volume limité et sons intra-utérins", "Trouve chaque son|Recherche par nom, dans toutes les langues",
        "Tes favoris en haut|Appuie longuement sur un son pour le garder", "Écoute d'abord|Un aperçu de 30 secondes pour chaque son",
        "Minuteur de sommeil|S'estompe doucement pendant ton sommeil", "Pour tous les âges|Du bébé aux 65 ans et plus"],
 "es": ["499 sonidos relajantes|12 filas: lluvia, agua, naturaleza, música y más", "Duérmete más rápido|Un toque: una mezcla para tu edad",
        "Seguro para tu bebé|Volumen limitado y sonidos del útero", "Encuentra cualquier sonido|Busca por nombre, en cualquier idioma",
        "Tus favoritos arriba|Mantén pulsado un sonido para guardarlo", "Escucha antes de elegir|30 segundos de vista previa de cada sonido",
        "Temporizador|Se apaga suavemente mientras duermes", "Para todas las edades|Del bebé a los 65+"],
 "it": ["499 suoni rilassanti|12 file: pioggia, acqua, natura, musica e altro", "Addormentati prima|Un tocco: un mix per la tua età",
        "Sicuro per il tuo bambino|Volume limitato e suoni del grembo", "Trova ogni suono|Cerca per nome, in ogni lingua",
        "I tuoi preferiti in alto|Tieni premuto un suono per salvarlo", "Ascolta prima di scegliere|30 secondi di anteprima per ogni suono",
        "Timer del sonno|Si spegne piano mentre dormi", "Per ogni età|Dal neonato agli over 65"],
 "pt-BR": ["499 sons relaxantes|12 fileiras: chuva, água, natureza, música e mais", "Durma mais rápido|Um toque: uma mistura para a sua idade",
        "Seguro para o seu bebê|Volume limitado e sons do útero", "Encontre qualquer som|Busque pelo nome, em qualquer idioma",
        "Seus favoritos no topo|Toque e segure um som para guardá-lo", "Ouça antes de escolher|Prévia de 30 segundos de cada som",
        "Timer de sono|Diminui suavemente enquanto você dorme", "Para todas as idades|Do bebê aos 65+"],
 "ja": ["499種類の癒やしの音|雨・水・自然・音楽など12のカテゴリー", "すばやく眠りへ|ワンタップで年齢に合ったミックス",
        "赤ちゃんにも安心|音量制限と胎内音", "どんな音もすぐ見つかる|名前で検索（どの言語でも）",
        "お気に入りを一番上に|長押しで音を保存", "まずは試聴|すべての音を30秒間お試し",
        "スリープタイマー|眠っている間にやさしくフェードアウト", "すべての年齢に|赤ちゃんから65歳以上まで"],
}

VOLGORDE = [3, 1, 2, 4, 5, 6, 7, 8]  # scène-nummers in store-volgorde


def achtergrond(w, h, zaad=7):
    im = Image.new("RGB", (w, h)); d = ImageDraw.Draw(im)
    for y in range(h):
        t = y / (h - 1); d.line([(0, y), (w, y)], fill=tuple(int(a + (b - a) * t) for a, b in zip(TOP, ONDER)))
    r = random.Random(zaad)
    for _ in range(int(w * h / 7000)):
        x, y = r.randrange(w), r.randrange(int(h * 0.9)); s = r.choice([1, 1, 2, 2, 3])
        d.ellipse([x, y, x + s, y + s], fill=(255, 255, 255) if r.random() < 0.7 else (200, 205, 255))
    return im


def font(taal, size, zwaar=True):
    if taal == "ja":
        return ImageFont.truetype(JA_ZWAAR if zwaar else JA_LICHT, size)
    f = ImageFont.truetype(LATIJN, size)
    try: f.set_variation_by_axes([800 if zwaar else 500])
    except Exception: pass
    return f


def passend(d, taal, tekst, size, maxb, zwaar):
    while True:
        f = font(taal, size, zwaar)
        if d.textlength(tekst, font=f) <= maxb or size < 30: return f
        size -= 4


def frame(scherm, breedte, radius_f=0.075, rand_f=0.022):
    s = scherm.convert("RGB"); w = int(breedte); h = int(s.height * w / s.width)
    s = s.resize((w, h), Image.LANCZOS)
    rand = int(w * rand_f); r = int(w * radius_f)
    totaal = Image.new("RGBA", (w + 2 * rand, h + 2 * rand), (0, 0, 0, 0))
    ImageDraw.Draw(totaal).rounded_rectangle([0, 0, w + 2 * rand - 1, h + 2 * rand - 1], r + rand, fill=(22, 22, 28, 255))
    masker = Image.new("L", (w, h), 0); ImageDraw.Draw(masker).rounded_rectangle([0, 0, w - 1, h - 1], r, fill=255)
    totaal.paste(s, (rand, rand), masker)
    return totaal


def maak(dev, taal, n, uit):
    W, H = (1320, 2868) if dev == "iphone" else (2064, 2752)
    ruw = Image.open(f"{HIER}/ruw/{dev}/{taal}/{n}.png")
    kop, sub = T[taal][n - 1].split("|")
    c = achtergrond(W, H, zaad=n * 13 + len(taal)); d = ImageDraw.Draw(c)
    kgr, sgr = (118, 54) if dev == "iphone" else (150, 66)
    fk = passend(d, taal, kop, kgr, W * 0.9, True); fs = passend(d, taal, sub, sgr, W * 0.9, False)
    y = int(H * 0.045)
    d.text(((W - d.textlength(kop, font=fk)) / 2, y), kop, font=fk, fill=(255, 255, 255)); y += int(fk.size * 1.22)
    d.text(((W - d.textlength(sub, font=fs)) / 2, y), sub, font=fs, fill=(214, 214, 240)); y += int(fs.size * 1.9)
    if dev == "iphone":
        f = frame(ruw, W * 0.80)                      # loopt onderaan door de rand, zoals in 1.4
    else:
        beschikbaar = H - y - int(H * 0.035)
        f = frame(ruw, min(W * 0.82, beschikbaar * ruw.width / ruw.height), radius_f=0.03, rand_f=0.012)
    schaduw = Image.new("RGBA", f.size, (0, 0, 0, 0)); ImageDraw.Draw(schaduw).rounded_rectangle([20, 30, f.width - 20, f.height], 60, fill=(0, 0, 0, 120))
    schaduw = schaduw.filter(ImageFilter.GaussianBlur(30))
    x = (W - f.width) // 2
    c.paste(schaduw, (x, y + 10), schaduw); c.paste(f, (x, y), f)
    os.makedirs(os.path.dirname(uit), exist_ok=True); c.save(uit, optimize=True)
    return c


if __name__ == "__main__":
    import sys
    talen = sys.argv[1:] or list(T)
    for taal in talen:
        for dev, map_ in (("iphone", "iphone-6.9"), ("ipad", "ipad-13")):
            # Volgorde in de store: de baby-scène (3) eerst (Ed, 20 dec 2026), daarna de rest.
            for plek, n in enumerate(VOLGORDE, 1):
                if not os.path.exists(f"{HIER}/ruw/{dev}/{taal}/{n}.png"): continue
                c = maak(dev, taal, n, f"{HIER}/{map_}/{taal}/{plek:02d}.png")
                if dev == "iphone":  # Play: 9:18 (max 2:1), 1080 breed; bovenkant houden
                    p = c.resize((1080, int(2868 * 1080 / 1320)), Image.LANCZOS).crop((0, 0, 1080, 2160))
                    os.makedirs(f"{HIER}/play/{taal}", exist_ok=True); p.save(f"{HIER}/play/{taal}/{plek:02d}.png", optimize=True)
        print("ok", taal)

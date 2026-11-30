from basis import *

# ---------------------------------------------------------------- Tonen & meditatie
NOOT = {"C": 261.63, "D": 293.66, "E": 329.63, "F": 349.23, "G": 392.00, "A": 440.00, "B": 493.88}
NOOTNAAM = {  # nl|en|de|fr|es|it|ja|pt
    "C": "C|C|C|do|do|do|ド|Dó", "D": "D|D|D|ré|re|re|レ|Ré", "E": "E|E|E|mi|mi|mi|ミ|Mi",
    "F": "F|F|F|fa|fa|fa|ファ|Fá", "G": "G|G|G|sol|sol|sol|ソ|Sol", "A": "A|A|A|la|la|la|ラ|Lá", "B": "B|B|H|si|si|si|シ|Si",
}

def _kom(n):
    namen = NOOTNAAM[n].split("|")
    basis = "Klankschaal|Singing bowl|Klangschale|Bol chantant|Cuenco tibetano|Campana tibetana|シンギングボウル|Tigela tibetana".split("|")
    return "|".join(f"{b} – {nn}" for b, nn in zip(basis, namen))

KOMMEN = [G(f"toon_kom_{n.lower()}", "🎐", _kom(n), BL(NOOT[n] / 2, "0,12", dichtheid=0.07, decay=9, fm=2.76, fmI=0.35, helder=0.3, var=3))
          for n in "CDEFGAB"]

TONEN = RIJ("tonen", "🔔", "Tonen & meditatie|Tones & meditation|Töne & Meditation|Sons et méditation|Tonos y meditación|Toni e meditazione|音・瞑想|Tons e meditação", [
    G("klankschaal", "🎐", "Klankschaal|Singing bowl|Klangschale|Bol chantant|Cuenco tibetano|Campana tibetana|シンギングボウル|Tigela tibetana", B("klankschaal"), premium=False),
    *KOMMEN,
    G("toon_kristal", "💎", "Kristallen klankschaal|Crystal singing bowl|Kristallklangschale|Bol en cristal|Cuenco de cristal|Campana di cristallo|クリスタルボウル|Tigela de cristal", BL(528, "0,7", dichtheid=0.05, decay=12, fm=1.0, fmI=0.08, helder=0.1, var=2)),
    G("toon_gong", "🥁", "Gong|Gong|Gong|Gong|Gong|Gong|ゴング|Gongo", BL(70, "0", dichtheid=0.03, decay=14, fm=1.41, fmI=2.5, helder=0.8, var=10)),
    G("toon_tingsha", "🔔", "Tingsha-belletjes|Tingsha cymbals|Tingsha-Zimbeln|Cymbales tingsha|Címbalos tingsha|Cembali tingsha|ティンシャ|Címbalos tingsha", BL(2093, "0,1", dichtheid=0.06, decay=5, fm=2.4, fmI=0.7, helder=0.6, var=15)),
    G("toon_windgong", "🎐", "Windgong|Wind chimes|Windspiel|Carillon à vent|Campanas de viento|Campane a vento|ウィンドチャイム|Sinos de vento", BL(784, "0,2,4,7,9,12", dichtheid=0.9, decay=3, fm=3.5, fmI=0.9, helder=0.5)),
    G("toon_windgong_laag", "🎐", "Lage windgong|Deep wind chimes|Tiefes Windspiel|Carillon grave|Campanas de viento graves|Campane a vento basse|低音のウィンドチャイム|Sinos de vento graves", BL(262, "0,2,4,7,9,12", dichtheid=0.4, decay=6, fm=2.76, fmI=0.6, helder=0.4)),
    G("toon_bamboe", "🎋", "Bamboe-windgong|Bamboo chimes|Bambus-Windspiel|Carillon en bambou|Campanas de bambú|Campane di bambù|竹のウィンドチャイム|Sinos de bambu", BL(330, "0,3,5,7,10", dichtheid=1.2, decay=0.25, fm=1.0, fmI=1.5, helder=0.9)),
    G("toon_kalimba", "🪕", "Kalimba|Kalimba|Kalimba|Kalimba|Kalimba|Kalimba|カリンバ|Kalimba", BL(392, "0,2,4,7,9,12,14", dichtheid=1.0, decay=1.4, fm=2.0, fmI=0.5, helder=0.6, var=4)),
    G("toon_glasharp", "🥂", "Glasharp|Glass harp|Glasharfe|Harpe de verre|Arpa de cristal|Arpa di vetro|グラスハープ|Harpa de vidro", T(587, n=2, roll=0.2, vib=4.5, vibD=6, trem=0.07, tremD=0.6), T(880, n=1, trem=0.05, tremD=0.7, g=0.4)),
    G("toon_om", "🕉️", "Om-drone|Om drone|Om-Klang|Bourdon om|Bordón om|Bordone om|オームのドローン|Drone om", T(136.1, n=10, roll=0.7, vib=0.2, vibD=4, ruis=0.08, ruisLp=600)),
    G("toon_drone_a", "🎻", "Warme drone in A|Warm drone in A|Warmer Bordun in A|Bourdon chaud en la|Bordón cálido en la|Bordone caldo in la|ラの温かいドローン|Drone quente em Lá", T(110, n=8, roll=0.65), T(165, n=6, roll=0.6, g=0.6)),
    G("toon_drone_d", "🌌", "Diepe drone in D|Deep drone in D|Tiefer Bordun in D|Bourdon profond en ré|Bordón profundo en re|Bordone profondo in re|レの深いドローン|Drone profundo em Ré", T(73.4, n=10, roll=0.7, drift=6), T(110, n=6, roll=0.6, drift=6, g=0.5)),
    G("toon_orgel", "⛪", "Orgelakkoord|Organ chord|Orgelakkord|Accord d'orgue|Acorde de órgano|Accordo d'organo|オルガンの和音|Acorde de órgão", T(130.8, n=8, roll=0.8, even=0.6), T(164.8, n=6, roll=0.7, g=0.7), T(196, n=6, roll=0.7, g=0.7)),
    G("toon_harmonium", "🪗", "Harmonium|Harmonium|Harmonium|Harmonium|Armonio|Armonium|ハルモニウム|Harmônio", T(146.8, n=10, roll=0.75, trem=5, tremD=0.1, ruis=0.05), T(220, n=8, roll=0.7, g=0.6)),
    G("toon_didgeridoo", "🪃", "Didgeridoo|Didgeridoo|Didgeridoo|Didgeridoo|Didgeridoo|Didgeridoo|ディジュリドゥ|Didgeridoo", T(68, n=14, roll=0.82, trem=0.6, tremD=0.4, vib=0.3, vibD=10, ruis=0.15, ruisLp=900)),
    G("toon_tibet_hoorn", "📯", "Lange hoorn|Long horn|Langes Horn|Longue trompe|Cuerno largo|Corno lungo|長いホルン|Trompa longa", T(55, n=14, roll=0.85, vib=0.15, vibD=5, ruis=0.1)),
    G("toon_zweef_2", "〰️", "Zwevende tonen – 2 Hz|Beating tones – 2 Hz|Schwebende Töne – 2 Hz|Sons battants – 2 Hz|Tonos pulsantes – 2 Hz|Toni pulsanti – 2 Hz|うなる音 – 2 Hz|Tons pulsantes – 2 Hz", T(200, n=1, zweef=2), R("roze", lp=600, g=0.2)),
    G("toon_zweef_4", "〰️", "Zwevende tonen – 4 Hz|Beating tones – 4 Hz|Schwebende Töne – 4 Hz|Sons battants – 4 Hz|Tonos pulsantes – 4 Hz|Toni pulsanti – 4 Hz|うなる音 – 4 Hz|Tons pulsantes – 4 Hz", T(180, n=1, zweef=4), R("roze", lp=600, g=0.2)),
    G("toon_zweef_6", "〰️", "Zwevende tonen – 6 Hz|Beating tones – 6 Hz|Schwebende Töne – 6 Hz|Sons battants – 6 Hz|Tonos pulsantes – 6 Hz|Toni pulsanti – 6 Hz|うなる音 – 6 Hz|Tons pulsantes – 6 Hz", T(220, n=1, zweef=6), R("roze", lp=700, g=0.2)),
    G("toon_zweef_10", "〰️", "Zwevende tonen – 10 Hz|Beating tones – 10 Hz|Schwebende Töne – 10 Hz|Sons battants – 10 Hz|Tonos pulsantes – 10 Hz|Toni pulsanti – 10 Hz|うなる音 – 10 Hz|Tons pulsantes – 10 Hz", T(250, n=1, zweef=10), R("roze", lp=800, g=0.2)),
    G("toon_puls_iso", "🔘", "Zachte toonpulsen|Soft tone pulses|Sanfte Tonpulse|Impulsions sonores douces|Pulsos de tono suaves|Impulsi sonori morbidi|やわらかなトーンパルス|Pulsos de tom suaves", T(160, n=2, roll=0.3, trem=3, tremD=1.0), R("roze", lp=500, g=0.2)),
    G("toon_432", "🎵", "Toon 432 Hz|Tone 432 Hz|Ton 432 Hz|Son 432 Hz|Tono 432 Hz|Tono 432 Hz|432 Hz の音|Tom 432 Hz", T(432, n=2, roll=0.15, trem=0.1, tremD=0.3)),
    G("toon_528", "🎵", "Toon 528 Hz|Tone 528 Hz|Ton 528 Hz|Son 528 Hz|Tono 528 Hz|Tono 528 Hz|528 Hz の音|Tom 528 Hz", T(528, n=2, roll=0.15, trem=0.12, tremD=0.3)),
    G("toon_stemvork", "🍴", "Stemvork|Tuning fork|Stimmgabel|Diapason|Diapasón|Diapason|音叉|Diapasão", BL(440, "0", dichtheid=0.08, decay=8, fm=1.0, fmI=0.02, helder=0.0, var=0)),
    G("toon_zingen", "🎙️", "Zachte stemmenklank|Soft choir pad|Sanfter Chorklang|Nappe de chœur douce|Coro suave|Tappeto corale morbido|やわらかなコーラス|Coral suave", T(220, n=8, roll=0.6, vib=5, vibD=10, ruis=0.1, ruisLp=1500), T(277.2, n=6, roll=0.6, vib=4.6, vibD=10, g=0.6), T(329.6, n=6, roll=0.6, vib=5.3, vibD=10, g=0.6)),
    G("toon_tempel", "🛕", "Tempelbel|Temple bell|Tempelglocke|Cloche de temple|Campana del templo|Campana del tempio|寺の鐘|Sino do templo", BL(98, "0", dichtheid=0.04, decay=16, fm=2.0, fmI=1.2, helder=0.6, var=5), R("roze", lp=400, g=0.15)),
    G("toon_kerkklok", "🔔", "Kerkklok in de verte|Distant church bell|Ferne Kirchenglocke|Cloche d'église lointaine|Campana de iglesia lejana|Campana lontana|遠くの教会の鐘|Sino de igreja distante", BL(196, "0,5", dichtheid=0.06, decay=7, fm=2.4, fmI=1.6, helder=0.7, var=3), W(12, lp=600, min=0.4, g=0.3)),
    G("toon_meditatie_regen", "🧘", "Meditatie met regen|Meditation with rain|Meditation mit Regen|Méditation et pluie|Meditación con lluvia|Meditazione con pioggia|雨の瞑想|Meditação com chuva", BL(196, "0,7,12", dichtheid=0.05, decay=10, fm=2.76, fmI=0.3, helder=0.3), D(200, 2600, 0.009, bed=0.2, g=0.6)),
    G("toon_meditatie_beek", "🏞️", "Klankschaal aan de beek|Singing bowl by the stream|Klangschale am Bach|Bol chantant près du ruisseau|Cuenco junto al arroyo|Campana tibetana al ruscello|小川のほとりのボウル|Tigela tibetana no riacho", B("klankschaal", g=0.8), B("beek", g=0.6)),
    G("toon_hang", "🛸", "Handpan|Handpan|Handpan|Handpan|Handpan|Handpan|ハンドパン|Handpan", BL(220, "0,3,7,10,12,15,19", dichtheid=0.8, decay=2.5, fm=2.0, fmI=0.7, helder=0.5, var=3)),
    G("toon_steeldrum", "🥁", "Zachte steeldrum|Soft steel drum|Sanfte Steeldrum|Steel drum doux|Tambor metálico suave|Steel drum morbido|やさしいスチールドラム|Steel drum suave", BL(330, "0,2,4,7,9,12", dichtheid=1.2, decay=1.2, fm=3.0, fmI=0.8, helder=0.7)),
    G("toon_vibrafoon", "🎹", "Vibrafoon|Vibraphone|Vibraphon|Vibraphone|Vibráfono|Vibrafono|ビブラフォン|Vibrafone", BL(523, "0,4,7,11,14", dichtheid=0.6, decay=3, fm=4.0, fmI=0.3, helder=0.3)),
    G("toon_zachte_synth", "🌠", "Zwevende synthesizer|Floating synth pad|Schwebender Synth|Nappe de synthé flottante|Sintetizador flotante|Synth fluttuante|漂うシンセパッド|Synth flutuante", T(220, n=6, roll=0.5, zweef=0.3, drift=10), T(330, n=4, roll=0.5, zweef=0.2, g=0.6), R("roze", lp=1200, g=0.1)),
    G("toon_ruimte_drone", "🪐", "Kosmische drone|Cosmic drone|Kosmischer Klang|Bourdon cosmique|Bordón cósmico|Bordone cosmico|宇宙のドローン|Drone cósmico", T(55, n=12, roll=0.8, zweef=0.15, drift=30), BL(880, "0,7,12", dichtheid=0.05, decay=6, fm=1.0, fmI=0.2, g=0.3)),
    G("toon_mantra", "📿", "Mantrabel|Mantra bell|Mantraglocke|Cloche de mantra|Campana de mantra|Campana mantra|マントラの鈴|Sino de mantra", BL(880, "0", dichtheid=0.2, decay=3, fm=2.0, fmI=0.4, helder=0.4, var=2), T(110, n=6, roll=0.6, g=0.5)),
    G("toon_xylo", "🪘", "Houten klanken|Wooden tones|Holzklänge|Sons de bois|Tonos de madera|Suoni di legno|木の音色|Tons de madeira", BL(262, "0,2,4,7,9,12", dichtheid=0.7, decay=0.35, fm=4.0, fmI=1.0, helder=0.8)),
])

# ---------------------------------------------------------------- Muziek (rechtenvrije composities, eigen arrangementen)
MEL = {
    "brahms": "E4:0.5 E4:0.5 G4:2 E4:0.5 E4:0.5 G4:2 E4:0.5 G4:0.5 C5:1 B4:1.5 A4:0.5 A4:1 G4:1 D4:0.5 E4:0.5 F4:1 D4:1 D4:0.5 E4:0.5 F4:2 D4:0.5 F4:0.5 B4:0.5 A4:0.5 G4:1 B4:1 C5:3",
    "twinkle": "C4:1 C4:1 G4:1 G4:1 A4:1 A4:1 G4:2 F4:1 F4:1 E4:1 E4:1 D4:1 D4:1 C4:2 G4:1 G4:1 F4:1 F4:1 E4:1 E4:1 D4:2 G4:1 G4:1 F4:1 F4:1 E4:1 E4:1 D4:2 C4:1 C4:1 G4:1 G4:1 A4:1 A4:1 G4:2 F4:1 F4:1 E4:1 E4:1 D4:1 D4:1 C4:2",
    "frere": "C4:1 D4:1 E4:1 C4:1 C4:1 D4:1 E4:1 C4:1 E4:1 F4:1 G4:2 E4:1 F4:1 G4:2 G4:0.5 A4:0.5 G4:0.5 F4:0.5 E4:1 C4:1 G4:0.5 A4:0.5 G4:0.5 F4:0.5 E4:1 C4:1 C4:1 G3:1 C4:2 C4:1 G3:1 C4:2",
    "auclair": "C4:1 C4:1 C4:1 D4:1 E4:2 D4:2 C4:1 E4:1 D4:1 D4:1 C4:4 C4:1 C4:1 C4:1 D4:1 E4:2 D4:2 C4:1 E4:1 D4:1 D4:1 C4:4 D4:1 D4:1 D4:1 D4:1 A3:2 A3:2 D4:1 C4:1 B3:1 A3:1 G3:4 C4:1 C4:1 C4:1 D4:1 E4:2 D4:2 C4:1 E4:1 D4:1 D4:1 C4:4",
    "slaapkindje": "G4:1 E4:2 G4:1 E4:2 G4:1 G4:1 A4:1 G4:1 F4:1 E4:1 D4:3 F4:1 D4:2 F4:1 D4:2 F4:1 F4:1 G4:1 F4:1 E4:1 D4:1 C4:3",
    "greensleeves": "A4:1 C5:2 D5:1 E5:1.5 F5:0.5 E5:1 D5:2 B4:1 G4:1.5 A4:0.5 B4:1 C5:2 A4:1 A4:1.5 G#4:0.5 A4:1 B4:2 G#4:1 E4:2 A4:1 C5:2 D5:1 E5:1.5 F5:0.5 E5:1 D5:2 B4:1 G4:1.5 A4:0.5 B4:1 C5:1.5 B4:0.5 A4:1 G#4:1.5 F#4:0.5 G#4:1 A4:3",
    "ode": "E4:1 E4:1 F4:1 G4:1 G4:1 F4:1 E4:1 D4:1 C4:1 C4:1 D4:1 E4:1 E4:1.5 D4:0.5 D4:2 E4:1 E4:1 F4:1 G4:1 G4:1 F4:1 E4:1 D4:1 C4:1 C4:1 D4:1 E4:1 D4:1.5 C4:0.5 C4:2",
    "elise": "E5:0.5 D#5:0.5 E5:0.5 D#5:0.5 E5:0.5 B4:0.5 D5:0.5 C5:0.5 A4:1.5 C4:0.5 E4:0.5 A4:0.5 B4:1.5 E4:0.5 G#4:0.5 B4:0.5 C5:1.5 E4:0.5 E5:0.5 D#5:0.5 E5:0.5 D#5:0.5 E5:0.5 B4:0.5 D5:0.5 C5:0.5 A4:1.5 C4:0.5 E4:0.5 A4:0.5 B4:1.5 E4:0.5 C5:0.5 B4:0.5 A4:2",
    "stillenacht": "G4:1.5 A4:0.5 G4:1 E4:3 G4:1.5 A4:0.5 G4:1 E4:3 D5:2 D5:1 B4:3 C5:2 C5:1 G4:3 A4:2 A4:1 C5:1.5 B4:0.5 A4:1 G4:1.5 A4:0.5 G4:1 E4:3",
    "grace": "G3:1 C4:2 E4:0.5 C4:0.5 E4:2 D4:1 C4:2 A3:1 G3:2 G3:1 C4:2 E4:0.5 C4:0.5 E4:2 D4:1 G4:3 E4:1 G4:2 E4:0.5 G4:0.5 E4:0.5 C4:1.5 G3:1 A3:1.5 C4:0.5 C4:0.5 A3:0.5 G3:2 G3:1 C4:2 E4:0.5 C4:0.5 E4:2 D4:1 C4:3",
    "rockabye": "E4:1 G4:0.5 E4:1.5 D4:0.5 C4:1 E4:1 G4:1 C5:3 A4:1 C5:0.5 A4:1.5 G4:0.5 E4:1 G4:1 D4:3 F4:1 E4:0.5 F4:1.5 G4:0.5 A4:1 G4:1 E4:1 C4:3",
    "menuet": "D5:1 G4:0.5 A4:0.5 B4:0.5 C5:0.5 D5:1 G4:1 G4:1 E5:1 C5:0.5 D5:0.5 E5:0.5 F#5:0.5 G5:1 G4:1 G4:1 C5:1 D5:0.5 C5:0.5 B4:0.5 A4:0.5 B4:1 C5:0.5 B4:0.5 A4:0.5 G4:0.5 F#4:1 G4:0.5 A4:0.5 B4:0.5 G4:0.5 A4:3",
    "morgen": "G5:0.5 E5:0.5 D5:0.5 C5:0.5 D5:0.5 E5:0.5 G5:0.5 E5:0.5 D5:0.5 C5:0.5 D5:0.25 E5:0.25 D5:0.25 E5:0.25 G5:0.5 E5:0.5 G5:0.5 A5:0.5 E5:0.5 A5:0.5 G5:0.5 E5:0.5 D5:0.5 C5:2",
}

KLANK = {  # nl|en|de|fr|es|it|ja|pt
    "speeldoos": "speeldoos|music box|Spieluhr|boîte à musique|caja de música|carillon|オルゴール|caixinha de música",
    "harp": "harp|harp|Harfe|harpe|arpa|arpa|ハープ|harpa",
    "piano": "piano|piano|Klavier|piano|piano|pianoforte|ピアノ|piano",
    "celesta": "celesta|celesta|Celesta|célesta|celesta|celesta|チェレスタ|celesta",
    "fluit": "fluit|flute|Flöte|flûte|flauta|flauto|フルート|flauta",
    "marimba": "marimba|marimba|Marimba|marimba|marimba|marimba|マリンバ|marimba",
    "strijkers": "strijkers|strings|Streicher|cordes|cuerdas|archi|弦楽|cordas",
}

TITEL = {  # nl|en|de|fr|es|it|ja|pt
    "brahms": "Brahms – Wiegenlied|Brahms – Lullaby|Brahms – Wiegenlied|Brahms – Berceuse|Brahms – Canción de cuna|Brahms – Ninna nanna|ブラームスの子守歌|Brahms – Canção de ninar",
    "twinkle": "Altijd is Kortjakje ziek|Twinkle, twinkle little star|Funkel, funkel, kleiner Stern|Ah ! vous dirai-je, maman|Estrellita, ¿dónde estás?|Brilla brilla la stellina|きらきら星|Brilha, brilha, estrelinha",
    "frere": "Vader Jacob|Are you sleeping, Brother John|Bruder Jakob|Frère Jacques|Martinillo|Fra Martino|フレール・ジャック|Frei Martinho",
    "auclair": "Au clair de la lune|Au clair de la lune|Au clair de la lune|Au clair de la lune|Au clair de la lune|Au clair de la lune|月の光に|Au clair de la lune",
    "slaapkindje": "Slaap, kindje, slaap|Sleep, baby, sleep|Schlaf, Kindlein, schlaf|Dors, mon enfant|Duerme, niño, duerme|Dormi, bambino, dormi|ねむれよい子|Dorme, nenê, dorme",
    "greensleeves": "Greensleeves|Greensleeves|Greensleeves|Greensleeves|Greensleeves|Greensleeves|グリーンスリーブス|Greensleeves",
    "ode": "Beethoven – Ode an die Freude|Beethoven – Ode to Joy|Beethoven – Ode an die Freude|Beethoven – Hymne à la joie|Beethoven – Himno de la alegría|Beethoven – Inno alla gioia|ベートーヴェン – 歓喜の歌|Beethoven – Ode à Alegria",
    "elise": "Beethoven – Für Elise|Beethoven – Für Elise|Beethoven – Für Elise|Beethoven – Lettre à Élise|Beethoven – Para Elisa|Beethoven – Per Elisa|ベートーヴェン – エリーゼのために|Beethoven – Para Elisa",
    "stillenacht": "Stille nacht|Silent night|Stille Nacht|Douce nuit|Noche de paz|Astro del ciel|きよしこの夜|Noite feliz",
    "grace": "Amazing Grace|Amazing Grace|Amazing Grace|Amazing Grace|Amazing Grace|Amazing Grace|アメイジング・グレイス|Amazing Grace",
    "rockabye": "Rock-a-bye baby|Rock-a-bye baby|Rock-a-bye baby|Rock-a-bye baby|Rock-a-bye baby|Rock-a-bye baby|ロッカバイ・ベイビー|Rock-a-bye baby",
    "menuet": "Menuet in G|Minuet in G|Menuett in G|Menuet en sol|Minueto en sol|Minuetto in sol|メヌエット ト長調|Minueto em Sol",
    "morgen": "Grieg – Morgenstemning|Grieg – Morning Mood|Grieg – Morgenstimmung|Grieg – Au matin|Grieg – La mañana|Grieg – Il mattino|グリーグ – 朝|Grieg – Manhã",
}

TEMPO = {"brahms": 66, "twinkle": 70, "frere": 72, "auclair": 72, "slaapkindje": 62, "greensleeves": 76, "ode": 70,
         "elise": 64, "stillenacht": 66, "grace": 64, "rockabye": 64, "menuet": 72, "morgen": 64}
VERSIES = {  # welke klanken per melodie (zodat elk stuk hoorbaar anders klinkt)
    "brahms": ["speeldoos", "harp", "piano", "strijkers"], "twinkle": ["speeldoos", "celesta", "marimba"],
    "frere": ["speeldoos", "marimba"], "auclair": ["harp", "fluit"], "slaapkindje": ["speeldoos", "fluit", "piano"],
    "greensleeves": ["harp", "fluit", "strijkers"], "ode": ["piano", "celesta"], "elise": ["piano", "speeldoos"],
    "stillenacht": ["celesta", "strijkers"], "grace": ["fluit", "strijkers"], "rockabye": ["speeldoos", "harp"],
    "menuet": ["harp", "piano"], "morgen": ["fluit", "piano"],
}
EMOJI = {"speeldoos": "🎠", "harp": "🪉", "piano": "🎹", "celesta": "✨", "fluit": "🪈", "marimba": "🪘", "strijkers": "🎻"}

def _versie(stuk, klank):
    titels, klanken = TITEL[stuk].split("|"), KLANK[klank].split("|")
    naam = "|".join(f"{k[:1].upper() + k[1:]}: {t}" for t, k in zip(titels, klanken))
    oct = -1 if klank in ("strijkers",) else (1 if klank in ("speeldoos", "celesta") and stuk not in ("elise", "menuet", "morgen", "greensleeves") else 0)
    return G(f"muziek_{stuk}_{klank}", EMOJI[klank], naam,
             M(MEL[stuk], klank=klank, bpm=TEMPO[stuk] * (0.85 if klank == "strijkers" else 1), oct=oct,
               legato=0.95 if klank in ("fluit", "strijkers") else None, pauze=3))

MUZIEK = RIJ("muziek", "🎼", "Muziek|Music|Musik|Musique|Música|Musica|音楽|Música", [
    G("speeldoos", "🎠", "Speeldoos-slaapliedjes|Music box lullabies|Spieluhr-Schlaflieder|Berceuses boîte à musique|Nanas de caja de música|Ninne nanne del carillon|オルゴールの子守唄|Canções de ninar de caixinha", B("speeldoos")),
    G("bachprelude", "🎹", "Bach – Prelude in C|Bach – Prelude in C|Bach – Präludium in C|Bach – Prélude en do|Bach – Preludio en do|Bach – Preludio in do|バッハ – 前奏曲 ハ長調|Bach – Prelúdio em Dó", B("bachprelude")),
    G("bachair", "🎻", "Bach – Air|Bach – Air|Bach – Air|Bach – Air|Bach – Aria|Bach – Aria|バッハ – G線上のアリア|Bach – Ária", B("bachair")),
    G("canon", "🎼", "Pachelbel – Canon in D|Pachelbel – Canon in D|Pachelbel – Kanon in D|Pachelbel – Canon en ré|Pachelbel – Canon en re|Pachelbel – Canone in re|パッヘルベル – カノン|Pachelbel – Cânone em Ré", B("canon")),
    G("gymnopedie", "🎶", "Satie – Gymnopédie|Satie – Gymnopédie|Satie – Gymnopédie|Satie – Gymnopédie|Satie – Gymnopédie|Satie – Gymnopédie|サティ – ジムノペディ|Satie – Gymnopédie", B("gymnopedie")),
    G("clairdelune", "🌙", "Debussy – Clair de Lune|Debussy – Clair de Lune|Debussy – Clair de Lune|Debussy – Clair de Lune|Debussy – Clair de Lune|Debussy – Clair de Lune|ドビュッシー – 月の光|Debussy – Clair de Lune", B("clairdelune")),
    *[_versie(stuk, klank) for stuk, klanken in VERSIES.items() for klank in klanken],
    G("muziek_harp_akkoorden", "🪉", "Harpakkoorden|Harp chords|Harfenakkorde|Accords de harpe|Acordes de arpa|Accordi d'arpa|ハープの和音|Acordes de harpa", BL(196, "0,4,7,12,16,19", dichtheid=1.5, decay=2.2, fm=2.0, fmI=0.3, helder=0.3)),
    G("muziek_piano_druppels", "🎹", "Pianodruppels|Piano raindrops|Klaviertropfen|Gouttes de piano|Gotas de piano|Gocce di pianoforte|ピアノのしずく|Gotas de piano", BL(523, "0,2,4,7,9,12,14,16", dichtheid=0.7, decay=1.8, fm=1.0, fmI=0.6, helder=0.5), D(150, 2600, 0.009, bed=0.15, g=0.4)),
    G("muziek_speeldoos_regen", "☔", "Speeldoos in de regen|Music box in the rain|Spieluhr im Regen|Boîte à musique sous la pluie|Caja de música bajo la lluvia|Carillon sotto la pioggia|雨の中のオルゴール|Caixinha de música na chuva", M(MEL["twinkle"], klank="speeldoos", bpm=60, oct=1, pauze=4, g=0.8), D(200, 2600, 0.009, bed=0.2, g=0.5)),
])

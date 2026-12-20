#!/usr/bin/env python3
"""Bouwt Duski/Resources/geluiden.json (#8).

1. voegt de rijen samen (rijen1-4) en maakt de mixen,
2. rendert elk geluid met de echte app-motor (render/duskirender),
3. meet de luidheid en zet per nieuw geluid een `norm` (gelijke luidheid),
4. zoekt geluiden die te veel op elkaar lijken (Apple 2.3.1 / eerlijke reclame).

gebruik: python3 maak_geluiden.py [--snel]
"""
import json, os, subprocess, sys, wave, tempfile
import numpy as np

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
from basis import *
from rijen1 import RUIS, REGEN, WATER
from rijen2 import WEER, NATUUR, VUUR
from rijen3 import LICHAAM, HUIS, REIZEN
from rijen4 import TONEN, MUZIEK

RIJEN = [RUIS, REGEN, WATER, WEER, NATUUR, VUUR, LICHAAM, HUIS, REIZEN, TONEN, MUZIEK]
NAMEN = {g["id"]: g["titel"] for r in RIJEN for g in r["geluiden"]}
EMOJIS = {g["id"]: g["emoji"] for r in RIJEN for g in r["geluiden"]}

# ---------------------------------------------------------------- Mixen: twee geluiden samen
MIXEN = [
    ("regen", "bruin"), ("regen", "roze"), ("regen", "golven"), ("regen", "huis_staande_klok"), ("regen", "klankschaal"),
    ("regen", "ventilator"), ("regen", "wit"), ("regen", "hartslag"), ("golven", "weer_fluitend"), ("golven", "toon_windgong_laag"),
    ("golven", "klankschaal"), ("golven", "hartslag"), ("golven", "natuur_meeuwen"), ("beek", "natuur_vogels_ochtend"),
    ("beek", "wind"), ("beek", "vuur"), ("beek", "natuur_krekels"), ("wind", "klankschaal"), ("onweer", "lichaam_hart_rust"),
    ("onweer", "bruin"), ("onweer", "trein"), ("onweer", "huis_staande_klok"), ("onweer", "golven"), ("trein", "bruin"),
    ("trein", "regen"), ("vliegtuigcabine", "roze"), ("vliegtuigcabine", "lichaam_hart_rust"), ("hartslag", "baarmoeder"),
    ("baarmoeder", "regen"), ("baarmoeder", "wit"), ("sussen", "wit"), ("sussen", "regen"), ("fohn", "hartslag"),
    ("stofzuiger", "sussen"), ("ventilator", "bruin"), ("huis_staande_klok", "vuur"), ("speeldoos", "golven"),
    ("clairdelune", "regen"), ("gymnopedie", "regen"), ("bachair", "golven"), ("canon", "beek"),
    ("bachprelude", "vuur"), ("klankschaal", "ruis_groen"), ("bruin", "vuur"), ("roze", "water_branding"),
    ("grijs", "regen"), ("natuur_krekels", "vuur"), ("natuur_bos", "beek"), ("natuur_kikkers", "regen"),
    ("water_branding", "natuur_meeuwen"), ("water_waterval", "natuur_vogels_ochtend"), ("weer_bries", "toon_windgong"),
    ("regen_tent", "natuur_krekels"), ("regen_dak", "toon_windgong"), ("vuur_haard", "regen_raam"), ("autorijden", "regen_zacht"),
    ("trein", "regen_nacht"), ("toon_kom_c", "water_meer"), ("muziek_brahms_speeldoos", "regen_zacht"),
    ("muziek_stillenacht_celesta", "vuur_haard"), ("lichaam_hart_rust", "golven"), ("natuur_kat", "vuur_haard"),
    ("bruin", "regen_tent"), ("roze", "regen_bladeren"), ("wit", "golven"), ("ventilator", "regen_zacht"),
    ("water_haven", "regen_zacht"), ("weer_sneeuwstorm", "vuur_haard"), ("weer_dennen", "natuur_uil"),
    ("natuur_cicaden", "water_kalme_zee"), ("natuur_kikkers", "natuur_krekels"), ("vuur_houtkachel", "weer_sneeuwval"),
    ("lichaam_spinnen", "regen_raam"), ("reis_nachttrein", "weer_sneeuwstorm"), ("reis_kajuit", "water_storm_zee"),
    ("toon_windgong", "regen_zacht"), ("toon_kristal", "weer_bries"), ("toon_om", "water_oceaan_ver"),
    ("toon_kalimba", "natuur_bos"), ("muziek_greensleeves_harp", "vuur_haard"), ("muziek_elise_piano", "regen_raam"),
    ("muziek_grace_fluit", "weer_bries"), ("lichaam_hart_moeder", "sussen"), ("natuur_nachtegaal", "beek"),
]


def maak_mix(a, b):
    naam = "|".join(f"{NAMEN[a][t]} + {NAMEN[b][t]}" for t in TALEN)
    def laag_van(id, g):
        geluid = next(x for r in RIJEN for x in r["geluiden"] if x["id"] == id)
        lagen = []
        for l in geluid["lagen"]:
            l = json.loads(json.dumps(l)); l["g"] = round(l.get("g", 1.0) * g, 3); lagen.append(l)
        return lagen
    return G(f"mix_{a}__{b}", EMOJIS[a], naam, *laag_van(a, 0.75), *laag_van(b, 0.6))


MIX = RIJ("mixen", "🎛️", "Mixen|Mixes|Mischungen|Mélanges|Mezclas|Mix|ミックス|Misturas", [maak_mix(a, b) for a, b in MIXEN])
ALLE_RIJEN = RIJEN + [MIX]
# Het eerste geluid van elke rij is gratis (Ed, 20 dec 2026), zodat je elke rij kunt proberen.
for r in ALLE_RIJEN:
    r["geluiden"][0]["premium"] = False

# ---------------------------------------------------------------- controles
ids = [g["id"] for r in ALLE_RIJEN for g in r["geluiden"]]
dubbel = {i for i in ids if ids.count(i) > 1}
assert not dubbel, f"dubbele ids: {dubbel}"
import re
assert all(re.fullmatch(r"[a-z0-9_]+", i) for i in ids), [i for i in ids if not re.fullmatch(r"[a-z0-9_]+", i)]
gratis = [g["id"] for r in ALLE_RIJEN for g in r["geluiden"] if not g["premium"]]
assert sorted(gratis) == sorted(r["geluiden"][0]["id"] for r in ALLE_RIJEN), gratis
for r in ALLE_RIJEN:
    for g in r["geluiden"]:
        for t, n in g["titel"].items():
            assert n and len(n) <= 70, (g["id"], t, n)
print(f"{len(ids)} geluiden in {len(ALLE_RIJEN)} rijen:", ", ".join(f"{r['id']} {len(r['geluiden'])}" for r in ALLE_RIJEN))

# ---------------------------------------------------------------- renderen en meten
RENDER = os.path.join(HIER, "render", "duskirender")
SR = 22050
SEC = 8 if "--snel" in sys.argv else 16


def render(bib, map, ids=None):
    pad = os.path.join(map, "bib.json")
    json.dump(bib, open(pad, "w"))
    subprocess.run([RENDER, pad, map, str(SEC), str(SR), *(ids or [])], check=True)


def lees(pad):
    w = wave.open(pad)
    return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(np.float32) / 32768


BESTAAND = {g["id"] for r in RIJEN for g in r["geluiden"] if g["lagen"][0]["e"] == "bestaand" and len(g["lagen"]) == 1}


def kenmerken(x):
    x = x[SR:]  # eerste seconde overslaan (aanloop)
    n = 2048
    frames = np.lib.stride_tricks.sliding_window_view(x, n)[::n // 2]
    spec = np.abs(np.fft.rfft(frames * np.hanning(n), axis=1)) ** 2
    fr = np.fft.rfftfreq(n, 1 / SR)
    randen = np.geomspace(40, SR / 2, 25)
    band = np.array([spec[:, (fr >= randen[i]) & (fr < randen[i + 1])].sum(1) for i in range(24)]).T + 1e-12
    vorm = 10 * np.log10(band.mean(0)); vorm -= vorm.max()
    vorm = np.maximum(vorm, -60) / 10
    # tijdsverloop: modulatiespectrum van de omhullende (10 ms-frames)
    h = int(SR * 0.01)
    env = np.sqrt((x[: len(x) // h * h].reshape(-1, h) ** 2).mean(1)) + 1e-6
    env = np.log(env); env -= env.mean()
    ms = np.abs(np.fft.rfft(env * np.hanning(len(env)))) ** 2
    mf = np.fft.rfftfreq(len(env), 0.01)
    mr = [0.05, 0.2, 0.5, 1, 2, 4, 8, 16, 49]
    mod = np.array([ms[(mf >= mr[i]) & (mf < mr[i + 1])].sum() for i in range(8)]) + 1e-9
    mod = np.log10(mod / len(env)) / 1.5
    vlak = np.exp(np.log(spec.mean(0) + 1e-12).mean()) / (spec.mean(0).mean() + 1e-12)
    return np.concatenate([vorm, mod, [np.log10(vlak + 1e-6)]])


def main():
    bib = {"versie": 1, "rijen": ALLE_RIJEN}
    with tempfile.TemporaryDirectory() as map:
        render(bib, map)
        doel = 0.12
        kenm = {}
        for r in ALLE_RIJEN:
            for g in r["geluiden"]:
                x = lees(os.path.join(map, g["id"] + ".wav"))
                rms = float(np.sqrt((x[SR:] ** 2).mean()))
                piek = float(np.percentile(abs(x), 99.99))
                if g["id"] in BESTAAND:
                    g["norm"] = 1.0
                else:
                    # gelijke luidheid, maar tikkende geluiden niet zo hard opblazen dat ze oversturen
                    g["norm"] = round(float(np.clip(min(doel / max(rms, 1e-4), 1.1 / max(piek, 1e-4)), 0.15, 8)), 3)
                kenm[g["id"]] = kenmerken(x)
        # opnieuw renderen met norm, controleren op stilte/oversturing
        render(bib, map)
        problemen = []
        for r in ALLE_RIJEN:
            for g in r["geluiden"]:
                x = lees(os.path.join(map, g["id"] + ".wav"))
                rms = float(np.sqrt((x[SR:] ** 2).mean())); piek = float(abs(x).max())
                if (rms < 0.03 or piek > 0.995) and g["id"] not in BESTAAND:
                    problemen.append((g["id"], round(rms, 3), round(piek, 3)))
        print("niveauproblemen:", problemen or "geen")
    # gelijkenis
    lijst = list(kenm)
    F = np.array([kenm[i] for i in lijst])
    afst = np.sqrt(((F[:, None, :] - F[None, :, :]) ** 2).sum(-1))
    np.fill_diagonal(afst, 99)
    paren = sorted({(min(i, j), max(i, j)) for i in range(len(lijst)) for j in range(len(lijst)) if afst[i, j] < DREMPEL})
    paren = [(lijst[i], lijst[j], round(float(afst[i, j]), 2)) for i, j in paren]
    paren.sort(key=lambda p: p[2])
    json.dump({"paren": paren, "naaste": {lijst[i]: [lijst[int(np.argmin(afst[i]))], round(float(afst[i].min()), 2)] for i in range(len(lijst))}},
              open(os.path.join(HIER, "gelijkenis.json"), "w"), ensure_ascii=False, indent=1)
    print(f"{len(paren)} paren onder drempel {DREMPEL}:")
    for p in paren[:60]:
        print("  ", p)
    uit = os.path.join(HIER, "..", "..", "Duski", "Resources", "geluiden.json")
    os.makedirs(os.path.dirname(uit), exist_ok=True)
    json.dump(bib, open(uit, "w"), ensure_ascii=False, separators=(",", ":"))
    print("geschreven:", os.path.normpath(uit), os.path.getsize(uit) // 1024, "KB")


DREMPEL = float(os.environ.get("DREMPEL", "1.2"))
if __name__ == "__main__":
    main()

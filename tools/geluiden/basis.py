"""Hulpfuncties voor de Duski-geluidencatalogus (#8).

Elk geluid = id, emoji, naam in 8 talen en 1-3 lagen voor de synthesemotor
(Duski/Audio/Synth.swift en duski-android audio/Synth.kt).
Talen in deze volgorde: nl|en|de|fr|es|it|ja|pt
"""

TALEN = ["nl", "en", "de", "fr", "es", "it", "ja", "pt"]


def N(s):
    delen = [d.strip() for d in s.split("|")]
    assert len(delen) == 8, f"naam heeft geen 8 talen: {s}"
    return dict(zip(TALEN, delen))


def _laag(e, g=1.0, s=None, **p):
    d = {"e": e}
    p = {k: v for k, v in p.items() if v is not None}
    if p:
        d["p"] = p
    if s:
        d["s"] = s
    if g != 1.0:
        d["g"] = g
    return d


def B(id, g=1.0):
    """Een van de 29 bestaande, met de hand gemaakte geluiden."""
    return _laag("bestaand", g, {"id": id})


def R(k="wit", hp=None, lp=None, lfo=None, diepte=None, lfo2=None, g=1.0):
    return _laag("ruis", g, {"k": k}, hp=hp, lp=lp, lfo=lfo, diepte=diepte, lfo2=lfo2)


def D(dichtheid, f, decay, q=None, var=None, bed=None, bedLp=None, golf=None, golfD=None, luid=None, g=1.0):
    return _laag("druppels", g, None, dichtheid=dichtheid, f=f, decay=decay, q=q, var=var, bed=bed,
                 bedLp=bedLp, golf=golf, golfD=golfD, luid=luid)


def W(periode, lp=None, hp=None, min=None, sweep=None, var=None, aanloop=None, k="roze", g=1.0):
    return _laag("golf", g, {"k": k}, periode=periode, lp=lp, hp=hp, min=min, sweep=sweep, var=var, aanloop=aanloop)


def T(f, n=None, roll=None, vib=None, vibD=None, trem=None, tremD=None, zweef=None, ruis=None,
      ruisLp=None, drift=None, even=None, g=1.0):
    return _laag("toon", g, None, f=f, n=n, roll=roll, vib=vib, vibD=vibD, trem=trem, tremD=tremD,
                 zweef=zweef, ruis=ruis, ruisLp=ruisLp, drift=drift, even=even)


def P(bpm, patroon="1", sub=None, f=None, decay=None, ruis=None, lp=None, jitter=None, swing=None,
      bed=None, bedLp=None, g=1.0):
    return _laag("puls", g, {"patroon": patroon}, bpm=bpm, sub=sub, f=f, decay=decay, ruis=ruis, lp=lp,
                 jitter=jitter, swing=swing, bed=bed, bedLp=bedLp)


def V(f, bereik=None, duur=None, herhaal=None, pauze=None, dichtheid=None, trill=None, var=None,
      harm=None, ruis=None, g=1.0):
    return _laag("vogel", g, None, f=f, bereik=bereik, duur=duur, herhaal=herhaal, pauze=pauze,
                 dichtheid=dichtheid, trill=trill, var=var, harm=harm, ruis=ruis)


def BL(basis, noten="0,2,4,7,9", dichtheid=None, decay=None, fm=None, fmI=None, helder=None, var=None, g=1.0):
    return _laag("bel", g, {"noten": noten}, basis=basis, dichtheid=dichtheid, decay=decay, fm=fm,
                 fmI=fmI, helder=helder, var=var)


def M(noten, klank="speeldoos", bpm=None, oct=None, legato=None, pauze=None, g=1.0):
    return _laag("melodie", g, {"noten": noten, "klank": klank}, bpm=bpm, oct=oct, legato=legato, pauze=pauze)


def G(id, emoji, naam, *lagen, premium=True):
    return {"id": id, "emoji": emoji, "titel": N(naam), "premium": premium, "lagen": list(lagen)}


def RIJ(id, emoji, naam, geluiden):
    return {"id": id, "emoji": emoji, "titel": N(naam), "geluiden": geluiden}

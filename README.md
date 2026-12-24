# Duski

🔒 Laatste security check: 2026-12-24 21:02 CET

[![Available on the App Store](https://developer.apple.com/assets/elements/badges/download-on-the-app-store.svg)](https://apps.apple.com/nl/app/id6806373286)
![App Store](https://img.shields.io/badge/App%20Store-live%20🟢-brightgreen)

**Duski** is een native iOS-app (SwiftUI) met slaapgeluiden en witte ruis, gericht op een wereldwijd publiek. Alle geluiden worden 100% op het toestel zelf gegenereerd via `AVAudioEngine` — geen opnames, geen streaming, geen rechtenrisico.

## Functies

- 🎚️ **Geluidenkiezer** — losse geluiden met eigen volumeslider, gegroepeerd per categorie (één geluid tegelijk actief, kiezen wisselt automatisch):
  - **Ruis** — wit, roze, bruin, grijs en blauw
  - **Natuur** — regen, golven, wind, kampvuur, kabbelende beek
  - **Lichaam & baby** — hartslag, baarmoedergeluiden, ademhaling, sussen (shhh), föhn
  - **Overige** — klankschaal, ventilator, trein, tikkende klok, vliegtuigcabine, autorijden, en eigen arrangementen geïnspireerd op rechtenvrije klassieke stukken (Bach, Pachelbel, Satie, Debussy)
- 👶 **Leeftijdsgroepen** — onboarding kiest tussen Baby/Kind/Tiener/Volwassene/Oudere; content en een veilige volumelimiet passen zich automatisch aan
- ⏱️ **Sleeptimer** — 15 tot 90 minuten, dooft geleidelijk uit in de laatste 30 seconden
- 🌌 **Screensaver-kiezer** — eigen SwiftUI/emoji-animaties per categorie (sterrenhemel, schaapjes tellen, kaarsvlam, wolkendek, en meer)
- 💤 **Achtergrondaudio** — blijft doorspelen als het scherm vergrendelt
- 💳 **Abonnement (StoreKit 2)** — 30 dagen gratis proefperiode, daarna maandelijks

## Vereisten

- iOS 26.4 of nieuwer
- iPhone en iPad

## Zelf bouwen

```bash
git clone git@github.com:EdCafferata/duski.git
cd duski
open Duski.xcodeproj
```

## Status

🟢 **Live in de App Store** sinds 27 november 2026 (nu v1.6 — 499 geluiden in 12 rijen, het eerste geluid van elke rij gratis en 30 seconden proberen bij elk vergrendeld geluid). Het abonnement (StoreKit 2, 30 dagen gratis proefperiode) is actief. Download: **[apps.apple.com/nl/app/id6806373286](https://apps.apple.com/nl/app/id6806373286)**.

Zie `onderzoek/00_PRODUCTCONCEPT.md` in deze repo voor het volledige productconcept en de onderliggende research.

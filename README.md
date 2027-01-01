# Duski

🔒 Laatste security check: 2027-01-01 13:18 CET

[![Available on the App Store](https://developer.apple.com/assets/elements/badges/download-on-the-app-store.svg)](https://apps.apple.com/nl/app/id6806373286)
![App Store](https://img.shields.io/badge/App%20Store-live%20🟢-brightgreen)

**Duski** is een native iOS-app (SwiftUI) met slaapgeluiden en witte ruis, gericht op een wereldwijd publiek. Alle geluiden worden 100% op het toestel zelf gegenereerd via `AVAudioEngine` — geen opnames, geen streaming, geen rechtenrisico.

## Functies

- 🎚️ **499 geluiden in 12 rijen** — ruis, regen, water, wind & weer, natuur & dieren, vuur, lichaam & baby, huis & apparaten, reizen, tonen & meditatie, muziek (eigen arrangementen van rechtenvrije stukken) en mixen. Eén geluid tegelijk actief, met volumeslider
- 🔎 **Zoeken en favorieten** — zoek op naam in alle talen; lang indrukken bewaart een geluid als favoriet
- ✨ **Voor jou** — een gratis mix die past bij de gekozen leeftijd
- 🎧 **Gratis proberen** — het eerste geluid van elke rij is gratis, elk ander geluid kun je 30 seconden beluisteren
- 👶 **Leeftijdsgroepen** — onboarding kiest tussen Baby/Kind/Tiener/Volwassene/Oudere; content en een veilige volumelimiet passen zich automatisch aan
- ⏱️ **Sleeptimer** — 15 tot 90 minuten, dooft geleidelijk uit in de laatste 30 seconden
- 🌌 **Screensaver-kiezer** — eigen SwiftUI/emoji-animaties per categorie (sterrenhemel, schaapjes tellen, kaarsvlam, wolkendek, en meer)
- 💤 **Achtergrondaudio** — blijft doorspelen als het scherm vergrendelt
- 💳 **Abonnement (StoreKit 2)** — 30 dagen gratis proefperiode, daarna maandelijks

## Vereisten

- iOS 18.0 of nieuwer
- iPhone en iPad

## Zelf bouwen

```bash
git clone git@github.com:EdCafferata/duski.git
cd duski
open Duski.xcodeproj
```

## Status

🟢 **Live in de App Store** sinds 27 november 2026 (nu v1.6 — 499 geluiden in 12 rijen, het eerste geluid van elke rij gratis en 30 seconden proberen bij elk vergrendeld geluid). Versie 1.6.1 (tekstcorrectie: 84 kant-en-klare mixen in plaats van "onbeperkt mixen") is op 1 januari 2027 ingediend en wacht op beoordeling. Het abonnement (StoreKit 2, 30 dagen gratis proefperiode) is actief. Download: **[apps.apple.com/nl/app/id6806373286](https://apps.apple.com/nl/app/id6806373286)**.

Zie `onderzoek/00_PRODUCTCONCEPT.md` in deze repo voor het volledige productconcept en de onderliggende research.

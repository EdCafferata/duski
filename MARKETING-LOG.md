# Duski — Marketing-log

## 2026-09-24
- Masterplan opgezet (MARKETING-PLAN.md).
- Duski bevestigd LIVE op **Google Play** (Apple nog in review).
- **TikTok studio-account ingericht** (@cafferatae → naam "The IT Crowd" + bio) via Claude-in-Chrome.
- **TikTok-startpakket #01** klaar (marketing/tiktok-batch-01.md): 12 video-concepten + profiel-setup + postritme + hashtag-banken.
- **Profielfoto** ✅ oranje iT CROWD-logo geüpload via Claude-in-Chrome.
- Openstaand voor Ed: Business-account voor klikbare link, voorwaarden-melding wegklikken, content filmen/uploaden.

## 2026-09-25
- **Eerste TikTok GEPOST** (publiek) op @cafferatae/The IT Crowd: clip #1 "Je eigen slaapmix in 10 seconden" (mixer-demo, 12s). Caption + 7 hashtags. Via Claude-in-Chrome → TikTok Studio.
- **Clip-pijplijn gevalideerd** (marketing/make_clip.py): screenshot + PIL-tekst + ffmpeg + bruine ruis → 1080x1920 mp4 (~6s render, ~460KB).
- **Learnings voor volgende posts (belangrijk):**
  1. TikTok Studio-upload: `tiktok.com/tiktokstudio/upload`, file-input via find→file_upload.
  2. Caption is een contenteditable combobox → **triple_click + type** (form_input/losse type werkt niet).
  3. Bij upload verschijnt dialoog "Automatische contentcontroles inschakelen?" → **Annuleren** (optioneel, geen voorwaarden).
  4. Nieuwe posts staan default op **"Alleen ik"** → na plaatsen op de Content-pagina de privacy-dropdown op **"Iedereen"** zetten.
  5. **Screenshots time-outen** op TikTok Studio (zware pagina) → werk via read_page/find, niet screenshot.
  6. Post komt eerst "Content wordt beoordeeld" → wordt vanzelf publiek.
- **Routine 15:12 (2 acties, drafts — Apple nog Waiting for Review, via ASC-API gecheckt):**
  1. **Lokalisatie-gap + ASO** (`marketing/LOKALISATIE-EN-ASO.md`): bevinding — de iOS-UI is **alleen Nederlands**
     (hardcoded, geen String Catalog), terwijl er een en-US-listing is. Daarom géén DE/FR/ES/…-store-teksten
     gepubliceerd; wel v1.1-lokalisatieplan + gevalideerde ASO-drafts (tekenlimieten gecheckt) voor NL (nu bruikbaar),
     EN en DE (na UI-vertaling) + keyword-richting FR/ES/PT/IT/JA + 6 screenshot-overlays. Lokale
     `fastlane/metadata/*/*_url.txt` gelijkgetrokken met live (cafferata.info/duski/…, alle 200).
  2. **Launch-kit** (`marketing/LAUNCH-KIT.md`): persbericht NL (bij livegang), 1-op-1-pitchtemplate, EN-press release +
     Product-Hunt-draft (beide pas na EN-UI). Ed-checklist aangevuld (v1.1-akkoord, citaat, promocodes, PH-account).
- **Routine 21:12 (2 acties, drafts — Apple nog WAITING_FOR_REVIEW via ASC-API; geen nieuwe mail van Ed):**
  1. **Monetisatie-voorstel** (`marketing/MONETISATIE-VOORSTEL.md`): review-prompt-timing (v1.1), jaarabonnement met
     3 prijsvarianten ter keuze, trial-lengte (pas na data), offer codes voor pers, win-back, sterkere paywall-copy
     (3.1.2(c)-elementen blijven). **Niets doorgevoerd — beslissingen Ed**; ook gevlagd: Play Console had op 30 aug
     nog geen abonnementsproduct.
  2. **YouTube long-form-pakket** (`marketing/YOUTUBE-LONGFORM.md`): 6 evergreen video's (titels/thumbnail-tekst NL,
     EN na v1.1), beschrijvingssjabloon met baby-veiligheidsregel, rechten-check (100 % procedureel + publiek-domein-
     composities), ffmpeg-productierecept (60 min opname → 8–10 u).
  - **Correctie:** TikTok-batch-01 (#1/#3/#5/#11) en MARKETING-PLAN §3 noemden onweer/oceaan/krekels — die
    geluiden zitten **niet** in Duski → vervangen door echte app-geluiden (geen misleidende clips).

## 2026-09-26
- **Routine 03:12 (2 acties, drafts — Apple nog WAITING_FOR_REVIEW via ASC-API; geen nieuwe mail van Ed):**
  1. **TikTok/Reels-pakket #02** (`marketing/tiktok-batch-02.md`): 12 nieuwe scripts (#13–#24) + serie "Mix van de week",
     gericht op uitleg (kleur-ruis, regen), POV/humor (hotel, vliegtuig, trein, klok, schaapjes) en de nog ongebruikte
     functies/geluiden (slaaptimer-fade, baby-modus-volumelimiet, föhn/sussen/baarmoeder, Satie/Debussy). Alles
     gecheckt tegen de code; claimregels (geen medische beloftes, veilig-slapen bij baby-clips) vastgelegd.
  2. **Launchdag-draaiboek** (`marketing/LAUNCHDAG-DRAAIBOEK.md`): trigger via ASC-API, volgorde van acties, site-snippets
     voor cafferata.info, LinkedIn-launchtekst, 1-op-1-follow-up voor al gepitchte NL-sites. **Bevinding:** release staat
     op **AFTER_APPROVAL** → Duski gaat automatisch live bij goedkeuring; routine moet dat zelf oppikken.

## 2026-10-10
- **Routine 12:12 (na ~2 weken stilstand; app stond dicht van 26 sep t/m 10 okt):** ASC-API → **Duski iOS v1.0 = READY_FOR_SALE,
  live sinds 26 sep 2026**. Launchdag-draaiboek fase 1 afgerond: site stond al goed (cafferata-site 5ee17f2), linkcheck 200,
  `MARKETING-PLAN.md` §0 + draaiboek bijgewerkt.
- **Follow-up "Duski nu ook voor iPhone"** 1-op-1 gemaild aan Kek Mama en Webwijzer (zie `marketing/NEDERLANDSE_BRONNEN.md`).
- Open voor Ed: LinkedIn-launchpost (tekst C), TikTok-launchclip, akkoord persbericht-citaat, follow-up Ouders van Nu/Baby portaal,
  v1.1-lokalisatie (EN-UI) vóór internationale marketing.
- **Routine 15:12:** geen nieuwe opdracht van Ed (2 "Claude???"-mails = paywall-screenshots, al verwerkt in de sessie van 13:45).
  ASC: v1.1 (build 7) = PREPARE_FOR_SUBMISSION → wacht op Eds Submit; v1.0 live. Download is gratis (ASC-prijsschema € 0,
  iTunes-lookup NL/US/DE = gratis; de eerdere "0,99"-lookup was cache).
  **Draft `marketing/V1.1-INTERNATIONALE-LAUNCH.md`:** feitenblad v1.1, EN-persbericht en Product-Hunt-tekst bijgewerkt
  (8 talen, jaarabonnement € 9,99 / $ 8.99, "eerste maand gratis"), screenshot-overlays voor 6 schermen in alle 8 talen,
  volgorde na livegang. Alles gated op v1.1 = READY_FOR_SALE; Android niet genoemd (Play heeft nog geen vertalingen/jaarplan).
- Open voor Ed: Submit v1.1, citaat/plaatsnaam EN-persbericht, Android-update vóór of ná internationale pers, sessie voor
  vertaalde screenshots, Product Hunt-account + datum.
- **Routine 18:12:** geen nieuwe mail van Ed; ASC ongewijzigd (v1.1 = PREPARE_FOR_SUBMISSION, v1.0 live).
  **Draft `marketing/SITE-V1.1-TEKSTEN.md`:** `cafferata.info/duski/` is alleen NL en noemt alleen het maandabonnement, terwijl
  alle 8 store-locales ernaar linken en v1.1 het jaarabonnement toevoegt. Draft bevat de NL-aanpassingen (index/support/voorwaarden)
  en volledige Engelse teksten voor `/duski/en/` (index, support, privacy, terms). **Niets op de site gewijzigd** — pas doorvoeren
  bij v1.1 READY_FOR_SALE en na Eds akkoord op de EN-privacy/terms.
- Open voor Ed (erbij): akkoord `/duski/en/`-opzet, EN-privacy/terms lezen, Android-jaarabonnement vs. "voorlopig alleen iPhone/iPad".

## 13 oktober 2026
- **Routine 09:12:** geen mail van Ed. ASC: **v1.1 = WAITING_FOR_REVIEW** (Ed heeft 13 okt 08:29 ingediend; submissions
  9471bd81 + 834963cb), beide abonnementen al APPROVED. Internationale launch/site-teksten blijven gated op READY_FOR_SALE.
- **Reactie Happinez** (13 okt 08:39, Elke, info@happinez.nl) op het persbericht van 10 okt: "Dank - we kijken ernaar."
  Geen actie nodig; niet opnieuw mailen (was het tweede en laatste bericht).
- **Routine 12:12:** Ed stuurde 11:09/11:22 drie Apple-mails door (geen opdracht erbij). **v1.1 = READY_FOR_SALE** (ASC + iTunes-lookup:
  1.1, release 13 okt 09:44, gratis, 8 talen). **NL-siteteksten doorgevoerd en gedeployed** (`cafferata-site` ce026eb): `duski/index.html`
  (maand- of jaarabonnement), `support.html` (proefperiode-tekst + vragen "wisselen maand/jaar" en "talen"), `voorwaarden.html`
  (beide abonnementen, datum 13 okt). Afwijking van de draft: "jaarabonnement op Android vanaf versie 1.1" i.p.v. "voorlopig alleen
  iPhone/iPad" (Play-jaarproduct bestaat, Android 1.1 wacht op Google-review).
- **Niet gedaan (wacht op Ed):** `/duski/en/`-pagina's (EN-privacy/terms eerst lezen), internationale pers/Product Hunt, vertaalde screenshots.
- **Routine 15:12:** Ed antwoordde 12:46 **"EN akkoord"** → `/duski/en/` gebouwd en gedeployed (`cafferata-site` e90c3c5):
  `en/index.html`, `en/support.html`, `en/privacy.html`, `en/terms.html` + taalwissel (NL: "English", EN: "Nederlands"), hreflang,
  sitemap. Alle 8 pagina's HTTP 200, md5 op de NAS gelijk. EN-wisselvraag volgt de NL-tekst (Apple- of Google-account).
- **Nog open (aan Ed gevraagd):** store-URL's van de 7 niet-NL-locales omzetten naar `/duski/en/…` (antwoord "URLs omzetten").
- **Routine 18:12:** Ed antwoordde 16:20 **"URLs omzetten"**. ASC-API weigert het op de live versie 1.1 (409: `supportUrl`/`marketingUrl`
  "cannot be edited at this time", `privacyPolicyUrl` "can not be modified in the current state") → de store-URL's zijn alleen bij een
  nieuwe versie te wijzigen. Voorbereid: `fastlane/metadata/{en-US,de-DE,es-ES,fr-FR,it,ja,pt-BR}/{support,marketing,privacy}_url.txt`
  wijzen nu naar `/duski/en/…` (nl-NL ongewijzigd). **Bij de volgende versie (1.1.1/1.2) via de API doorzetten vóór het indienen.**
  Tot dan komen niet-NL-bezoekers op de NL-pagina met de "English"-wisselknop.

## 6 november 2026 (sessie met Ed)
- **TikTok re-post:** POV-clip ("brain won't shut up", `scratch_marketing/duski-tiktok.mp4`) opnieuw geplaatst via TikTok Studio
  met een frisse EN-caption + hashtags (#cantsleep #insomnia #sleepsounds #brownnoise #rainsounds #sleeptok #asmr #duski),
  openbaar, account **The IT Crowd** (@cafferatae). Ed tikte zelf "Plaatsen". De 2 eerdere posts liepen nog niet (74 & 89
  weergaven, 0 likes). **Afgesproken: morgen een paar NIEUWE clips opnemen** uit de 24 concepten (`marketing/tiktok-batch-01/02.md`) —
  dezelfde clip vaker herposten knijpt het bereik af, nieuwe content is nodig.
- **Influencer-outreach (IG, gift iOS offer codes):** 3 nieuwe, live-geverifieerde baby-slaap-creators benaderd —
  @thehappysleepcompany (Erin, 27,9k), @lisas_little_sleepers (Lisa, 25,9k), @themamacoach.marina (Marina RN, 4,7k).
  Nu **9 verstuurd in november, 36 codes over**, nog geen DM-reacties op de 9. Tracker + codelijst: `scratch_marketing/`.

## 17 nov 2026
- **Mama Baas (BE, Lannoo)** heeft Duski opgenomen in een artikel over handige apps van ouders: https://www.mamabaas.be/momlife/algemeen/van-slaaprituelen-tot-gezinsplanning-deze-apps-maken-het-leven-van-ouders-net-iets (antwoord Lore De Vilder op onze tip van 12 okt). Zaterdag 21 nov gedeeld op hun Facebookpagina.
- Jesse Giezen (NL) maakt TikTok-filmpjes; iOS-code + 9 concepten gemaild.

## 19 nov 2026
- Perstip "Tip: Duski, a calm sleep sound app for iPhone and Android" aan stevejackr@macdailynews.com is **gebounced** (550 5.1.1, adres bestaat niet, 22:27). Niet opnieuw proberen op dat adres; MacDailyNews alleen via hun tipformulier als Ed dat wil.

## 6 dec 2026 (22:2x-routine)
- **Launchkit Duski 1.5 (draft)** — `marketing/LAUNCH-1.5-499-GELUIDEN.md`: social post NL+EN (beide store-links), 15-s TikTok/Shorts-concept,
  korte update-mail voor eerdere contacten (Ed beslist wie), één zin voor de influencer-DM. Niets gepubliceerd of verstuurd.

## 20 dec 2026 (inbox-run ~21:2x)
- **Oud en nieuw / vuurwerk (draft)**: `marketing/OUD-EN-NIEUW-VUURWERK.md` bevat een NL- en een EN-post (met beide store-links), een Shorts-concept van 10 s en één DM-zin. Bedoeld voor 27 tot 31 dec. Zonder medische claims. Niets gepubliceerd.

## 24 dec 2026 (inbox-run 15:18)
- **Vuurwerkpost ook in het Duits (draft)**: DE-versie voor Silvester toegevoegd aan `marketing/OUD-EN-NIEUW-VUURWERK.md`, met beide store-links. In de NL-post "veilige grens" vervangen door "vaste bovengrens" (geen veiligheidsclaim). Niets gepubliceerd.

## 24 dec 2026 (inbox-run 22:18)
- **Japanse jaarwisselingspost (draft)**: JA-versie toegevoegd aan `marketing/OUD-EN-NIEUW-VUURWERK.md`, met beide store-links. Invalshoek is 帰省 (familiebezoek), niet vuurwerk. Zonder medische claims, native check gewenst. Niets gepubliceerd.

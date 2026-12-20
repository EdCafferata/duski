#!/bin/zsh
# Zet de opgemaakte 1.6-screenshots klaar voor upload (uploadt NIETS):
#  iOS  → AppStore/Screenshots/<locale>/<toestel>/0N.png  (fastlane screenshots version:1.6)
#  Play → duski-android/fastlane/metadata/android/<locale>/images/phoneScreenshots/0N.png
set -e
cd "${0:A:h}"
IOS=../Screenshots
AND=${AND:-/Volumes/Backup-Ed/AI/duski-android/fastlane/metadata/android}
typeset -A IOSLOC=(en "en-US en-GB en-AU" nl nl-NL de de-DE fr fr-FR es "es-ES es-MX" it it pt-BR pt-BR ja ja)
typeset -A ANDLOC=(en en-US nl nl-NL de de-DE fr fr-FR es "es-ES es-419" it it-IT pt-BR pt-BR ja ja-JP)
for taal in ${(k)IOSLOC}; do
  for loc in ${=IOSLOC[$taal]}; do
    rm -rf "$IOS/$loc"; mkdir -p "$IOS/$loc/iPhone 6.9 Display" "$IOS/$loc/iPad Pro 13 inch"
    cp iphone-6.9/$taal/*.png "$IOS/$loc/iPhone 6.9 Display/"; cp ipad-13/$taal/*.png "$IOS/$loc/iPad Pro 13 inch/"
  done
  for loc in ${=ANDLOC[$taal]}; do
    d="$AND/$loc/images/phoneScreenshots"; rm -rf "$d"; mkdir -p "$d"; cp play/$taal/*.png "$d/"
  done
done
echo "iOS: $(find $IOS -name '*.png' | wc -l | tr -d ' ')  Play: $(find $AND -path '*phoneScreenshots*' -name '*.png' | wc -l | tr -d ' ')"

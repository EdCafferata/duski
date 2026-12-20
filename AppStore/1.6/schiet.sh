#!/bin/zsh
# Ruwe schermen voor de 1.6-screenshots (8 scènes per taal, iPhone 6.9" en iPad 13").
# Gebruikt een Debug-build (de demo-argumenten werken alleen in Debug).
# gebruik: AppStore/1.6/schiet.sh [taal …]   (standaard alle 8)  → AppStore/1.6/ruw/<toestel>/<taal>/<n>.png
set -e
cd "${0:A:h}/../.."
DD=${DD:-$HOME/duski-shots-dd}
APP="$DD/Build/Products/Debug-iphonesimulator/Duski.app"
UIT=${UIT:-"AppStore/1.6/ruw"}   # simctl kan niet op de SMB-NAS schrijven: zet UIT op een lokale map en kopieer daarna
IPH=${IPH:-"iPhone 17 Pro Max"}; IPAD=${IPAD:-"iPad Pro 13-inch (M5)"}
TALEN=(${@:-en de fr es it pt-BR ja nl})
(( $# )) || TALEN=(en de fr es it pt-BR ja nl)
typeset -A ZOEK=(en rain nl regen de Regen fr pluie es lluvia it pioggia pt-BR chuva ja 雨)
FAV='(regen_tent,vuur_haard,water_kalme_zee,muziek_brahms_speeldoos,natuur_krekels,toon_kom_c)'

schiet() { dev=$1; taal=$2; n=$3; shift 3
  xcrun simctl terminate "$dev" info.cafferata.duski 2>/dev/null || true
  xcrun simctl launch "$dev" info.cafferata.duski -AppleLanguages "($taal)" -AppleLocale "$taal" "$@" >/dev/null
  sleep 6
  mkdir -p "$UIT/$tag/$taal"; xcrun simctl io "$dev" screenshot --type=png "$UIT/$tag/$taal/$n.png" >/dev/null 2>&1
}

for dev in "$IPH" "$IPAD"; do
  tag=$([[ $dev == iPad* ]] && echo ipad || echo iphone)
  xcrun simctl boot "$dev" 2>/dev/null || true; xcrun simctl bootstatus "$dev" >/dev/null
  xcrun simctl ui "$dev" appearance light
  xcrun simctl status_bar "$dev" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
  xcrun simctl uninstall "$dev" info.cafferata.duski 2>/dev/null || true; xcrun simctl install "$dev" "$APP"
  for taal in $TALEN; do
    V=(-duski-leeftijdsgroep volwassene -favorieteGeluiden '()')
    schiet "$dev" $taal 1 $V -demoRij ruis
    schiet "$dev" $taal 2 $V -demoVoorJou YES
    schiet "$dev" $taal 3 -duski-leeftijdsgroep baby -favorieteGeluiden '()' -demoVoorJou YES
    schiet "$dev" $taal 4 $V -demoZoek "${ZOEK[$taal]}"
    schiet "$dev" $taal 5 -duski-leeftijdsgroep volwassene -favorieteGeluiden "$FAV" -demoRij favorieten
    schiet "$dev" $taal 6 $V -demoRij muziek -demoVoorproef bachprelude
    schiet "$dev" $taal 7 $V -demoGeluid regen_tent -demoTimer 30
    xcrun simctl uninstall "$dev" info.cafferata.duski; xcrun simctl install "$dev" "$APP"   # onboarding opnieuw tonen
    schiet "$dev" $taal 8
  done
done
echo "klaar: $(find $UIT -name '*.png' | wc -l | tr -d ' ') ruwe schermen"

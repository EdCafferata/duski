#!/bin/bash
# Bouwt de renderer uit de app-bronnen (zelfde motor als in de app).
cd "$(dirname "$0")"
A=../../../Duski/Audio
SRC=$(ls $A/*Generator.swift | grep -v "/GeluidGenerator.swift")
swiftc -O -o duskirender shim.swift main.swift $A/Synth.swift $A/Recept.swift $SRC 2>&1

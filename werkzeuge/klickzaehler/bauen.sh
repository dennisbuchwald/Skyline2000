#!/bin/sh
# Builds the click counter for Intel and Apple Macs. bauen.sh [OUTDIR]
cd "$(dirname "$0")" && O=${1:-../../spiel/mac} && mkdir -p "$O"
clang -O2 -Wall -Wno-unused-parameter -dynamiclib -fvisibility=hidden -arch arm64 -arch x86_64 -mmacosx-version-min=11.0 -framework ApplicationServices klickzaehler.c -o "$O/libklickzaehler.dylib" && codesign -f -s - "$O/libklickzaehler.dylib"

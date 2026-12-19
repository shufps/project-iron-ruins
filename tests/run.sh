#!/bin/bash
set -eu
mkdir -p build/home screenshots
awk '$1=="al" && $3~/^\.[A-Za-z][A-Za-z0-9_]*$/ {print substr($3,2)"=0x"$2}' build/labels > build/symbols.lua
export HOME="$PWD/build/home" QT_QPA_PLATFORM=offscreen SDL_AUDIODRIVER=dummy
if [[ "${1-}" == audio ]]; then export SDL_AUDIODRIVER=disk SDL_DISKAUDIOFILE="$PWD/build/audio.raw"; fi
export RUINS="$PWD"
mkdir -p "$HOME/.fceux"
printf "SDL.VideoDriver = 2\nSDL.ShowGuiMessages = 0\n" > "$HOME/.fceux/fceux.cfg"
timeout 120 fceux --sound 1 --pal 0 --newppu 1 --loadlua "$PWD/tests/${1-smoke}.lua" "$PWD/iron_ruins.nes" >build/emulator.log 2>&1 || { cat build/emulator.log; exit 1; }
python3 tests/capture.py
tail -1 build/states
grep -q '^PASS ' build/states
cp build/states "build/${1-smoke}.log"
if [[ "${1-}" == audio ]]; then
 python3 -c 'from array import array
from pathlib import Path
pcm=array("h", Path("build/audio.raw").read_bytes())
assert len(pcm)>120000 and max(pcm)-min(pcm)>1000
print("PCM samples",len(pcm),"range",min(pcm),max(pcm))'
fi

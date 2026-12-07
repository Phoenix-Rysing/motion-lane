#!/usr/bin/env bash
# Smoke test: scaffold -> check -> sheet -> 1s draft render with audio. Fails loudly on any break.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
motion() { node "$root/bin/motion.mjs" "$@"; }  # test this checkout, not whatever is on PATH
d=$(mktemp -d)/film
motion new "$d" >/dev/null
motion check "$d"
motion sheet "$d" --strip 1 --poster 1 >/dev/null
for f in contact phone strip poster; do test -s "$d/out/$f.png"; done
motion sheet "$d" --at 0.5,1.5 >/dev/null && test -s "$d/out/storyboard.png"
if motion sheet "$d" --at 99 2>/dev/null; then echo "--at accepted a time past the end"; exit 1; fi
out=$(motion render "$d" --to 1 --sub 1 --fps 30 2>/dev/null)
streams=$(ffprobe -v error -show_entries stream=codec_type -of csv=p=0 "$out" | sort | tr '\n' ' ')
[ "$streams" = "audio video " ] || { echo "expected audio+video, got: $streams"; exit 1; }
dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$out")
awk -v d="$dur" 'BEGIN { exit !(d > 0.95 && d < 1.1) }' || { echo "bad duration $dur"; exit 1; }
# sound pass after picture lock keeps the picture and lands near -14 LUFS
motion render "$d" --to 1 --sub 1 --fps 30 --audio-only >/dev/null 2>&1
lufs=$(ffmpeg -hide_banner -nostats -i "$out" -af ebur128=framelog=quiet -f null - 2>&1 | awk '/^ +I:/ {print $2}')
awk -v l="$lufs" 'BEGIN { exit !(l > -16 && l < -12) }' || { echo "bad loudness $lufs"; exit 1; }
# footage -> frame sequence that M.clip reads
ffmpeg -hide_banner -loglevel error -y -f lavfi -i testsrc=size=320x240:rate=25 -t 1 "$d/in.mp4"
( cd "$d" && motion clip in.mp4 --size 160x120 --fps 10 >/dev/null 2>&1 )
python3 -c "import json,sys; m=json.load(open(sys.argv[1])); assert m['frames']==10 and m['width']==160, m" "$d/assets/clips/in/meta.json"
# check must catch a contract violation
sed -i 's/const B = grid/const JUNK = Math.random(); const B = grid/' "$d/index.html"
if motion check "$d" 2>/dev/null; then echo "check missed Math.random"; exit 1; fi
rm -rf "$(dirname "$d")"
echo "smoke: ok"

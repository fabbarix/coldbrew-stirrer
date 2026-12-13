#!/usr/bin/env bash
# Regenerate the pictures used by docs/BUILDING.md and the README.
# Needs a display: run under xvfb-run on a headless machine.
set -euo pipefail
cd "$(dirname "$0")"
OUT=../docs/img
mkdir -p "$OUT"
# step : camera (translate x,y,z, rotate x,y,z, distance)
declare -A CAM=(
  [0]="-10,0,45,68,0,25,800"
  [1]="0,0,-5,58,0,25,520"
  [2]="10,-20,20,58,0,25,430"
  [3]="-15,0,35,62,0,25,400"
  [4]="-20,0,30,72,0,25,460"
  [5]="-5,0,0,100,0,35,420"
  [6]="-15,0,30,60,0,25,420"
  [7]="15,0,30,58,0,30,420"
  [8]="0,0,0,66,0,25,560"
  [9]="-10,0,30,74,0,25,560"
  [10]="0,0,-30,66,0,25,640"
)
render() {
    local step="$1"
    openscad -q -o "$OUT/step-$(printf '%02d' "$step").png" --imgsize=1200,900 --colorscheme=Tomorrow \
        --camera="${CAM[$step]}" -D 'part="illustration"' -D "illustration_step=$step" \
        -D '$fs=0.8' -D '$fa=8' coldbrew_stirrer.scad
    echo "rendered step $step"
}
for s in "${!CAM[@]}"; do render "$s" & if (( $(jobs -r | wc -l) >= ${JOBS:-2} )); then wait -n; fi; done
wait

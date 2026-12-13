#!/usr/bin/env bash
# Export every printable part as STL and 3MF into cad/build/.
# Usage: cad/build.sh [-D 'name=value' ...]   (extra args go straight to OpenSCAD)
#        FORMATS="stl" cad/build.sh            (default: "stl 3mf")
set -euo pipefail
cd "$(dirname "$0")"
PARTS=(coupon coupon_threads coupon_rim
       rim_ring deck motor_cup motor_clamp gear_cover electronics_cover spindle gear pinion
       bearing_spacer drip_skirt collet collet_nut screw_knob screw_pad button_plunger stand)
JOBS="${JOBS:-2}"
export FORMATS="${FORMATS:-stl 3mf}"
mkdir -p build
export_part() {
    local part="$1"; shift
    for fmt in $FORMATS; do
        openscad -q -o "build/${part}.${fmt}" -D "part=\"${part}\"" "$@" coldbrew_stirrer.scad
    done
    echo "built ${part}"
}
export -f export_part
printf '%s\n' "${PARTS[@]}" | xargs -P "$JOBS" -I{} bash -c 'export_part "$@"' _ {} "$@"

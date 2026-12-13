#!/usr/bin/env bash
# Export every printable part as STL into cad/build/.
# Usage: cad/build.sh [-D 'name=value' ...]   (extra args go straight to OpenSCAD)
set -euo pipefail
cd "$(dirname "$0")"
PARTS=(rim_ring deck motor_cup motor_clamp gear_cover electronics_cover spindle gear pinion
       bearing_spacer drip_skirt collet collet_nut screw_knob screw_pad button_plunger stand coupon)
JOBS="${JOBS:-2}"
mkdir -p build
export_part() {
    local part="$1"; shift
    openscad -q -o "build/${part}.stl" -D "part=\"${part}\"" "$@" coldbrew_stirrer.scad
    echo "built ${part}"
}
export -f export_part
printf '%s\n' "${PARTS[@]}" | xargs -P "$JOBS" -I{} bash -c 'export_part "$@"' _ {} "$@"

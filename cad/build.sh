#!/usr/bin/env bash
# Export every printable part as STL and 3MF into cad/build/<variant>/.
# Usage: cad/build.sh [-D 'name=value' ...]   (extra args go straight to OpenSCAD)
#        VARIANTS="orbital" FORMATS="stl" cad/build.sh
# Defaults: VARIANTS="fixed orbital", FORMATS="stl 3mf"
set -euo pipefail
cd "$(dirname "$0")"
COMMON=(coupon coupon_threads coupon_rim rim_ring spindle bearing_spacer drip_skirt collet collet_nut
        screw_knob screw_pad button_plunger stand)
FIXED=(deck motor_cup motor_clamp gear_cover electronics_cover gear pinion)
ORBITAL=(orbital_deck turntable ring_plate planet drive_pinion motor_cap)
JOBS="${JOBS:-2}"
export FORMATS="${FORMATS:-stl 3mf}"
export_part() {
    local variant="$1" part="$2"; shift 2
    for fmt in $FORMATS; do
        openscad -q -o "build/${variant}/${part}.${fmt}" -D "variant=\"${variant}\"" -D "part=\"${part}\"" "$@" coldbrew_stirrer.scad
    done
    echo "built ${variant}/${part}"
}
export -f export_part
for variant in ${VARIANTS:-fixed orbital}; do
    case "$variant" in
        fixed)   parts=("${COMMON[@]}" "${FIXED[@]}") ;;
        orbital) parts=("${COMMON[@]}" "${ORBITAL[@]}") ;;
        *) echo "unknown variant: $variant" >&2; exit 1 ;;
    esac
    mkdir -p "build/${variant}"
    printf '%s\n' "${parts[@]}" | xargs -P "$JOBS" -I{} bash -c 'export_part "$@"' _ "$variant" {} "$@"
done

#!/bin/sh
set -eu

provider=/usr/lib/cups/driver/foo2zjs
models=$("$provider" list)
model=foo2zjs:0/ppd/foo2zjs/Oki-C5200.ppd
printf '%s\n' "$models" | grep -Fq "\"$model\""
source=$(mktemp)
trap 'rm -f -- "$source"' EXIT
"$provider" cat "$model" > "$source"
grep -Fq '*FoomaticIDs: Oki-C5200 foo2hiperc' "$source"
grep -Fq 'foo2hiperc-wrapper' "$source"

# The C5250n has optional duplex hardware. Limit this profile to simplex.
sed -e '/^\*OpenUI \*Duplex\//,/^\*CloseUI: \*Duplex/d' \
    -e 's/ColorMode/ColorModel/g' -e 's/ColorModel Monochrome/ColorModel Gray/g' \
    -e 's/ColorModel=Monochrome/ColorModel=Gray/g' -e 's/ColorModel: Monochrome/ColorModel: Gray/g' \
    "$source" > /opt/oki/c5200-simplex.ppd
cupstestppd -q /opt/oki/c5200-simplex.ppd
printf 'Selected Debian CUPS model %s\n' "$model"

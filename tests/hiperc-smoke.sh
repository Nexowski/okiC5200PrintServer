#!/bin/sh
set -eu
export LC_ALL=C

fixture="$(dirname "$0")/test-page.ps"
workdir=$(mktemp -d)
trap 'rm -rf -- "$workdir"' EXIT

if command -v dpkg-query >/dev/null 2>&1; then
    dpkg-query -W ghostscript printer-driver-foo2zjs printer-driver-foo2zjs-common
fi

check_stream() {
    mode=$1
    shift
    foo2hiperc-wrapper -p 1 -r 600x600 -d 1 "$@" "$fixture" > "$workdir/$mode.hc"
    hipercdecode -o < "$workdir/$mode.hc" > "$workdir/$mode.txt"
    grep -Fq '@PJL ENTER LANGUAGE=HIPERC' "$workdir/$mode.txt"
    grep -Eq 'RECTYPE 1 \(' "$workdir/$mode.txt"
    grep -Eq 'plane=3,' "$workdir/$mode.txt"
}

check_stream mono
if grep -Eq 'plane=[012],' "$workdir/mono.txt"; then
    echo "Monochrome stream contains color planes" >&2
    exit 1
fi

check_stream color -c
for plane in 0 1 2; do
    grep -Fq "plane=$plane," "$workdir/color.txt"
done

if [ -n "${HIPERC_OUTPUT_DIR:-}" ]; then
    cp "$workdir/mono.hc" "$workdir/color.hc" "$workdir/mono.txt" "$workdir/color.txt" "$HIPERC_OUTPUT_DIR/"
fi

printf 'Decoded monochrome and CMYK HiPer-C streams on %s\n' "$(uname -m)"

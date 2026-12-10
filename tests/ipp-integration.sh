#!/bin/sh
set -eu
export LC_ALL=C
uri=ipp://oki-bridge:631/printers/OKI
tests=/opt/oki-tests
workdir=$(mktemp -d)
trap 'rm -rf -- "$workdir"' EXIT

ipptool -tv -T 10 "$uri" "$tests/capabilities.test"
gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -sPAPERSIZE=a4 \
    -sOutputFile="$workdir/test.pdf" "$tests/test-page.ps"
gs -q -dBATCH -dNOPAUSE -sDEVICE=jpeg -r72 -sPAPERSIZE=a4 \
    -sOutputFile="$workdir/test.jpg" "$tests/test-page.ps"
cupsfilter -o media=A4 -m application/vnd.cups-raster \
    "$workdir/test.pdf" > "$workdir/test.raster"
FINAL_CONTENT_TYPE=image/pwg-raster /usr/lib/cups/filter/rastertopwg \
    1 test fixture 1 '' "$workdir/test.raster" > "$workdir/test.pwg"
FINAL_CONTENT_TYPE=image/urf /usr/lib/cups/filter/rastertopwg \
    1 test fixture 1 '' "$workdir/test.raster" > "$workdir/test.urf"

check_job() {
    format=$1 mode=$2 file=$3
    ipptool -tv -T 10 -d "format=$format" -d "mode=$mode" -f "$file" "$uri" "$tests/print.test"
    attempts=0
    while :; do
        set -- /tmp/capture-*.hc
        [ -f "$1" ] && break
        attempts=$((attempts + 1))
        [ "$attempts" -lt 60 ] || { echo "No AppSocket output for $format $mode" >&2; exit 1; }
        sleep 1
    done
    mv "$1" "$workdir/job.hc"
    hipercdecode -o < "$workdir/job.hc" > "$workdir/job.txt"
    grep -Fq '@PJL ENTER LANGUAGE=HIPERC' "$workdir/job.txt"
    grep -Fq 'plane=3,' "$workdir/job.txt"
    if [ "$mode" = color ]; then
        for plane in 0 1 2; do grep -Fq "plane=$plane," "$workdir/job.txt"; done
    elif grep -Eq 'plane=[012],' "$workdir/job.txt"; then
        echo "Unexpected color plane in monochrome job" >&2
        exit 1
    fi
}

check_job application/pdf monochrome "$workdir/test.pdf"
check_job application/pdf color "$workdir/test.pdf"
check_job image/jpeg color "$workdir/test.jpg"
check_job image/pwg-raster color "$workdir/test.pwg"
check_job image/urf color "$workdir/test.urf"

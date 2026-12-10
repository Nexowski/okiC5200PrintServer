#!/bin/sh
set -eu
export LC_ALL=C
mkdir -p /run/dbus
rm -f /run/dbus/system_bus_socket
bus_pid=$(dbus-daemon --system --fork --nopidfile --print-pid=1)
trap 'avahi-daemon --kill 2>/dev/null || :; kill "$bus_pid" 2>/dev/null || :' EXIT
avahi-daemon --daemonize --no-chroot

attempt=0
while :; do
    services=$(avahi-browse --resolve --parsable --terminate _ipp._tcp)
    if printf '%s\n' "$services" | awk -F ';' '
        $1 == "=" && $7 == "oki-bridge.local" && $9 == "631" &&
        /"rp=printers\/OKI"/ && /"pdl=[^"]*application\/pdf/ { found = 1 }
        END { exit !found }
    '; then
        printf '%s\n' "$services"
        break
    fi
    attempt=$((attempt + 1))
    [ "$attempt" -lt 10 ] || { printf '%s\n' "$services" >&2; exit 1; }
    sleep 2
done

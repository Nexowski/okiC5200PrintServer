#!/bin/sh
set -eu
export LC_ALL=C

queue=${QUEUE_NAME:-OKI}
host=${PRINTER_HOST:?Set PRINTER_HOST to the printer address or isolated capture host}
port=${PRINTER_PORT:-9100}
lan=${IPP_LAN_CIDR:-}
discovery=${ENABLE_DISCOVERY:-0}

fail() { printf '%s\n' "$*" >&2; exit 1; }
case "$queue" in *[!A-Za-z0-9_-]*) fail 'Invalid QUEUE_NAME' ;; esac
case "$host" in -*|*[!A-Za-z0-9.-]*) fail 'PRINTER_HOST must be an IPv4 address or DNS name' ;; esac
case "$port" in *[!0-9]*|??????*) fail 'Invalid PRINTER_PORT' ;; esac
[ "$port" -ge 1 ] && [ "$port" -le 65535 ] || fail 'Invalid PRINTER_PORT'
case "$discovery" in 0|1) ;; *) fail 'ENABLE_DISCOVERY must be 0 or 1' ;; esac
if [ -n "$lan" ]; then
    printf '%s\n' "$lan" | awk -F '[./]' '
        NF != 5 { exit 1 }
        { for (i=1; i<=5; i++) if ($i !~ /^[0-9]+$/ || $i > 255) exit 1 }
        $5 < 1 || $5 > 32 { exit 1 }
    ' || fail 'IPP_LAN_CIDR must be a non-default IPv4 subnet'
    case "$lan" in *[!0-9./]*) fail 'Invalid IPP_LAN_CIDR' ;; esac
fi

mkdir -p /run/cups /run/dbus
rm -f /run/cups/cups.sock
server=/run/cups/bridge.conf
files=/run/cups/bridge-files.conf
cat /etc/cups/cups-files.conf > "$files"
printf '\nServerRoot /etc/cups\nErrorLog stderr\nAccessLog stderr\nPageLog\n' >> "$files"
{
    printf 'Listen /run/cups/cups.sock\n'
    if [ -n "$lan" ]; then
        printf 'Listen 0.0.0.0:631\n'
    else
        printf 'Listen 127.0.0.1:631\n'
    fi
    if [ "$discovery" = 1 ]; then
        [ -n "$lan" ] || fail 'Discovery requires IPP_LAN_CIDR'
        printf 'BrowseLocalProtocols dnssd\nBrowseDNSSDSubTypes _cups\nServerAlias %s.local\n' "$(hostname)"
        printf 'Browsing Yes\n'
    else
        printf 'Browsing No\n'
    fi
    cat <<'CONF'
WebInterface No
DefaultAuthType Basic
PreserveJobFiles No
MaxJobs 32
FilterLimit 100
<Location />
  Order deny,allow
  Deny all
  Allow localhost
CONF
    if [ -n "$lan" ]; then
        printf '  Allow %s\n' "$lan"
    fi
    cat <<'CONF'
</Location>
<Location /admin>
  Order deny,allow
  Deny all
  Allow localhost
</Location>
<Policy default>
  <Limit Get-Printer-Attributes Get-Job-Attributes Get-Jobs CUPS-Get-Printers CUPS-Get-Default Validate-Job Print-Job Create-Job Send-Document Close-Job>
    Order deny,allow
  </Limit>
  <Limit All>
    AuthType Default
    Require user @SYSTEM
    Order deny,allow
    Deny all
    Allow localhost
  </Limit>
</Policy>
CONF
} > "$server"

if [ "$discovery" = 1 ]; then
    rm -f /run/dbus/system_bus_socket /run/avahi-daemon/pid /run/avahi-daemon/socket
    dbus-daemon --system --fork --nopidfile
    avahi-daemon --daemonize --no-chroot
fi

cupsd -t -c "$server" -s "$files"
cupsd -f -c "$server" -s "$files" &
pid=$!
trap 'kill "$pid" 2>/dev/null || :; wait "$pid" 2>/dev/null || :' EXIT
trap 'exit 143' TERM
trap 'exit 130' INT
export CUPS_SERVER=/run/cups/cups.sock
attempt=0
until lpstat -r 2>/dev/null | grep -Fxq 'scheduler is running'; do
    kill -0 "$pid" 2>/dev/null || fail 'CUPS exited during startup'
    attempt=$((attempt + 1))
    [ "$attempt" -lt 30 ] || fail 'CUPS did not become ready'
    sleep 1
done

share=false
[ -z "$lan" ] || share=true
if [ ! -s "/etc/cups/ppd/$queue.ppd" ]; then
    lpadmin -p "$queue" -P /opt/oki/c5200-simplex.ppd -v "socket://$host:$port" \
        -o PageSize=A4 -o cupsSNMPSupplies=false -o cupsIPPSupplies=false
fi
lpadmin -p "$queue" -v "socket://$host:$port/?waiteof=false&snmp=false" \
    -o "printer-is-shared=$share" -o job-sheets-default=none,none -E
wait "$pid"

---
name: security-review
description: Use when reviewing changes to listener exposure, CUPS administration, RouterOS firewall boundaries, container privileges or handling of job data.
---

# Security Review

1. Enumerate intended listeners, IPv4 and IPv6 routes, multicast scope, container mounts and privilege needs. Review retention of spool files and logs.
2. Inspect CUPS access policy and RouterOS forwarding, NAT, VLAN and bridge behavior. Verify that discovery and IPP stay within the intended client LAN and that remote administration is unavailable.
3. Test reachability from controlled trusted and disallowed segments using the resolved service address. Record results for both IP families and verify offline operation.

On the Linux service host and an authorized client, respectively, inspect listeners and test the intended print port.

```sh
ss -lntup
nc -vz -w 3 "$BRIDGE_HOST" "$IPP_PORT"
```

Acceptance requires access from trusted clients, failed connection attempts from disallowed segments and local-only administration. Production router changes require explicit human approval and manual execution.

[CUPS access configuration](https://openprinting.github.io/cups/doc/man-cupsd.conf.html) · [RouterOS manual](https://manual.mikrotik.com/) · [Docker port publishing](https://docs.docker.com/engine/network/port-publishing/)

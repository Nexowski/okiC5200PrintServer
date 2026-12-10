---
name: mikrotik-routeros
description: Use when designing, reviewing or diagnosing RouterOS container deployment, LAN veth placement, USB storage or rollback for this bridge.
---

# Mikrotik Routeros

1. Start with read-only checks from the hAP ax3. Match the RouterOS version, architecture and installed packages to the official manual before drafting deployment commands.
2. Map the veth, client bridge or VLAN, printer DHCP lease and USB paths. Verify that trusted clients can receive multicast and that WAN and guest paths lack access.
3. Draft the deployment and rollback together. Preserve queue state and the previous image. Require explicit human approval before any production configuration change, firmware update, disk formatting or restart. Keep production execution manual.

```routeros
/system/resource/print
/system/package/print
/disk/print
/interface/bridge/port/print
/ip/dhcp-server/lease/print
```

Acceptance requires a reviewed read-only inventory, an import and rollback procedure for the installed version, and evidence for LAN discovery, USB persistence and automatic start before production sign-off.

[MikroTik Container](https://help.mikrotik.com/docs/spaces/ROS/pages/84901929/Container?src=breadcrumbs-parent) · [RouterOS manual](https://manual.mikrotik.com/)

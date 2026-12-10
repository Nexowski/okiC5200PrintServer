---
name: printing-protocols
description: Use for IPP behavior, driverless capability mapping, document formats, DNS-SD publication or native print client interoperability.
---

# Printing Protocols

1. Identify the client, IPP operation and document format. Check the applicable PWG profile and the deployed CUPS or PAPPL version.
2. Trace the format from job submission to HiPer-C output. Compare the live IPP capability attributes with the discovered SRV target, TXT resource path and format list.
3. Exercise discovery from another host on the client LAN. Verify native Apple, Android, Windows and Linux paths separately from PWG conformance.

On a test LAN, set `IPP_URI` to the resolved queue URI. Supply the CUPS test file from the local installation.

```sh
avahi-browse --resolve --terminate _ipp._tcp
ipptool -tv "$IPP_URI" get-printer-attributes.test
```

Acceptance requires a reachable discovered queue and matching IPP and DNS-SD claims backed by format-specific conversion tests. Record any untested clients and avoid certification claims.

[PWG IPP Everywhere](https://pwg.org/ipp/everywhere.html) · [IPP semantics](https://www.rfc-editor.org/rfc/rfc8011) · [mDNS](https://www.rfc-editor.org/rfc/rfc6762) · [DNS-SD](https://www.rfc-editor.org/rfc/rfc6763) · [CUPS ipptool](https://openprinting.github.io/cups/doc/man-ipptool.html) · [PAPPL](https://www.msweet.org/pappl/)

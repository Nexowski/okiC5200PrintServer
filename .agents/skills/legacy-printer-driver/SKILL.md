---
name: legacy-printer-driver
description: Use for OKI C5250n model matching, PPD selection, foo2hiperc conversion or diagnosing HiPer-C output.
---

# Legacy Printer Driver

1. Check Debian inventories for both architectures and inspect the upstream model data. Treat the C5200 PPD as a C5250n candidate until verified on the device.
2. Run the existing conversion smoke test. When a CUPS server is available, inspect the installed model provider and verify the actual queue's filter path against a capture backend.
3. For an operator-initiated physical test, verify the backend address and port, then record mono and color output, margins, clipping and media behavior.

```sh
docker compose build
docker compose run --rm hiperc-smoke
lpinfo -m | grep -i c5200
```

Acceptance requires the expected monochrome and CMYK planes in decoded streams on both architectures. Model compatibility also requires observed physical output.

[foo2zjs source](https://github.com/OpenPrinting/foo2zjs) · [Debian C5200 PPD inventory](https://sources.debian.org/src/foo2zjs/20200505dfsg0-3/PPD) · [Debian wrapper manual](https://manpages.debian.org/trixie/printer-driver-foo2zjs-common/foo2hiperc-wrapper.1.en.html) · [CUPS lpinfo](https://openprinting.github.io/cups/doc/man-lpinfo.html)

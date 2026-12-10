# Architecture and standards

## Decision

Use Debian trixie slim and evaluate the classic CUPS 2.x queue first. Debian supplies the encoder and decoder on both architectures, the wrapper and CUPS model provider in its common package, and Foomatic and raster filters in cups-filters. Debian's foo2zjs source contains an Oki C5200 PPD. Inspect the model provider with `lpinfo -m` during queue implementation because the package's installed-file list does not enumerate individual generated PPDs. OKI service documentation groups the C5250 and C5200 under HiPer-C. Treat the C5200 PPD as a candidate and verify it on the C5250n. [amd64 files](https://packages.debian.org/trixie/amd64/printer-driver-foo2zjs/filelist) · [arm64 files](https://packages.debian.org/trixie/arm64/printer-driver-foo2zjs/filelist) · [common files](https://packages.debian.org/trixie/all/printer-driver-foo2zjs-common/filelist) · [Debian PPD source](https://sources.debian.org/src/foo2zjs/20200505dfsg0-3/PPD) · [OKI service manual](https://wonghoi.humgar.com/blog/wp-content/uploads/2020/10/C3200N_Service_Manual.pdf#page=18)

The Ghostscript Printer Application packages foo2zjs and uses PAPPL, pappl-retrofit and the cups-filters 2.x libraries. It remains a candidate if shared CUPS queues fail the required capability or native-client tests. Its upstream build has more integration dependencies than the initial Debian package route. The runtime footprint of both approaches is unmeasured. [Ghostscript Printer Application](https://github.com/OpenPrinting/ghostscript-printer-app) · [CUPS driver transition](https://openprinting.github.io/cups/drivers.html)

## Intended data path

```text
Native print client -> IPP/CUPS -> cups-filters/Foomatic/Ghostscript
                    -> foo2hiperc -> AppSocket/TCP -> TP-Link bridge -> OKI
```

Use the CUPS DNS-SD publisher with Avahi and D-Bus. Test publication and resolution from a real LAN client on the same multicast segment as the RouterOS veth. Keep USB-backed queue state and spool across container restarts. Configure printer IP, backend port, queue name and LAN access as deployment settings. TCP 9100 is a candidate backend port from the wrapper documentation. Verify it against the actual device. [Debian CUPS discovery guide](https://wiki.debian.org/CUPSAirPrint) · [foo2hiperc wrapper](https://manpages.debian.org/trixie/printer-driver-foo2zjs-common/foo2hiperc-wrapper.1.en.html) · [RouterOS Container manual](https://help.mikrotik.com/docs/spaces/ROS/pages/84901929/Container)

## Interoperability gates

- Verify IPP 2.0, DNS-SD, PWG Raster and JPEG JFIF for the color IPP Everywhere target. Test PDF as well. Use the PWG test suite and inspect capabilities using `Get-Printer-Attributes`. [PWG IPP Everywhere](https://pwg.org/ipp/everywhere.html) · [PWG test suite](https://www.pwg.org/ippeveselfcert/)
- For iOS and macOS, verify Apple Raster (`image/urf`), DNS-SD universal subtype discovery, and the URF values the queue actually accepts. Debian ships `rastertopdf` and `pdftoraster`. Verify that CUPS routes each input through the selected PPD and into a decodable HiPer-C stream. [Debian CUPS AirPrint guide](https://wiki.debian.org/CUPSAirPrint) · [filter package files](https://packages.debian.org/trixie/arm64/cups-filters-core-drivers/filelist)
- Test Android's built-in printing, Windows 11 with the Microsoft IPP Class Driver and Linux with a driverless queue. Record OS versions, discovery, negotiated format and rendered output for each. Treat Mopria and AirPrint as interoperability targets. [Microsoft inbox IPP driver](https://learn.microsoft.com/en-us/windows-hardware/drivers/print/end-of-servicing-plan-for-third-party-printer-drivers-on-windows)
- Start capability mapping with plain A4, simplex, 600 dpi, color and monochrome. Verify margins and actual raster modes before publishing. The C5250n datasheet lists duplex as optional. [OKI C5250 datasheet](https://colour-laser-printers.co.uk/pdfs/01161601.pdf)

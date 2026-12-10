# Implementation plan

| Phase | Acceptance criteria | Status |
|---|---|---|
| 1. Research | Verify model family, Debian package contents and upstream paths. Compare CUPS and PAPPL. | Source review complete. CUPS selected provisionally. |
| 2. HiPer-C | Generate and decode mono and color HiPer-C streams offline on both architectures. Test both on the physical C5250n and inspect the pages. | Windows x86-64 conversion and decode passed. Debian amd64/arm64 runs and physical evidence pending. |
| 3. Print server | Submit IPP jobs through CUPS to an isolated AppSocket capture. Apply queue settings idempotently and verify restart preserves configuration. | CUPS entrypoint, persistent Compose volumes and capture implemented. Local capture test passed. Container and restart tests pending. |
| 4. Driverless discovery | Print PDF, JPEG, PWG Raster and Apple Raster to capture. Verify DNS-SD externally and compare SRV/TXT data with live IPP capabilities. | IPP format and DNS-SD checks implemented. Live CUPS and Avahi results pending. |
| 5. Capabilities | Verify raster types, media, margins, simplex, resolution and color modes against the conversion and physical output. Keep unsupported features out of IPP and DNS-SD. | Pending |
| 6. Production ARM64 | Build both architectures, export a single-platform Docker archive with checksum, verify RouterOS import and measure peak RAM, CPU and spool use. | Production build target and CI archive export added. Build and import pending. |
| 7. Deployment | Document manual, approval-gated setup and rollback with USB storage, automatic start and LAN-only enforcement. Verify on the installed RouterOS version. | Pending |
| 8. Compatibility and reliability | Record native-client tests on all five platforms, LAN boundary tests, job recovery, repeated printing and offline operation. | Pending |
| 9. Version 1.0 | Review evidence, publish image and archive, and ship the dependency inventory and applicable notices/source materials. | Pending |

## Evidence and blockers

- The Debian package inventories and upstream C5200 profile were reviewed. See [architecture and standards](docs/architecture.md).
- `docker version`, `docker buildx version`, `docker compose build`, `docker compose run --rm hiperc-smoke`, the isolated Compose startup and the ARM64 Buildx command each failed at command lookup. Docker Desktop's standard executable path, Docker services and Docker named pipes were absent. No usable Linux VM or WSL distro was identified. Run the container checks on a Docker-capable NAS/host or the configured GitHub runners.
- Inspected Debian's `printer-driver-foo2zjs-common_20200505dfsg0-3_all.deb` and extracted `foo2zjs:0/ppd/foo2zjs/Oki-C5200.ppd` from its model provider. Its Foomatic ID is `Oki-C5200 foo2hiperc` and it calls `foo2hiperc-wrapper`. The provider contains no C5250 model. The bridge adapts the C5200 profile to simplex and the CUPS color option convention. The actual C5250n remains unverified.
- Compiled Debian's `foo2hiperc` and `hipercdecode` sources with MinGW, using binary standard streams on Windows. The synthetic raster checks passed, then Git Bash ran `tests/hiperc-smoke.sh` through Ghostscript 10.08.1 with a Windows-only stdout adjustment in the upstream wrapper. `hipercdecode` reported plane 3 only for mono and planes 0–3 for color. Outputs and decoder logs are in `artifacts/hiperc-windows/`.
- The AppSocket capture passed a local TCP loopback check after moving test scratch files to an accessible workspace directory. Empty connections produced no file and a complete color payload persisted byte-for-byte. This did not exercise CUPS.
- Git Bash syntax checks passed for the service and test scripts. Actual IPP attributes, native color mapping, all four end-to-end format paths, DNS-SD, restart persistence and ARM64 export remain unverified at runtime.
- The candidate publishes the basic IPP service when discovery is enabled. Keep the driverless and universal discovery subtypes gated on format and client evidence.
- No RouterOS changes or printer tests were performed. The physical TCP backend, media handling, duplex hardware, output quality, printer status, discovery topology and all native clients require verification.
- Added six repository-local skills and linked their invocation rules from AGENTS.md. All six passed local checks for the two-field YAML structure, directory names, invocation links and verification blocks. The bundled validator requires PyYAML, which is absent in this workspace.

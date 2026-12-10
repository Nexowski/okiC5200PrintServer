# OKI Print Bridge

The project targets driverless LAN printing to an OKI C5250n through an ARM64 RouterOS container. The initial milestone is an offline HiPer-C conversion smoke test. See the [implementation plan](PLANS.md) and [architecture and standards](docs/architecture.md).

## Run the conversion milestone

On a Docker-capable development machine or NAS, run these commands from the repository root.

```sh
docker compose build
docker compose run --rm hiperc-smoke
```

The test uses Ghostscript and Debian's foo2hiperc wrapper to generate one A4 simplex page in monochrome and color. The container runs with networking disabled. Both outputs must decode successfully and contain the expected print planes. A pass establishes conversion of the test fixture only. Physical output and native-client interoperability require separate tests.

To select an architecture, set `TARGET_PLATFORM` to `linux/amd64` or `linux/arm64` before invoking Compose. A non-native target requires configured emulation. See [dependencies and licenses](docs/dependencies.md).

## Run the isolated print server tests

```sh
docker compose --profile integration up -d --build --wait --wait-timeout 60
docker compose exec -T capture sh /opt/oki-tests/ipp-integration.sh
docker compose exec -T capture sh /opt/oki-tests/discovery.sh
docker compose --profile integration down
```

The test network is internal, publishes no ports and points the queue at a capture container. The tests request the queue's IPP attributes and decode captured output from PDF, JPEG, PWG Raster and Apple Raster jobs. The discovery check runs from the capture container. Native LAN clients and physical output are separate acceptance tests.

The production image takes `PRINTER_HOST` (IPv4 address or DNS name), `PRINTER_PORT` (default 9100), `QUEUE_NAME` (default OKI), `IPP_LAN_CIDR` (trusted IPv4 client subnet), and `ENABLE_DISCOVERY` (default 0). Without a client subnet, IPP listens on loopback and the Unix socket. Preserve `/etc/cups` and `/var/spool/cups` across container replacement. Use a fresh queue state when evaluating a changed PPD.

Build and inspect the candidate ARM64 archive on a Docker host with the native architecture or configured emulation.

```sh
docker buildx build --platform linux/arm64 --target production --load -t oki-bridge:arm64 .
docker image inspect --format '{{.Os}}/{{.Architecture}}' oki-bridge:arm64
docker image save -o oki-bridge-arm64.tar oki-bridge:arm64
sha256sum oki-bridge-arm64.tar > oki-bridge-arm64.tar.sha256
```

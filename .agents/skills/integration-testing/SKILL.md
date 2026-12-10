---
name: integration-testing
description: Use when adding or running conversion, IPP, discovery, restart, CI or native-client acceptance tests for the bridge.
---

# Integration Testing

1. Run the offline conversion fixture first. Once the service exists, point its AppSocket backend at an isolated capture endpoint and submit jobs through its normal IPP entry point.
2. Compare captured HiPer-C and job outcomes for each advertised format and color mode. Test restart persistence and backend failure recovery with the capture endpoint.
3. Test DNS-SD from a second host on the intended LAN. Record architecture, package versions, test inputs and outcomes. Keep hardware observations separate from simulated results.

```sh
docker compose config --quiet
docker compose build
docker compose run --rm hiperc-smoke
ipptool -tv "$IPP_URI" get-printer-attributes.test
```

Use the IPP command with a test queue and CUPS test fixture once they are available. Acceptance requires every automated job to stay isolated from the real printer, with failed conversions and missing services visible as failures. Release checks also require dated physical and native-client results.

[Docker Compose run](https://docs.docker.com/reference/cli/docker/compose/run/) · [CUPS ipptool](https://openprinting.github.io/cups/doc/man-ipptool.html) · [PWG test suite](https://www.pwg.org/ippeveselfcert/)

# OKI Print Bridge engineering instructions

- Read PLANS.md before changing the print pipeline. Update it with decisions, commands, results, blockers and outstanding hardware checks.
- Use upstream IPP, discovery and HiPer-C implementations. Verify dependencies against upstream source and actual Debian package contents for amd64 and arm64.
- Keep runtime operation offline. Make network addresses, ports, interface names and queue identifiers deployment settings. Keep actual LAN settings out of source control.
- Never automate production RouterOS changes. Present read-only checks first and require explicit human approval before configuration changes, firmware updates, restarts or disk formatting. Leave printer and TP-Link firmware untouched.
- Keep IPP and DNS-SD within the intended LAN. Keep administration local and verify IPv4 and IPv6 isolation before enabling production service.
- Derive published capabilities from tested conversion and device behavior. Record automated results separately from device and native-client results. Make no certification claims without evidence.
- Exercise both image architectures, prefer an isolated backend for automated jobs and require a human to initiate physical print checks.

## Project skills

Before starting a task, load only the skills whose triggers apply. Verify current upstream documentation and package contents where relevant, prefer existing standards-compliant implementations, run the applicable checks and update PLANS.md with results and limitations.

| Skill | Required when changing or verifying |
|---|---|
| [printing-protocols](.agents/skills/printing-protocols/SKILL.md) | IPP, DNS-SD, supported formats, capability mapping or native client behavior |
| [legacy-printer-driver](.agents/skills/legacy-printer-driver/SKILL.md) | C5250n model matching, PPDs, Ghostscript/Foomatic or HiPer-C output |
| [mikrotik-routeros](.agents/skills/mikrotik-routeros/SKILL.md) | RouterOS deployment, USB persistence, veth topology or rollback |
| [docker-arm64](.agents/skills/docker-arm64/SKILL.md) | Multi-platform builds, ARM64 dependencies, image footprint or export |
| [integration-testing](.agents/skills/integration-testing/SKILL.md) | Test design or execution for conversion, IPP, discovery, restart, CI or native clients |
| [security-review](.agents/skills/security-review/SKILL.md) | Service exposure, CUPS administration, firewall boundaries, container privileges or job data |

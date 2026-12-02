# Dragon TSL to BM Request

Use this text with `/dragon-tsl-to-bm` when no completed manifest exists.

```text
Convert and qualify the supplied Visual IDs and TSL seeds without overwriting
source artifacts or reusing assumptions from another campaign.

Campaign:
- Name and purpose: <value>
- New isolated output root: <path>
- Required qualification: conversion, software, hardware, consumer, or all

Identity resolution:
- Visual IDs: <list>
- Authoritative Visual ID mapping source: <command, file, query, or owner>
- Required mapping fields: <seed, TSL path, template, architecture, oracle, etc.>
- Ambiguity policy: block or explicit user selection

Sources:
- TSL ASM seeds and includes: <paths or resolver outputs>
- Source provenance/release: <details>
- Expected seed and variant count: <value>

Execution profile:
- Default profile: normal or slice
- Per-seed overrides: <seed-to-profile mappings or none>
- Approved profile procedure/package: <reference and version>
- Normal hardware mode: <details>
- Slice hardware mode: <details>

Converters and templates:
- Direct TSL -> BM command/package/version: <details>
- Slice Mode adapter command/version and assertions, when selected: <details>
- Template inventory and authoritative selection rule: <details>
- Processor architecture/stepping: <details>
- Requested thread placement or rotation variants: <details>

BM toolchain:
- iASM path, target, version, and arguments: <details>
- OBJ reader/checker: <details>
- Zsim/Archsim runner, build, steps, and PASS criteria: <details>
- OBJ minimizer and required alignment: <details>
- MLC/checkCache command, geometry, and PASS criteria: <details>
- Required environment variables, excluding secret values: <details>

Behavioral oracle:
- Software PASS markers and thread-status rules: <details>
- Hardware PASS/FAIL signatures and expected location: <details>
- Baseline reproduction rate/log and allowed drift: <details>
- Profile-specific hardware context, launcher, and loop count: <details>

Required consumers:
- EFI loader, Cepler, pinobj, itrace, or other readers: <commands/configuration>

Publication:
- Required full/minimized artifacts: <details>
- EFI-ready inclusion status: <status>
- Report formats and destination: <details>

Discover the real profile, template, adapter, and converter contracts. Do not assume
paths, marker names, constants, signatures, cache geometry, target, thread topology,
or tool releases. Never adapt normal-profile source. Never run Slice preparation
without its completed adapter. Stop on ambiguous mapping or missing evidence.
Produce commands, logs, hashes, a machine-readable matrix, and a human-readable
audit report.
```
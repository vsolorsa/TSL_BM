# Dragon BM Minimization Request

Use this text with `/dragon-bm-minimization` when no manifest exists yet.

```text
Minimize the supplied Dragon Bare Metal seeds without overwriting originals.

Seed origin:
- TSL2BM converted, Dragon release, mixed, or unknown: <value>

Inputs:
- Seed list: <list or inventory path>
- ASM files, when available: <paths>
- Immutable OBJ files: <paths>
- Release/package provenance: <identifier or documentation>

Constraints:
- Cache or loader geometry: <sets, ways, line bytes, size/alignment>
- Authoritative checker and PASS criteria: <command or documentation>

Toolchain:
- Assembler/target/version: <details>
- Simulator/runner/build/step count: <details>
- Official OBJ tool and provenance: <details>
- Required environment variables: <details without secrets>

Behavioral oracle:
- PASS signatures: <values>
- FAIL signatures: <values>
- Expected location/thread/module: <context>
- Baseline reproduction rate and log: <rate/path>
- Required hardware loops: <count>

Required consumers:
- Cepler, pinobj, itrace, loader, or other: <commands/configuration>

Acceptance:
- Required qualification: software, hardware, consumer, or all
- Allowed failure-rate drift: <value>
- Required reports and output location: <details>

Discover each seed's structure dynamically. Do not assume marker names, seed
families, cache geometry, local paths, or failure codes from another campaign.
Produce isolated candidates, logs, hashes, a machine-readable summary, and a
human-readable audit report.
```
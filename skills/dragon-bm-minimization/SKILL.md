---
name: dragon-bm-minimization
description: "Use when: minimizing or auditing Dragon Bare Metal ASM/OBJ seeds for cache residency while preserving observable failures. Handles seeds converted from TSL to BM, official Dragon release seeds, mixed campaigns, MLC/checkCache, iASM, Zsim/Archsim dumps, objtool, hardware VVAR or signature oracles, Cepler/pinobj/itrace compatibility, reproducible reports, and non-overwriting output isolation. Use for minimizar semillas Dragon, reducir OBJ, fit MLC, preserve failure signatures, or diagnose downstream OBJ reader failures."
argument-hint: "Provide a campaign manifest path, or seed paths plus toolchain, constraints, oracle, and required consumers"
user-invocable: true
disable-model-invocation: false
---

# Dragon Bare Metal Minimization

Minimize Dragon Bare Metal seeds without assuming a seed family, template,
marker vocabulary, cache geometry, local path, failure signature, or tool version.
Treat size reduction as insufficient until every requested qualification gate passes.

Communicate in the user's language. Keep original ASM, OBJ, release files, logs, and
manifests immutable. Write every candidate and log to an isolated campaign output.

## When to Use

Use this workflow when the user needs to:

- Fit one or more Dragon BM objects within a declared cache or loader constraint.
- Minimize seeds converted through TSL -> Slice -> BM.
- Minimize or audit seeds already published in a Dragon release.
- Preserve a hardware failure signature, VVAR, postcode, or other oracle.
- Compare original and minimized reproduction rates.
- Diagnose an OBJ that passes simulation or hardware but fails Cepler, pinobj,
  itrace, or another downstream reader.
- Produce auditable objects, logs, hashes, manifests, and reports.

Do not use a prior campaign's seed names, markers, failure codes, cache geometry,
hardware module, paths, or reduction strategy as defaults.

## Required Inputs

Prefer a completed [campaign manifest](./assets/manifest-template.json). If no
manifest is supplied, collect equivalent information before editing:

1. Seed inventory and origin for each seed:
   `tsl2bm-converted`, `dragon-release`, or `other`.
2. Immutable source artifacts: ASM when available, OBJ, symbol/list files, release
   identifier, and source provenance.
3. Constraints: cache/loader geometry, maximum object size if any, required
   alignment, and the authoritative checker plus its PASS criteria.
4. Toolchain: assembler, simulator runner, simulator build, OBJ reader/writer,
   cache checker, environment variables, argument templates, and versions.
5. Behavioral oracle: pass/fail signatures, expected location or thread, hardware
   context, baseline rate, loop count, and allowed rate drift.
6. Required consumers: Cepler, pinobj, itrace, loader, or other tools that must read
   the final object.
7. Required qualification level: software, hardware, consumer, or all three.

Do not request credentials, tokens, or passwords. Ask the user to enter secrets
directly into their terminal if a tool requires them.

## Tool and Provenance Rules

1. Resolve tools from the manifest first.
2. If a tool is missing, search the workspace, official internal documentation,
   approved release packages, or the user-provided wiki. Do not invent a path.
3. Record executable version and SHA-256 when practical.
4. Match assembler and simulation targets to the seed or release provenance.
5. Prefer official structured OBJ readers/writers over binary patching.
6. Verify command syntax with help or documentation before a campaign run.
7. Preserve the exact command, cwd, environment, stdout, stderr, and exit code for
   every gate.

## Origin-Specific Intake

### TSL2BM-Converted Seeds

- Record the TSL, Slice, and BM provenance chain when those artifacts exist.
- Validate the converted BM baseline before reducing it.
- Inspect conversion-specific startup, timer, ACNT, thread, and signature logic;
  do not assume a previous conversion fix applies.
- Use the generated BM ASM as source only after confirming it assembles into the
  expected baseline behavior.

### Dragon Release Seeds

- Treat the released OBJ as immutable and authoritative for that release.
- Record release/package identifier and tool compatibility requirements.
- Use matching release ASM or symbol data only when provenance confirms the pair.
- Do not substitute similarly named source from another release.
- Preserve record types and metadata not represented by the chosen OBJ library.

### OBJ-Only Seeds

- State that source-level minimization is unavailable.
- Limit changes to documented dump-guided or object-level transformations.
- Refuse transformations that cannot preserve unknown record types or metadata.
- Report `BLOCKED_SOURCE_REDUCTION` when the declared constraints cannot be met
  safely without source.

## Workflow

### 1. Create an Isolated Campaign

- Copy the manifest into the output root.
- Create one directory per seed and strategy attempt.
- Never overwrite or rename an original.
- Hash every input before processing.
- Use atomic writes for shared CSV/JSON reports.

### 2. Establish a Baseline

For every seed:

- Parse the OBJ with the authoritative reader.
- Validate start/EOF/checksum rules supported by the format.
- Inventory memory, I/O, symbols, cast/extended records, regions, address spans,
  reset/entry coverage, and symbol coverage.
- Run the cache checker and simulator when supported, even if the baseline is too
  large for the target cache.
- Parse supplied hardware logs or run the declared baseline loops.
- Record observed signatures and reproduction rate. Do not infer an oracle from a
  single run unless the user explicitly accepts that limitation.

### 3. Discover the Owning Structure

When ASM is available, build an index from the actual source. Search for:

- Thread and algorithm segments.
- Generated blocks, actions, phases, wrappers, loops, chains, labels, and tables.
- Failure and pass signature writers.
- Branches, shared labels, initialization, stack, paging, and teardown dependencies.

Marker names are evidence, not requirements. Never assume names such as `Grow`,
`PrimeWrap`, `chainGroup`, or `algSeg` exist. If markers are absent, use labels,
symbol maps, call/branch structure, and runtime evidence.

Form one local hypothesis about the smallest behavior-owning unit and choose a
cheap validation that can falsify it before widening the search.

### 4. Choose the Least Invasive Strategy

Try applicable strategies in this order, validating after each substantive edit:

1. Dump-guided object reduction with documented alignment and required regions.
2. Source-level removal of unrelated generated blocks.
3. Action/phase/wrapper reduction inside a retained block.
4. Loop, chain, or data-set reduction.
5. Thread bypass only when baseline evidence proves that thread is PASS or
   irrelevant and shared initialization/labels remain valid.
6. Object-record normalization only for a demonstrated consumer incompatibility.

Change one reduction dimension at a time. Preserve dependencies discovered during
assembly or execution. A smaller file is not evidence of correctness.

### 5. Run the Software Pipeline

Use manifest commands and acceptance markers, not remembered local commands:

1. Assemble reduced source when source was changed.
2. Run dump-producing simulation.
3. Add required reset/entry pages only when tool documentation or baseline format
   proves they are required.
4. Generate a new minimized OBJ with the approved tool.
5. Validate OBJ integrity and compare record inventories.
6. Run the authoritative cache/loader checker.
7. Run final simulation for the declared step count.
8. Run every required downstream consumer.

Use the detailed [acceptance gates](./references/acceptance-gates.md). Stop at the
first failed gate, retain its evidence, and classify the attempt as failed or
blocked instead of silently continuing.

### 6. Validate Hardware Behavior

When hardware qualification is required:

- Use the declared unit, module/core/thread, boot state, mode, tool version, and
  loop count.
- Capture every result, not only failures.
- Compare signature, location, count, and reproduction rate to baseline.
- Report intermittent behavior numerically.
- Do not call a seed behavior-preserving merely because it still fails once.

If hardware is unavailable, report `SOFTWARE_QUALIFIED` rather than full PASS.

### 7. Validate Downstream Consumers

Simulation, cache, and hardware success do not prove reader compatibility.

For Cepler/pinobj/itrace or another reader failure:

1. Capture the full command, version, configuration, input path, and stack/log.
2. Confirm by hash which OBJ the consumer actually read.
3. Compare failed, original, and known-good OBJ record inventories.
4. Check symbols with no backing region, symbolic spans crossing records, reset and
   entry records, ordering, alignment, empty record classes, extended records, EOF,
   and checksum.
5. Create a separate compatibility candidate. Do not patch the validated candidate
   in place.
6. If coalescing adjacent records, prove addresses and bytes are contiguous and
   preserve memory, I/O, symbols, extended metadata, and checksum semantics.
7. Re-run cache, simulation, hardware when required, and the failing consumer.

Call a compatibility hypothesis confirmed only after the original failing consumer
passes. Without that retest, report `CONSUMER_RETEST_PENDING`.

## Qualification Status

Use explicit, non-overlapping statuses:

- `BASELINE_VERIFIED`
- `SOFTWARE_QUALIFIED`
- `HARDWARE_QUALIFIED`
- `CONSUMER_QUALIFIED`
- `FULLY_QUALIFIED`
- `CONSUMER_RETEST_PENDING`
- `BLOCKED_MISSING_ORACLE`
- `BLOCKED_MISSING_TOOL`
- `BLOCKED_SOURCE_REDUCTION`
- `FAILED_<GATE>`

Only `FULLY_QUALIFIED` satisfies campaigns requiring software, hardware, and
consumer qualification.

## Deliverables

Use the [report template](./assets/report-template.md) and produce:

- Immutable input manifest and input SHA-256 inventory.
- One isolated final candidate per seed, plus compatibility variants when needed.
- Per-stage stdout/stderr logs and commands.
- Machine-readable summary with size, cache metrics, hashes, signatures, rates,
  statuses, and paths.
- Human-readable campaign report with exceptions and residual risks.
- Reducers/runners needed to reproduce the result.

Remove only disposable intermediates after all required gates pass and the report
contains enough provenance to rebuild them.

## Stop Conditions

Stop and ask for missing evidence when:

- No authoritative failure/pass oracle exists.
- Tool provenance or target/release compatibility is unresolved.
- The only available writer drops record types present in the original.
- A candidate changes the signature outside the accepted contract.
- Source reduction is required but matching source is unavailable.
- Hardware or a required consumer cannot be run.
- A command requests secret input through the model.

Do not disguise a blocked gate as PASS. State the exact missing input and the next
command or artifact needed.

## Invocation

The user can invoke the skill directly and attach a manifest:

```text
/dragon-bm-minimization
Minimize the seeds in <manifest-path>. Preserve originals, discover each seed's
structure dynamically, and require all qualification levels declared by the
manifest.
```

For a campaign without a manifest, start from the
[request template](./assets/request-template.md), create the manifest, show the
resolved inputs and acceptance contract, then begin execution.
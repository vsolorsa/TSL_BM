---
name: dragon-tsl-to-bm
description: "Use when: converting, auditing, debugging, or qualifying any Dragon TSL seed through TSL to Slice to Bare Metal ASM/OBJ conversion for any Visual ID, seed family, processor target, or templates. Handles authoritative Visual ID mapping, template and converter discovery, thread variants, iASM, Zsim/Archsim, VVAR/signature oracles, dump-guided minimization, MLC/checkCache, hardware and downstream-consumer qualification, reproducible manifests, and non-overwriting evidence. Use for TSL2BM, TSL to BM, generate bare metal from TSL, convert Slice, or prepare EFI OBJ files."
argument-hint: "Provide a campaign manifest, or Visual ID(s), TSL seed paths, mapping source, converter/template sources, toolchain, constraints, oracle, and required qualification"
user-invocable: true
disable-model-invocation: false
---

# Dragon TSL to Bare Metal

Convert Dragon TSL seeds to Slice and Bare Metal artifacts without assuming a seed
family, Visual ID format, template, marker vocabulary, processor target, thread
layout, tool path, cache geometry, signature, or conversion implementation.

Communicate in the user's language. Keep every source, template, generated baseline,
log, and manifest immutable. Write each attempt to a new isolated campaign path.

## Use This Skill For

- Resolving one or more Visual IDs to authoritative TSL seeds and templates.
- Converting TSL to Slice ASM and Slice ASM to Bare Metal ASM/OBJ.
- Auditing an existing TSL2BM conversion before publication or EFI use.
- Producing thread-placement or rotation variants when the actual template supports it.
- Qualifying full and minimized OBJ files in simulation, cache, hardware, and readers.
- Diagnosing failures at mapping, conversion, assembly, simulation, hardware, or
  consumer gates.

Do not use a previous campaign's template, constants, marker names, target, failure
signature, tool release, or cache limits as defaults. A known script such as
`prepare_new_slice.ps1` is one template adapter, not the universal converter.

## Genericity Contract

Treat these as independent, explicit contracts:

1. **Identity resolver:** maps each Visual ID to unit context, failing test, source
   seed, requested variant, and provenance using an authoritative source.
2. **Converter contract:** defines the real commands, inputs, outputs, target, and
   success criteria for TSL -> Slice and Slice -> BM in this campaign.
3. **Template adapter:** defines the selected template's placeholders, markers,
   runtime/timer semantics, thread topology, memory rules, and validation checks.

Never infer one contract from another. A Visual ID is traceability metadata unless
the declared resolver proves a mapping. Similar seed or template names are not
proof of compatibility.

## Required Intake

Prefer a completed [campaign manifest](./assets/manifest-template.json). If none is
provided, use the [request template](./assets/request-template.md) to collect:

1. Campaign name and a new output root.
2. Visual IDs and the authoritative mapping source or command.
3. TSL seed paths, source hashes when known, and source provenance.
4. Converter commands/releases for every required transition.
5. Template inventory, selection rule, release/version, and architecture support.
6. Processor architecture, stepping, mode, and requested thread variants.
7. Assembler, simulator, OBJ tool, cache checker, and required consumer versions.
8. Software and hardware oracles, expected location/thread, baseline rate, and loops.
9. Cache/loader/size/alignment constraints and their authoritative PASS criteria.
10. Required qualification level: conversion, software, hardware, consumer, or all.

Do not request passwords, tokens, or credentials through chat. If an authoritative
resolver or tool requests a secret, ask the user to enter it directly in terminal.

## Workflow

### 0. Freeze the Acceptance Contract

- Copy the completed manifest into the isolated output root.
- Validate required fields and reject unresolved placeholders.
- Record which gates are mandatory and which transformations are requested.
- Define statuses and stop conditions before running converters.

Do not begin conversion while identity, converter, template, target, or oracle
selection is ambiguous. Use `BLOCKED_*` rather than guessing.

### 1. Resolve Visual IDs and Build the Seed Matrix

For every Visual ID:

- Query only the declared authoritative mapping source.
- Capture raw resolver output, command/query, timestamp, and tool/database version.
- Resolve unit context, seed ID/path, test or failure context, required template,
  architecture, thread placement, and expected oracle when the source provides it.
- Keep one-to-many mappings explicit. Do not silently choose the first match.
- Hash every resolved source artifact and detect duplicate bytes under different names.

Produce a machine-readable matrix with one row per Visual ID x seed x variant.
If no authoritative mapping exists, require explicit user-provided seed/template
paths and record `USER_SUPPLIED_MAPPING`.

### 2. Discover and Validate the Real Toolchain

Resolve commands from the manifest, approved documentation, or official packages.
For each executable or script:

- Capture path, version, SHA-256, provenance, help output, and supported target.
- Verify argument syntax before campaign execution.
- Confirm the selected build supports instructions present in the seed.
- Record required environment variables without recording secret values.
- Refuse fallback to a different release unless compatibility and rationale are logged.

Do not invent tool paths. Do not treat a simulator PASS marker alone as sufficient;
also enforce the manifest's exit-code and thread-status contract.

### 3. Discover the Template Contract

Inspect the actual template and converter instead of assuming marker names. Record:

- Architecture and stepping compatibility.
- Required placeholders, labels, includes, symbols, and generated sections.
- Thread count, startup entry, stack, reset, paging, AP, and exit ownership.
- Runtime/timer/ACNT semantics and which instruction sets condition flags for branches.
- Signature/VVAR writers, pass/fail thread ownership, and debug fields.
- Memory map, address-width, alignment, and shared-label dependencies.
- Optional rotation or placement capabilities and their structural prerequisites.

Create a [template adapter record](./assets/template-adapter-template.json). If the
template cannot be interpreted safely, stop with `BLOCKED_TEMPLATE_CONTRACT`.

### 4. Establish Source and Template Baselines

- Parse/lint the TSL with the authoritative parser when one exists.
- Hash the TSL, template, includes, converter inputs, and mapping evidence.
- Run template self-tests or a known-good fixture when supplied by its package.
- Record expected source count, thread variants, and output naming before conversion.
- Confirm source/template architecture and feature compatibility.

Never edit the TSL or template in place. Copy inputs into a read-only evidence area.

### 5. Convert TSL to Slice

Run the manifest-declared converter in a per-seed attempt directory. Capture command,
cwd, sanitized environment, timestamps, exit code, stdout, stderr, and all outputs.

Validate the produced Slice artifact against the discovered template contract:

- Expected file count and nonzero files.
- Syntax/parser acceptance and resolved includes.
- Entry, thread, stack, memory, timer, signature, and exit structures.
- No unresolved placeholders, duplicate required labels, or dangling references.
- Runtime constants and control-flow adjacency match this template's contract.

Campaign-specific corrections must be implemented as a versioned adapter step with
before/after hashes and targeted assertions. Never apply remembered constants such
as a prior campaign's runtime scale to an unrelated template.

### 6. Convert Slice to Bare Metal

Run the declared Slice -> BM converter or template renderer. If the official tool
performs TSL -> BM in one command, still preserve and validate any intermediate
artifacts it emits and mark the absent transition `NOT_EMITTED_BY_TOOL`.

Audit BM ASM for:

- Reset/entry reachability and required thread entry points.
- Stack, page-table, address-width, and memory-region consistency.
- Startup, timer, ACNT, signature, VVAR, and teardown control flow.
- Symbols/includes referenced by retained code.
- Requested thread placement or rotation only when supported by the adapter.
- Source-to-output provenance and an immutable output hash.

### 7. Assemble and Validate the Full OBJ Baseline

- Assemble with the manifest target and exact declared arguments.
- Require a successful exit code and expected nonempty OBJ/list/symbol outputs.
- Parse errors and warnings; do not rely on file existence alone.
- Validate OBJ start/EOF/checksum/record rules with the authoritative reader.
- Inventory memory, I/O, symbols, reset/entry, extended records, and address spans.
- Confirm the full OBJ SHA-256 and associate it with the Visual ID/seed/variant row.

Run baseline simulation before minimization. Enforce declared step count, PASS marker,
thread statuses, signatures, dump format, and exit-code rules. A baseline that does
not satisfy the oracle is `FAILED_BASELINE`, not a minimization candidate.

### 8. Apply Optional Variants and Minimization

Thread rotation, block reduction, loop reduction, and dump minimization are separate
transformations. Apply only requested transformations supported by the discovered
structure, one dimension per attempt.

For complete BM minimization and compatibility handling, also load the installed
`dragon-bm-minimization` skill. At minimum, require:

1. Assemble source changes.
2. Dump-producing Zsim/Archsim run.
3. Approved dump-guided OBJ generation with declared alignment.
4. OBJ structural and byte-preservation checks.
5. Authoritative MLC/checkCache or loader constraint check.
6. Final simulation on the exact minimized OBJ.
7. Every required downstream consumer.

Do not patch a qualified OBJ in place. Compatibility variants get new paths and
must repeat all affected gates.

### 9. Validate Hardware Behavior

When required, run the declared unit, module/core/thread, mode, boot state, tool
version, and loop count. Capture every result, including passes.

- Compare VVAR/signature, location, count, and reproduction rate to baseline.
- Distinguish algorithm self-check failures, interrupts, startup faults, and timeouts.
- Reject unexpected thread relocation or status variation.
- Quantify intermittent reproduction and enforce allowed rate drift.

Without hardware execution, report `SOFTWARE_QUALIFIED`; never claim full behavior
preservation from simulation alone.

### 10. Validate Required Consumers

Run each declared EFI loader, Cepler, pinobj, itrace, or other reader against the
exact candidate confirmed by SHA-256. Capture command, version, configuration,
stdout, stderr, exit code, and produced artifacts.

Consumer failures after simulation success are independent failures. Create an
isolated compatibility candidate, diagnose record/layout differences, and rerun all
affected gates. Without retest, use `CONSUMER_RETEST_PENDING`.

### 11. Audit and Publish

Use the [acceptance gates](./references/acceptance-gates.md) and
[report template](./assets/report-template.md). Deliver:

- Immutable manifest, resolver evidence, source inventory, and SHA-256 list.
- Per-seed template adapter and conversion provenance.
- Full ASM/OBJ and minimized OBJ when requested.
- Per-stage commands, logs, exit codes, versions, and metrics.
- Machine-readable matrix and status summary.
- Human-readable report with exclusions, residual risks, and exact handoff paths.
- Reproduction scripts or runners needed to rebuild the campaign.

Publish only candidates that meet every manifest-required gate. Keep excluded and
failed candidates outside EFI-ready folders.

## Status Vocabulary

Use explicit statuses:

- `MAPPING_RESOLVED`
- `CONVERSION_QUALIFIED`
- `SOFTWARE_QUALIFIED`
- `HARDWARE_QUALIFIED`
- `CONSUMER_QUALIFIED`
- `FULLY_QUALIFIED`
- `USER_SUPPLIED_MAPPING`
- `HARDWARE_RETEST_PENDING`
- `CONSUMER_RETEST_PENDING`
- `BLOCKED_INTAKE`
- `BLOCKED_IDENTITY_MAPPING`
- `BLOCKED_CONVERTER_CONTRACT`
- `BLOCKED_TEMPLATE_CONTRACT`
- `BLOCKED_MISSING_ORACLE`
- `BLOCKED_MISSING_TOOL`
- `FAILED_<GATE>`

Only `FULLY_QUALIFIED` satisfies a campaign that requires conversion, software,
hardware, and consumer qualification.

## Stop Conditions

Stop rather than infer when:

- Visual ID mapping is missing, ambiguous, stale, or unauthoritative.
- TSL, converter, template, architecture, or release provenance is unresolved.
- Converter output violates the discovered template contract.
- No authoritative pass/fail oracle or constraint checker exists.
- Tool versions are incompatible with required instructions or output formats.
- Source changes cannot preserve startup, timer, signature, or thread semantics.
- A required hardware platform or downstream consumer cannot be run.
- A command requests secret input through the model.

Report the exact blocked field, evidence already gathered, and next required artifact
or command. Never disguise a blocked or pending gate as PASS.

## Invocation

With a manifest:

```text
/dragon-tsl-to-bm
Convert and qualify the Visual IDs and seeds in <manifest-path>. Discover each
template and converter contract, preserve originals, and enforce every declared gate.
```

Without a manifest:

```text
/dragon-tsl-to-bm
Prepare a manifest for Visual IDs <ids>. The authoritative mapping source is
<source>. The TSL seeds, converter package, templates, toolchain, oracle, constraints,
and required qualification are <details>. Do not begin conversion until intake and
template contracts are resolved.
```
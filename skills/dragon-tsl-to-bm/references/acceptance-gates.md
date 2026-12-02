# TSL to Bare Metal Acceptance Gates

Run gates in order. Stop at the first failed mandatory gate. Preserve command, cwd,
sanitized environment, timestamps, exit code, stdout, stderr, parsed metrics, output
paths, sizes, and SHA-256 for every executable gate.

## G0 - Intake Frozen

- Campaign output is new and no-overwrite is enabled.
- Default execution profile is exactly `normal` or `slice`.
- Every per-seed profile override is explicit and valid.
- Required qualification and publication status are explicit.
- Every placeholder required for the next gate is resolved.
- Secrets are not present in the manifest or logs.

Failure: `BLOCKED_INTAKE`.

## G1 - Identity Mapping

- Every Visual ID has raw evidence from the declared resolver.
- Resolver owner/version/query/command and timestamp are recorded.
- Seed, TSL, profile, template, architecture, variant, and oracle fields required by
  the campaign are resolved.
- Zero-match and one-to-many results are blocked or explicitly resolved by the user.
- User-supplied mappings are labeled and never presented as resolver-derived.

Failure: `BLOCKED_IDENTITY_MAPPING`.

## G2 - Source Integrity

- TSL, includes, templates, converters, and mapping evidence exist.
- Input inventory, byte size, timestamps, provenance, and SHA-256 are recorded.
- Originals remain unchanged and outside attempt directories.
- Duplicate bytes under different names are reported.

Failure: `FAILED_SOURCE_INTEGRITY`.

## G3 - Toolchain Contract

- The direct TSL-to-BM command and every profile-required adapter resolve from the
  manifest or approved package.
- Version, SHA-256, provenance, help/argument syntax, and supported target are known.
- Required instruction/features are supported or explicitly blocked.
- Tool releases are mutually compatible according to evidence.

Failure: `BLOCKED_CONVERTER_CONTRACT` or `BLOCKED_MISSING_TOOL`.

## G4 - Template Contract

- A completed adapter record exists for each selected template.
- Required placeholders, labels, includes, generated sections, and symbols are known.
- Thread, startup, stack, timer/ACNT, signature/VVAR, exit, memory, address-width, and
  alignment contracts are explicit.
- Requested placement/rotation is supported by discovered structure.
- Selected execution profile is supported by the source/template combination.
- Slice preparation changes and assertions are explicit when Slice is selected.
- Template and source architecture are compatible.

Failure: `BLOCKED_TEMPLATE_CONTRACT`.

## G5 - TSL Source Baseline

- The authoritative parser/linter accepts the source when available.
- Includes and dependencies resolve to hashed inputs.
- Expected source/variant/output counts are recorded.
- No source is modified in place.

Failure: `FAILED_TSL_BASELINE`.

## G6 - Execution Profile Preparation

- Normal keeps the copied source byte-identical and records preparation as not needed.
- Slice requires a compatible completed adapter from an approved source.
- The Slice adapter exits successfully and its expected output is nonempty.
- Input/output hashes, command provenance, and a focused diff are recorded.
- No source artifact is edited in place.

Failure: `BLOCKED_EXECUTION_PROFILE` or `FAILED_PROFILE_PREPARATION`.

## G7 - Prepared Source Contract Audit

- Syntax/parser validation passes.
- Normal source remains unchanged from the frozen attempt input.
- For Slice, code-block topology, startup, algorithm segments, timer/ACNT,
  VVAR/status, exit, and product overrides satisfy the selected adapter.
- Control-flow flag dependencies and required adjacency checks pass.
- Slice adapter changes match the allowed-change list and postconditions.
- Before/after hashes and a focused diff are retained.

Failure: `FAILED_PROFILE_AUDIT` or `FAILED_SLICE_PROFILE_ADAPTER`.

## G8 - Direct TSL to BM Conversion

- Converter exits successfully and declared PASS markers are present.
- Converter input hash matches the selected normal or Slice-prepared source.
- Expected BM OBJ and declared support artifacts exist and are nonempty.
- Reset/entry, thread entry, stack, paging, timer/ACNT, signature/VVAR, and teardown
  paths satisfy the template contract.
- Address ranges, address width, shared labels, includes, and symbols are consistent.
- Optional intermediate artifacts are preserved or marked not emitted by the tool.

Failure: `FAILED_DIRECT_TSL_TO_BM` or `FAILED_BM_AUDIT`.

Passing the intake-through-BM conversion gates yields `CONVERSION_QUALIFIED`; it
does not qualify an OBJ.

## G9 - Full OBJ Build and Integrity

- Embedded or standalone assembler target and release match the manifest.
- Exit code and error/warning policy pass.
- Expected OBJ/list/symbol outputs exist and are nonempty.
- Authoritative reader validates start/EOF/checksum rules.
- Record inventory, memory/I/O, symbols, reset/entry, metadata, and address spans are
  recorded and consistent with the BM source.

Failure: `FAILED_ASSEMBLY` or `FAILED_OBJECT_INTEGRITY`.

## G10 - Baseline Simulation

- Full OBJ runs for the declared steps or completion contract.
- Simulator mode and oracle match the selected execution profile.
- Required PASS markers, thread statuses, signatures, and locations match the oracle.
- Exit code policy passes independently of text markers.
- Required dump exists and its format is accepted.

Failure: `FAILED_BASELINE_SIMULATION` or `BLOCKED_MISSING_ORACLE`.

## G11 - Optional Transformation and Minimization

For each requested rotation, reduction, or minimization attempt:

- Exactly one transformation dimension changes.
- Source edits rebuild successfully when applicable.
- Dump-guided object generation uses the approved tool and declared alignment.
- Retained memory bytes and required record/entry/reset/symbol semantics are preserved.
- Constraint checker passes all declared numeric and text criteria.
- Final simulation on the exact candidate SHA-256 passes the oracle.

Failure: `FAILED_TRANSFORMATION`, `FAILED_OBJECT_GENERATION`,
`FAILED_CONSTRAINT_CHECK`, or `FAILED_FINAL_SIMULATION`.

Passing the intake, conversion, full-OBJ, and baseline-simulation gates plus every
required transformation instance yields `SOFTWARE_QUALIFIED`.

## G12 - Hardware Behavior

- Unit, module/core/thread, selected profile mode, boot state, tool version, and loops
  match the manifest.
- Every requested run has a parsed outcome.
- Signatures, VVAR/status location, failure type, and reproduction rate match oracle.
- Rate drift is within the accepted threshold.
- Unexpected passes, failures, interrupts, and timeouts are reported numerically.

Failure: `FAILED_HARDWARE_BEHAVIOR` or `HARDWARE_RETEST_PENDING`.

Passing the required hardware-behavior gate yields `HARDWARE_QUALIFIED`.

## G13 - Consumer Compatibility

For every required EFI loader, Cepler, pinobj, itrace, or other consumer:

- Input path and SHA-256 identify the exact qualified candidate.
- Consumer version, configuration, command, and logs are recorded.
- Exit code, PASS marker, and expected outputs pass.
- Reader warnings, structural conversions, and output hashes are recorded.
- Compatibility variants rerun every affected earlier gate.

Failure: `FAILED_CONSUMER_<NAME>` or `CONSUMER_RETEST_PENDING`.

Passing every required consumer-compatibility instance yields
`CONSUMER_QUALIFIED`.

## G14 - Publication Audit

- Only statuses allowed by the manifest enter handoff directories.
- Excluded/failed/pending candidates are absent.
- Full/minimized counts match the publication matrix.
- Published byte sizes and SHA-256 match qualified sources.
- Manifest, matrix, logs, reports, and rebuild runners are complete.
- Published rows retain their selected profile and adapter provenance.
- Source artifacts and evidence remain immutable.

Failure: `FAILED_PUBLICATION_AUDIT`.

Every manifest-required gate, including publication audit, must pass for
`FULLY_QUALIFIED`.
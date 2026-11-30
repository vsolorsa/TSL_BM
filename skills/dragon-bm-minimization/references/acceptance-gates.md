# Acceptance Gates

Apply only gates supported by the campaign, but never omit a gate declared as
required. Store command, cwd, environment, start/end time, exit code, stdout, and
stderr for executable gates.

## G0 - Intake Complete

- Seed ID and origin are explicit.
- Source provenance is recorded.
- Constraints and toolchain are resolved.
- Oracle and required qualification levels are explicit.
- Required consumers are listed.

Failure status: `BLOCKED_INTAKE`.

## G1 - Original Integrity

- Original files remain unchanged.
- Input SHA-256 inventory exists.
- Authoritative OBJ parser accepts the original.
- Record inventory and checksum status are recorded.

Failure status: `FAILED_ORIGINAL_INTEGRITY`.

## G2 - Baseline Behavior

- Baseline assembly/simulation status is known when supported.
- Baseline cache metrics are recorded.
- Baseline signatures and reproduction rate are recorded or explicitly unavailable.

Failure status: `BLOCKED_MISSING_ORACLE` or `FAILED_BASELINE`.

## G3 - Reduced Source Build

Required only when source is changed.

- Assembler exits successfully.
- Expected OBJ and symbol/list artifacts exist.
- Warnings are captured and classified.
- No unresolved references or unintended target changes exist.

Failure status: `FAILED_ASSEMBLY`.

## G4 - Dump Simulation

- Simulator runs for the declared step count.
- Declared PASS marker appears.
- Dump exists and uses the expected format.
- Required reset/entry coverage is justified by documentation or baseline evidence.

Failure status: `FAILED_DUMP_SIMULATION`.

## G5 - Object Generation

- Approved OBJ tool exits successfully.
- Output is written to a new path.
- Tool version/provenance and arguments are logged.

Failure status: `FAILED_OBJECT_GENERATION`.

## G6 - Object Integrity

- Authoritative reader accepts the candidate.
- EOF/checksum rules pass.
- Symbols required by the format have backing data.
- Record types, I/O, cast/extended metadata, reset, and entry semantics are preserved.
- Memory bytes at retained addresses match the intended source object.

Failure status: `FAILED_OBJECT_INTEGRITY`.

## G7 - Constraint Check

- Authoritative checker exits successfully.
- Declared PASS marker appears.
- Ways, sets, lines, occupancy, object size, and alignment meet the manifest.
- Numeric argument syntax is accepted by the checker implementation.

Failure status: `FAILED_CONSTRAINT_CHECK`.

## G8 - Final Simulation

- Final candidate runs for the declared step count.
- Declared PASS marker appears.
- Exit code and logs are clean according to the manifest.

Failure status: `FAILED_FINAL_SIMULATION`.

## G9 - Hardware Behavior

Required when hardware qualification is declared.

- Context matches the manifest.
- Every requested loop has a parsed result.
- Failure signature and location match the oracle when failure occurs.
- Reproduction-rate drift is within the accepted contract.

Failure status: `FAILED_HARDWARE_BEHAVIOR` or `HARDWARE_RETEST_PENDING`.

## G10 - Consumer Compatibility

Required for every declared downstream consumer.

- The consumer reads the exact candidate confirmed by SHA-256.
- Consumer command exits successfully.
- PASS marker or expected output exists.
- Reader warnings and structural transformations are recorded.

Failure status: `FAILED_CONSUMER_<NAME>` or `CONSUMER_RETEST_PENDING`.

## Qualification Mapping

- G0-G8 pass: `SOFTWARE_QUALIFIED`.
- Required G9 passes: `HARDWARE_QUALIFIED`.
- All required G10 instances pass: `CONSUMER_QUALIFIED`.
- Every manifest-required qualification passes: `FULLY_QUALIFIED`.
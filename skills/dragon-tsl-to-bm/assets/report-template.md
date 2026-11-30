# TSL to Bare Metal Campaign Report

## Campaign

- Name:
- Purpose:
- Output root:
- Required qualification:
- Start/end time:
- Overall status:

## Executive Summary

- Visual IDs requested/resolved/blocked:
- Seeds requested/converted/qualified/blocked:
- Variants requested/generated/qualified:
- Full OBJ count:
- Minimized OBJ count:
- EFI-ready count:
- Exclusions:

## Identity and Provenance

| Visual ID | Seed | Mapping source | TSL SHA-256 | Template | Template SHA-256 | Status |
|---|---|---|---|---|---|---|

Describe ambiguous, one-to-many, user-supplied, or blocked mappings.

## Toolchain

| Role | Tool/release | Version | SHA-256 | Provenance | Compatibility notes |
|---|---|---|---|---|---|

## Template Contracts

For each template, summarize architecture, thread topology, startup/timer/signature
ownership, memory/address constraints, adapter, and known incompatibilities.

## Conversion Matrix

| Visual ID | Seed | Variant | TSL->Slice | Slice audit | Slice->BM | Assembly | Baseline sim | Minimized | MLC | Final sim | Hardware | Consumers | Final status |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

## Acceptance Evidence

For each gate, list command, cwd, sanitized environment, start/end time, exit code,
PASS marker, parsed metrics, log paths, and artifact SHA-256.

## Hardware Results

| Visual ID | Seed | Variant | Context | Loops | Passes | Expected failures | Unexpected results | Reproduction rate | Drift | Status |
|---|---|---|---|---|---|---|---|---|---|---|

## Consumer Results

| Candidate SHA-256 | Consumer | Version | Command/log | Expected output | Result | Status |
|---|---|---|---|---|---|---|

## Published Artifacts

| Visual ID | Seed | Variant | Artifact | Bytes | SHA-256 | Qualification | Handoff path |
|---|---|---|---|---|---|---|---|

## Exceptions and Residual Risks

List blocked fields, unexecuted gates, pending retests, rate uncertainty, tool/version
limitations, user-supplied mappings, and any difference from the declared contract.

## Reproduction

List the immutable manifest, resolver evidence, runners, and exact order required to
rebuild the campaign without modifying source artifacts.
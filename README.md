# Dragon Copilot Skills

Reusable GitHub Copilot skills for Dragon TSL conversion and Bare Metal OBJ
minimization.

## Included Skills

- `dragon-tsl-to-bm`: Resolves Visual IDs and drives an auditable
  TSL -> Slice -> Bare Metal ASM/OBJ conversion and qualification workflow.
- `dragon-bm-minimization`: Minimizes or audits existing Dragon Bare Metal
  ASM/OBJ seeds while preserving declared software, hardware, and consumer
  oracles.

The skills are manifest-driven. They do not contain campaign paths, processor
defaults, seed identities, signatures, cache geometry, or credentials.

## Install

Clone this repository, open PowerShell in the repository root, and run:

```powershell
.\validate.ps1
.\install.ps1
```

The installer copies both folders to:

```text
%USERPROFILE%\.copilot\skills
```

It refuses to overwrite an existing installation. To update an existing copy,
create a backup and replace it with:

```powershell
.\install.ps1 -Replace
```

Start a new Copilot chat after installation. Reload the VS Code window if the
skills do not appear immediately.

## Use

Invoke either skill directly:

```text
/dragon-tsl-to-bm Convert these Visual IDs using this manifest.
/dragon-bm-minimization Minimize these OBJ files using this manifest.
```

Copilot may also select a skill automatically when the request matches its
description.

## Repository Validation

Run the bundled validator before every commit:

```powershell
.\validate.ps1
```

It validates skill frontmatter, JSON resources, Markdown links, expected files,
and the absence of concrete local paths or hexadecimal campaign constants.

## Publishing

This repository is intended for an approved private or internal Git service.
After creating the remote repository, connect and publish it with:

```powershell
git remote add origin <internal-repository-url>
git push -u origin main
```

Do not add campaign artifacts, hardware logs, credentials, internal share paths,
or unpublished seed data to this repository.
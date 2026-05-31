# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A personal PowerShell profile for Windows. The files are dot-sourced by `profile.ps1` at shell startup and are meant to be symlinked (or copied) into the PowerShell profile directory (`$HOME\Documents\PowerShell\`).

`private.ps1` is gitignored and holds secrets/machine-specific config.

## File layout

| File | Purpose |
|---|---|
| `profile.ps1` | Entry point — resolves symlink target, dot-sources all modules, initializes oh-my-posh |
| `aliases.ps1` | Short aliases (`k`, `d`, `g`, `vscode`, `openssl`) |
| `general.ps1` | Shared PS classes (`Command`, `CommandParameter`, `ContextCommands`), `Show-Help-Template`, `cdsr` |
| `GitCommands.ps1` | Git helper functions + `GitCommands` registry |
| `DockerCommands.ps1` | Docker helper functions + `DockerCommands` registry |
| `K8sCommands.ps1` | Kubernetes helper functions + `K8sCommands` registry |
| `FileCommands.ps1` | Filesystem helper functions + `FileCommands` registry |
| `choco.ps1` | Chocolatey tab-completion import |
| `oh-my-posh.json` | Oh-my-posh prompt theme |
| `private.ps1` | Gitignored — machine/secret-specific config |

## Help system pattern

Every domain module exposes a `<Domain>Commands` function that returns `[Command[]]` objects. `profile.ps1` wires these into `ShowHelp`, which accepts an optional context string (`git`/`g`, `docker`/`d`, `kubernetes`/`k8s`/`k`) and renders them via `Show-Help-Template` from `general.ps1`.

To add a new command to the help system:
1. Add the function to the relevant `*Commands.ps1` file.
2. Add a `[Command]::new(...)` entry to that file's `<Domain>Commands` function.

## How to apply the profile

Dot-source `profile.ps1` from your PowerShell `$PROFILE`, or symlink `$PROFILE` to point at `profile.ps1`. The `Import-File` helper in `profile.ps1` resolves paths relative to both the profile location and its symlink target.

## Naming conventions

- Git functions: `G` prefix (e.g. `GCommit`, `GNewBranch`)
- Docker functions: `D` prefix (e.g. `DBash`, `DRemoveNoneImages`)
- Kubernetes functions: `K` prefix (e.g. `KBash`, `KChangeNs`)
- File functions: descriptive names, no prefix (e.g. `CreateHardLinks`)

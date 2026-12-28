# System Lands (RBX)

**System Lands (RBX)** is a freedom-first LitRPG. It is a single-player, isometric-style overhead party-command game that zooms into 3D first- or third-person direct control, built on Roblox for mobile and Xbox first, with PC later.

Paths are the encompassing progression layer, with Class Paths and Profession Paths as categories alongside General, Solo, and Party Paths. The System data and rules are designed to be engine-agnostic so the game can be ported to another engine later.

## Status: pre-build research

This repository currently holds **research and design proposals only**. Game code starts after research sign-off. Everything marked "v1 proposal" needs owner sign-off before it becomes canon.

## Pre-build research

| Document | Contents |
| --- | --- |
| [docs/research/01-unified-path-system.md](docs/research/01-unified-path-system.md) | Unified Path + Class + Profession System spec (v1 proposal): slots, Dormant Paths, Tier rewards, stats and proficiencies, skill evolutions and merges, balance rules, and 8 starter Valewood Paths. |
| [docs/research/02-portability-architecture.md](docs/research/02-portability-architecture.md) | Engine-agnostic repository and module boundaries, folder structure, data/JSON mirror, and porting checklist. |
| [docs/research/03-external-agent-briefs.md](docs/research/03-external-agent-briefs.md) | Three research briefs: camera/UX benchmarks, progression pacing and economy, and Valewood 3D art direction. |
| [docs/research/04-roblox-camera-controls-streaming.md](docs/research/04-roblox-camera-controls-streaming.md) | Roblox technical architecture for 3D overhead-to-3rd/1st-person camera, Android touch and Xbox gamepad controls, 3x3 cell streaming, and 6-character AI party performance. |

## Background

The design builds on the earlier *System Lands: New Frontier* design (the Great System, 11 stats, action-based proficiencies, classes and professions, Valewood, cell-based world structure).

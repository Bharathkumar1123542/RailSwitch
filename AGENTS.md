# AGENTS.md — RailSwitch
RailSwitch tests whether VLMs can trace railway connectivity through switches, connect stations, and find valid routes.

## Scope
- Own `topology_generator.py` and switch/connectivity logic. Don't modify rendering or evaluation modules.
- Work separately; share Python files and sample JSON for integration.

## Rules
- Follow the existing JSON format (`sample_topology.json`); new fields only behind a flag.
- Never emit explicit x/y on nodes; rely on renderer auto-layout.
- Connectivity must mirror the `ground_truth_generator` solver exactly.
- Crossings: default to evaluator-safe encoding; true 4-track crossings only via opt-in flag (e.g. `through_pairs`).
- Cover 2-switch and 3+ switch layouts, straight and diverted states, crossings, disconnected tracks, multi-branch routes.
- Save every topology as JSON; use fixed seeds for reproducible layouts.
- A geometric crossing is not a junction. Never infer connectivity from visual overlap.

## Done when
- Connectivity tests pass and generated JSON renders unchanged.

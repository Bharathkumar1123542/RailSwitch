# RailSwitch Topology Suite Integration Notes

## Overview

This directory contains 51 generated railway topology JSON files for the RailSwitch benchmark. Each topology is deterministically generated and validated against structural integrity rules and connectivity parity with the reference solver.

## Directory Structure

```
data/topologies/
├── rail_101_*.json through rail_116_*.json    (48 compatible-mode files)
└── native_crossings/
    └── rail_113_*.json                        (3 native-mode files)
```

## Integration Steps

### 1. Copy to Annotation Directory

To use these topologies with the existing evaluation pipeline:

```bash
cp data/topologies/*.json data/annotations/topology/
```

**Important:** Do NOT copy files from `native_crossings/` to `data/annotations/topology/`. Native crossing layouts use a format extension not supported by the current evaluator.

### 2. Generate Ground Truth

```bash
PYTHONPATH=. python -m src.evaluation.ground_truth_generator
```

This will process all topologies in `data/annotations/topology/` and create ground truth files in `data/annotations/ground_truth/`.

### 3. Generate Questions

```bash
PYTHONPATH=. python -m src.evaluation.question_generator
```

This will create question sets in `data/annotations/questions/` for each ground truth file.

### 4. Run Model Evaluation

Proceed with the standard RailSwitch evaluation workflow using the generated questions.

## Native Crossing Caveat

**Native crossing layouts** (in `native_crossings/` subdirectory) use an extended JSON format:

- Crossing entries include `"through_pairs": [[ta1, ta2], [tb1, tb2]]`
- Each crossing node has degree 4 (not degree 2 as in compatible mode)
- The topology_id includes `_native` suffix

**Current evaluator limitation:** `compute_operational_paths` in `ground_truth_generator.py` treats native crossings as full 4-way junctions, allowing turns that the through_pairs should block. This produces incorrect ground truth.

**Workaround:** Keep native layouts separate until the evaluator is updated to honor `through_pairs`.

## Inactive-Branch Behavior

The switch-routing logic mirrors `compute_operational_paths` exactly, including this quirk:

**When arriving at a switch via the inactive branch (not incoming, not active), you may only exit via the incoming track.**

Example: Switch in straight state with incoming=T1, straight=T2 (active), diverted=T3 (inactive).
- Arriving via T3 (inactive) → can only exit via T1 (incoming)
- Arriving via T2 (active) → can only exit via T1 (incoming)
- Arriving via T1 (incoming) → can only exit via T2 (active)

This behavior is verified by test_inactive_branch_passthrough in `tests/test_switch_logic.py`.

## Layout Categories

| ID Range | Switch Count | Features | Count |
|----------|--------------|----------|-------|
| 101-103  | 2 switches   | Simple diverge, parallel, merge | 9 files (3×3 configs) |
| 104-105  | 3 switches   | Cascade, fan-out | 6 files (2×3) |
| 106      | 4 switches   | Yard ladder | 3 files |
| 107      | 6 switches   | Double ladder | 3 files |
| 108      | 8 switches   | Series cascade | 3 files |
| 109-110  | 2-3 switches | Multi-route with alternative paths | 6 files (2×3) |
| 111-112  | 1-2 switches | Compatible crossings (grade-separated) | 6 files (2×3) |
| 113      | 2 switches   | Native crossing (4-way with through_pairs) | 3 files (native_crossings/) |
| 114-115  | 1-2 switches | Faulty tracks blocking routes | 6 files (2×3) |
| 116      | 2 switches   | Disconnected components | 3 files |

**Total:** 48 compatible + 3 native = 51 files

Each base layout is emitted in 3 switch configurations:
- `_straight`: All switches in straight state
- `_diverted`: All switches in diverted state  
- `_alternating`: Switches alternate straight/diverted (SW1=straight, SW2=diverted, etc.)

Layouts where no station/endpoint pair changes reachability across configs are rejected (2 rejected: 3sw_alternate_route, crossing_native_simple).

## Recommended Evaluation Subset

For cost-efficient evaluation (≤10 topologies), use these representative files:

1. **rail_101_2sw_simple_diverge_straight.json** – Basic 2-switch diverge
2. **rail_104_3sw_cascade_alternating.json** – 3-switch series with mixed states
3. **rail_106_4sw_yard_ladder_diverted.json** – 4-switch yard, all diverted
4. **rail_107_6sw_double_ladder_straight.json** – Complex 6-switch layout
5. **rail_109_crossover_ladder_alternating.json** – Multi-route crossover
6. **rail_111_crossing_compatible_simple_straight.json** – Grade-separated crossing
7. **rail_114_faulty_blocks_route_diverted.json** – Faulty track impact
8. **rail_116_disconnected_components_straight.json** – Separate networks

This subset covers: 2-6 switches, all 3 config types, multi-route, crossings, faults, and disconnected components.

## Regeneration

To regenerate the full suite with the same seed:

```bash
PYTHONPATH=. python src/generator/generate_topologies.py --seed 42
```

For determinism, the same seed produces byte-identical JSON output.

## Validation

All generated files pass `validate_topology()` checks:
- Unique node and track IDs
- Valid track references (no dangling nodes)
- No self-loops or duplicate parallel tracks
- Switch nodes match switches list one-to-one
- Each switch has exactly 3 distinct incident tracks
- Valid switch states ("straight" or "diverted")
- Crossing nodes match crossing entries (degree 2 for compatible, degree 4 for native)

## Parity Verification

Switch-routing logic (`src/generator/switch_logic.compute_connectivity`) produces identical results to the reference solver (`src/evaluation/ground_truth_generator.compute_operational_paths`) for all compatible-mode layouts across all switch configurations.

Verified by `tests/test_layouts.py::TestParityWithGroundTruth`.

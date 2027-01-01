# Two-channel 3D steady-state tritium diffusion

## Problem description

This model extends the 2D steady-state tritium diffusion
example to the full 50 cm axial length of the two-channel
PbLi–RAFM pipe.

The material properties, uniform tritium generation rates,
interface conditions, and prescribed temperature of 600 K
are unchanged from the [2D model](../diffusion_2d/README.md).

The four exterior lateral steel surfaces are treated as
perfect sinks. Zero normal diffusive flux is imposed
naturally at both axial ends.

PbLi flow, trapping, and radioactive decay are neglected.

## Mesh

The mesh comprises 22,400 HEX8 elements, with 56, 10, and
40 elements in the physical x, y, and z directions,
respectively.

The transverse element size is 5 mm, matching the
original 2D mesh. The axial element size is 50 mm.

## Running the example

Tested with TMAP8 Docker image
`idaholab/tmap8:2025.10.07-999a9a7`
(MOOSE commit `0d4abf2e84`).

From this directory:

```bash
tmap8-opt -i pbli_rafm_two_channel_3d.i \
    Outputs/file_base=ss_600K_out
```

## Results

The three-dimensional PbLi concentration distribution
with the surrounding RAFM structure shown translucent:

![Three-dimensional PbLi tritium concentration](plots/two_channel_3d_steady_state_600K.png)

The transverse concentration distribution at y = 0.25 m:

![Transverse midpoint concentration](plots/two_channel_3d_steady_state_600K_midplane.png)

### Mobile tritium inventory

| Region | Inventory (mol) |
|---|---:|
| Left PbLi channel | 2.726324e-4 |
| Right PbLi channel | 1.710077e-4 |
| RAFM structure | 2.412423e-4 |
| Total | 6.848824e-4 |

The total generation rate is 1.08e-9 mol/s.
The integrated outward diffusive flux is 1.080677e-9 mol/s,
giving a global balance discrepancy of approximately 0.06265%.

## Verification

### Comparison against the 2D model

The uniform axial conditions allow the 3D solution
to reproduce the 2D concentration field. Integrated
quantities scale with the axial length of 0.5 m.

Run the comparison after completing the simulation:

```bash
python3 verify_2d_extrusion.py
```

All 18 scalar comparison checks passed using a relative
tolerance of 1e-7. The maximum observed relative
difference was 2.184e-9.

### Axial invariance

Concentrations were sampled at 501 uniformly spaced
points along three axial lines extending from y = 0
to y = 0.5 m.

![Axial concentration profiles](plots/two_channel_3d_steady_state_600K_axial.png)

Relative axial variation is defined as the difference
between the maximum and minimum sampled concentrations,
divided by the mean sampled concentration.

| Region | x (m) | z (m) | Mean concentration (mol/m³) | Relative variation |
|---|---:|---:|---:|---:|
| Left PbLi | 0.09 | 0.10 | 8.68538e-2 | 1.428e-8 |
| Right PbLi | 0.22 | 0.10 | 6.66154e-2 | 8.806e-9 |
| RAFM divider | 0.16 | 0.10 | 6.63872e-2 | 1.008e-8 |

Reference postprocessor outputs and sampled axial
concentrations are available in
[reference_results/](reference_results/).

These checks establish numerical agreement with the
2D reference model under axially invariant conditions.
They do not constitute physical validation or establish
mesh convergence for axially varying transport problems.

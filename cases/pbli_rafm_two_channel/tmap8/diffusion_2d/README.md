# Two-channel steady-state tritium diffusion

## Problem description

The model represents the 28 cm × 20 cm cross-section of the
two-channel PbLi–RAFM pipe. Both materials are held at 600 K,
with uniform tritium generation of 1e-7 mol/(m³ s) in each
PbLi channel.

The model considers steady-state diffusion, neglecting PbLi
flow, trapping, and radioactive decay. Local thermodynamic
equilibrium, Sieverts' law, and flux conservation are assumed
at the PbLi–RAFM interfaces. The exterior steel boundaries
are treated as perfect sinks.

Material properties follow the
[single-channel example](../../../pbli_rafm_single_channel/README.md#material-properties).

The physical x–z cross-section is represented in the
computational x–y plane.

## Running the example

Tested with TMAP8 Docker image
`idaholab/tmap8:2025.10.07-999a9a7`
(MOOSE commit `0d4abf2e84`).

From this directory:

```bash
tmap8-opt -i pbli_rafm_two_channel_2d.i
```

The default mesh uses 5 mm quadrilateral elements.
The refined solution shown below uses 1.25 mm elements:

```bash
tmap8-opt -i pbli_rafm_two_channel_2d.i \
    nx=224 nz=160 \
    Outputs/file_base=mesh_1p25mm
```

The Exodus output can be visualized in ParaView. The CSV output
contains material properties, interface concentrations, inventories,
and generation and permeation rates.

Integrated quantities are reported per unit axial channel length:
inventories in mol/m and generation and permeation rates in
mol/(m s).

## Results

Steady-state mobile tritium concentration at 600 K:

![Steady-state tritium concentration distribution](plots/steady_state_600K.png)

The concentration profile along the horizontal centerline
shows the concentration discontinuities at the PbLi–RAFM
interfaces and the zero-concentration condition at the exterior
steel boundaries.

![Horizontal centerline concentration profile](plots/steady_state_600K_centerline.png)

### Mobile tritium inventory

Results for the 1.25 mm mesh:

| Region | Inventory (mol/m) |
|---|---:|
| Left PbLi channel | 5.468e-4 |
| Right PbLi channel | 3.433e-4 |
| RAFM structure | 4.833e-4 |
| Total | 1.373e-3 |

## Verification

### Mesh convergence

The global balance discrepancy is calculated as the absolute
difference between the integrated outward diffusive flux
and total generation, divided by total generation.

| Element size (mm) | Elements | Total inventory (mol/m) | Balance discrepancy (%) |
|---:|---:|---:|---:|
| 10 | 560 | 1.359758e-3 | 0.250762 |
| 5 | 2240 | 1.369765e-3 | 0.062648 |
| 2.5 | 8960 | 1.372568e-3 | 0.015660 |
| 1.25 | 35840 | 1.373378e-3 | 0.003915 |

The integrated boundary flux discrepancy exhibits second-order
convergence. Total inventory changes by approximately 0.059%
between the two finest meshes.

### Interface penalty sensitivity

Penalty coefficients ranging from 1e-8 to 1e-2
mol/(m² s Pa^0.5) were tested using the 1.25 mm mesh.

The default coefficient of 1e-3 gives relative discrepancies
below 0.00004% between the interface-average concentration
ratios and the prescribed equilibrium solubility ratio.

The penalty coefficient is a numerical enforcement parameter,
rather than a physical interfacial mass transfer coefficient.

### Independent channel generation

Additional simulations were performed with tritium generation
in only one PbLi channel at a time. Both simulations produce
nonzero concentrations in the non-generating channel through
diffusion and interfacial exchange with the shared steel structure.

The sum of the two independently generated solutions agrees
with the both-channel solution to approximately floating-point
precision for the reported inventory, interface-average
concentration, and integrated flux postprocessors.

Reference CSV results are available in
[reference_results/](reference_results/).

These checks address the numerical implementation rather than
the physical accuracy of the material-property correlations
or modeling assumptions.

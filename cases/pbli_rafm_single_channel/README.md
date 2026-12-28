# PbLi–RAFM single channel

A standalone TMAP8 example of tritium transport in a PbLi
channel surrounded by reduced-activation ferritic/martensitic
(RAFM) steel, representative of a simplified geometry relevant
to liquid-metal breeding blankets.

## Problem description

The model represents the 2D cross-section of an 8 cm × 12 cm
PbLi channel surrounded by 4 cm of F82H steel.

Tritium is generated uniformly in PbLi at 1e-7 mol/(m³ s),
with both materials held at 600 K.

The initial model considers steady-state diffusion, neglecting
PbLi flow, trapping, and radioactive decay. Local thermodynamic
equilibrium, Sieverts' law, and flux conservation are assumed
at the PbLi–RAFM interface. The outer RAFM boundary is treated
as a perfect sink.

![Cross-section of the PbLi channel surrounded by RAFM steel](plots/problem_setup.png)

## Material properties

Diffusivities and solubilities are implemented as
temperature-dependent Arrhenius functions.

- PbLi diffusivity: [Terai et al. (1992)](https://doi.org/10.1016/0022-3115(92)90504-E).
- PbLi solubility: [Reiter (1991)](https://doi.org/10.1016/0920-3796(91)90003-9).
- F82H diffusivity and solubility: [Serra et al. (1997)](https://doi.org/10.1016/S0022-3115(97)00021-4).

The PbLi correlations follow those used by
[Humrickhouse and Merrill (2018)](https://doi.org/10.1016/j.fusengdes.2017.04.099)
in their FNSF tritium analysis. The F82H correlations are based
on deuterium measurements and are used here without an
isotope-specific correction.

## Running the example

Tested with TMAP8 Docker image `idaholab/tmap8:2025.10.07-999a9a7`
(MOOSE commit `0d4abf2e84`).

From the `tmap8/` directory:

```bash
tmap8-opt -i pbli_rafm_single_channel.i
```

See the [TMAP8 installation documentation](https://tmap8.inl.gov)
for available installation options.

The Exodus output can be visualized in ParaView. The CSV output
contains material properties, interface concentrations, inventories,
and generation and permeation rates. Integrated quantities are
reported per unit out-of-plane channel length.

## Results

Steady-state tritium concentration at 600 K:

![Steady-state tritium concentration distribution](plots/steady_state_600K.png)

The concentration profile along the horizontal centerline shows the
concentration discontinuities at the PbLi–RAFM interfaces and the
zero-concentration condition at the outer steel boundaries.

![Horizontal centerline concentration profile](plots/steady_state_600K_centerline.png)

## Verification

Material-property checks, interface penalty sensitivity tests,
and mesh convergence studies were performed. The default 5 mm
mesh gives a global tritium balance discrepancy of approximately
0.106%, which decreases with mesh refinement.

Reference CSV results are available in `tmap8/reference_results/`.

A separate 1D slab problem is included in `tmap8/verification/`
to compare the numerical solution against an analytical solution.

From that directory:

```bash
tmap8-opt -i pbli_rafm_slab_1d.i
python3 analytical_comparison.py pbli_rafm_slab_1d_out.csv --nx 16
```

The analytical comparison passed for meshes of 16, 32, and 64
elements. These checks address the numerical implementation,
rather than the physical accuracy of the material-property
correlations or modeling assumptions.

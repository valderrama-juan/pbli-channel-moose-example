# Tritium transport with TMAP8

Standalone tritium transport models of the two-channel PbLi–RAFM
geometry. The TMAP8 meshes are generated independently of the
Cardinal meshes using the shared geometry definition.

## Simulation cases

- [diffusion_2d](diffusion_2d/README.md): steady-state tritium
  diffusion in the pipe cross-section with uniform generation
  in both PbLi channels.
- [diffusion_3d](diffusion_3d/README.md): three-dimensional
  steady-state diffusion, verified against the 2D solution
  under axially invariant conditions.

## Geometry

The geometry parameters are generated from
[pipe_geometry_info.json](../mesh_generation/pipe_geometry_info.json)
and converted from centimeters to meters.

From this directory:
```bash
python3 generate_geometry_parameters.py \
    --dimension 2 \
    --cell-size 0.005 \
    --output diffusion_2d/geometry_parameters.i
```

The generated parameters are included with the simulation case.

For the three-dimensional model:

```bash
python3 generate_geometry_parameters.py \
    --dimension 3 \
    --cell-size 0.005 \
    --axial-elements 10 \
    --output diffusion_3d/geometry_parameters.i
```

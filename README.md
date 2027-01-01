# PbLi Channel Multiphysics Examples

Multiphysics examples of PbLi channels in RAFM steel, built with MOOSE-based tools. Each case has its own folder under `cases/`.

## Cases

- [`pbli_rafm_single_channel`](cases/pbli_rafm_single_channel/README.md): steady-state tritium transport in a single PbLi channel surrounded by RAFM steel, modeled with TMAP8. Includes a 1D analytical verification case.
- [`pbli_rafm_two_channel`](cases/pbli_rafm_two_channel/README.md): two PbLi channels in a RAFM steel pipe, with a 14.1 MeV neutron source on one side. Includes a Cardinal neutronics model, an OpenMC–Cardinal benchmark, and a standalone TMAP8 tritium transport model.

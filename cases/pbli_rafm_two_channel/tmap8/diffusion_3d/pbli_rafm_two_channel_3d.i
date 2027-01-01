# Steady-state tritium transport in two PbLi channels
# surrounded by RAFM (F82H) steel.
#
# 3D pipe with physical coordinates (x, y, z).
# The axial direction is y, with zero normal flux at both ends.
# All spatial dimensions are in meters.

!include geometry_parameters.i

# Physical constants
R = 8.31446261815324       # J/(mol K)
N_A = 6.02214076e23        # atoms/mol
eV_to_Jmol = 96485.33212  # J/mol per eV/particle

# Prescribed temperature [K]
T_ref = 600

# PbLi tritium diffusivity (Terai et al.)
D0_pbli = 2.50e-7         # m^2/s
ED_pbli = 27000           # J/mol

# PbLi Sievert's solubility (Reiter)
K0_pbli = 1.26e-3         # mol T/(m^3 Pa^0.5)
EK_pbli = 1350            # J/mol

# F82H tritium diffusivity (Serra et al.)
D0_rafm = 1.07e-7         # m^2/s
ED_rafm = ${fparse 0.144 * eV_to_Jmol}

# F82H Sieverts' solubility (Serra et al.)
K0_rafm = ${fparse 4.54e23 / N_A}
EK_rafm = ${fparse 0.278 * eV_to_Jmol}

# Uniform volumetric tritium generation in PbLi
# Units: mol of T atoms/(m^3 s)
tritium_source_left = 1.0e-7
tritium_source_right = 1.0e-7

# Numerical penalty coefficient for enforcing local
# thermodynamic equilibrium at the PbLi-RAFM interface.
# The penalized flux is proportional to
# (C_pbli/K_pbli - C_rafm/K_rafm).
# Not a measured physical mass transfer coefficient.
# Units in this formulation: mol T/(m^2 s Pa^0.5)
interface_penalty = 1e-3

[Mesh]
  # Generate the entire rectangular domain.
  [pipe]
    type = GeneratedMeshGenerator
    dim = 3
    elem_type = HEX8
    xmin = 0
    xmax = ${pipe_width}
    ymin = 0
    ymax = ${pipe_length}
    zmin = 0
    zmax = ${pipe_height}
    nx = ${nx}
    ny = ${ny}
    nz = ${nz}
  []

  # Assign the left PbLi channel to block 1.
  [left_channel]
    type = ParsedSubdomainMeshGenerator
    input = pipe
    combinatorial_geometry = 'x > ${left_x_min} & x < ${left_x_max} & z > ${channel_z_min} & z < ${channel_z_max}'
    block_id = 1
  []

  # Assign the right PbLi channel to block 2.
  [right_channel]
    type = ParsedSubdomainMeshGenerator
    input = left_channel
    combinatorial_geometry = 'x > ${right_x_min} & x < ${right_x_max} & z > ${channel_z_min} & z < ${channel_z_max}'
    block_id = 2
  []

  # Remaining elements belong to RAFM steel (block 0).
  [name_blocks]
    type = RenameBlockGenerator
    input = right_channel
    old_block = '0 1 2'
    new_block = 'rafm pbli_left pbli_right'
  []

  # Left channel interface, oriented from PbLi toward RAFM.
  [left_channel_interface]
    type = SideSetsBetweenSubdomainsGenerator
    input = name_blocks
    primary_block = pbli_left
    paired_block = rafm
    new_boundary = pbli_left_rafm
  []

  # Right channel interface, oriented from PbLi toward RAFM.
  [right_channel_interface]
    type = SideSetsBetweenSubdomainsGenerator
    input = left_channel_interface
    primary_block = pbli_right
    paired_block = rafm
    new_boundary = pbli_right_rafm
  []

  # Reverse-oriented interfaces for diagnostics.
  [left_rafm_interface]
    type = SideSetsBetweenSubdomainsGenerator
    input = right_channel_interface
    primary_block = rafm
    paired_block = pbli_left
    new_boundary = rafm_pbli_left
  []

  [right_rafm_interface]
    type = SideSetsBetweenSubdomainsGenerator
    input = left_rafm_interface
    primary_block = rafm
    paired_block = pbli_right
    new_boundary = rafm_pbli_right
    show_info = true
  []
[]

[Variables]
  [c_pbli]
    block = 'pbli_left pbli_right'
    family = LAGRANGE
    order = FIRST
    initial_condition = 0
  []

  [c_rafm]
    block = rafm
    family = LAGRANGE
    order = FIRST
    initial_condition = 0
  []
[]

[AuxVariables]
  [temperature]
    family = LAGRANGE
    order = FIRST
    initial_condition = ${T_ref}
  []
[]

[Kernels]
  [diffusion_pbli]
    type = ADMatDiffusion
    variable = c_pbli
    block = 'pbli_left pbli_right'
    diffusivity = diffusivity_pbli
  []

  [diffusion_rafm]
    type = ADMatDiffusion
    variable = c_rafm
    block = rafm
    diffusivity = diffusivity_rafm
  []

  [generation_pbli_left]
    type = ADBodyForce
    variable = c_pbli
    block = pbli_left
    value = ${tritium_source_left}
  []

  [generation_pbli_right]
    type = ADBodyForce
    variable = c_pbli
    block = pbli_right
    value = ${tritium_source_right}
  []
[]

[Materials]
  # PbLi properties
  [diffusivity_pbli]
    type = ADParsedMaterial
    block = 'pbli_left pbli_right'
    property_name = diffusivity_pbli
    coupled_variables = temperature
    expression = '${D0_pbli}*exp(-${ED_pbli}/(${R}*temperature))'
  []

  [solubility_pbli]
    type = ADParsedMaterial
    block = 'pbli_left pbli_right'
    property_name = solubility_pbli
    coupled_variables = temperature
    expression = '${K0_pbli}*exp(-${EK_pbli}/(${R}*temperature))'
  []

  # RAFM properties
  [diffusivity_rafm]
    type = ADParsedMaterial
    block = rafm
    property_name = diffusivity_rafm
    coupled_variables = temperature
    expression = '${D0_rafm}*exp(-${ED_rafm}/(${R}*temperature))'
  []

  [solubility_rafm]
    type = ADParsedMaterial
    block = rafm
    property_name = solubility_rafm
    coupled_variables = temperature
    expression = '${K0_rafm}*exp(-${EK_rafm}/(${R}*temperature))'
  []

  # Concentration mismatch accounting for the
  # equilibrium partitioning between PbLi and RAFM.
  [interface_jump]
    type = SolubilityRatioMaterial
    boundary = 'pbli_left_rafm pbli_right_rafm'
    solubility_primary = solubility_pbli
    solubility_secondary = solubility_rafm
    concentration_primary = c_pbli
    concentration_secondary = c_rafm
  []
[]

[InterfaceKernels]
  [pbli_rafm_coupling]
    type = ADPenaltyInterfaceDiffusion
    variable = c_pbli
    neighbor_var = c_rafm
    boundary = 'pbli_left_rafm pbli_right_rafm'
    jump_prop_name = solubility_ratio
    penalty = ${interface_penalty}
  []
[]

[BCs]
  [perfect_sink]
    type = DirichletBC
    variable = c_rafm
    boundary = 'left right back front'
    value = 0
  []
[]

[Postprocessors]
  [T_average]
    type = ElementAverageValue
    variable = temperature
    execute_on = INITIAL
  []

  [D_pbli_average]
    type = ADElementAverageMaterialProperty
    block = 'pbli_left pbli_right'
    mat_prop = diffusivity_pbli
    execute_on = INITIAL
  []

  [K_pbli_average]
    type = ADElementAverageMaterialProperty
    block = 'pbli_left pbli_right'
    mat_prop = solubility_pbli
    execute_on = INITIAL
  []

  [D_rafm_average]
    type = ADElementAverageMaterialProperty
    block = rafm
    mat_prop = diffusivity_rafm
    execute_on = INITIAL
  []

  [K_rafm_average]
    type = ADElementAverageMaterialProperty
    block = rafm
    mat_prop = solubility_rafm
    execute_on = INITIAL
  []

  [C_pbli_interface_left]
    type = SideAverageValue
    variable = c_pbli
    boundary = pbli_left_rafm
    execute_on = TIMESTEP_END
  []

  [C_pbli_interface_right]
    type = SideAverageValue
    variable = c_pbli
    boundary = pbli_right_rafm
    execute_on = TIMESTEP_END
  []

  [C_rafm_interface_left]
    type = SideAverageValue
    variable = c_rafm
    boundary = rafm_pbli_left
    execute_on = TIMESTEP_END
  []

  [C_rafm_interface_right]
    type = SideAverageValue
    variable = c_rafm
    boundary = rafm_pbli_right
    execute_on = TIMESTEP_END
  []

  [inventory_pbli_left]
    type = ElementIntegralVariablePostprocessor
    variable = c_pbli
    block = pbli_left
    execute_on = TIMESTEP_END
  []

  [inventory_pbli_right]
    type = ElementIntegralVariablePostprocessor
    variable = c_pbli
    block = pbli_right
    execute_on = TIMESTEP_END
  []

  [inventory_rafm]
    type = ElementIntegralVariablePostprocessor
    variable = c_rafm
    block = rafm
    execute_on = TIMESTEP_END
  []

  [pbli_volume_left]
    type = VolumePostprocessor
    block = pbli_left
    execute_on = 'INITIAL TIMESTEP_END'
  []

  [pbli_volume_right]
    type = VolumePostprocessor
    block = pbli_right
    execute_on = 'INITIAL TIMESTEP_END'
  []

  [generation_left]
    type = ScalePostprocessor
    value = pbli_volume_left
    scaling_factor = ${tritium_source_left}
    execute_on = 'INITIAL TIMESTEP_END'
  []

  [generation_right]
    type = ScalePostprocessor
    value = pbli_volume_right
    scaling_factor = ${tritium_source_right}
    execute_on = 'INITIAL TIMESTEP_END'
  []

  [total_generation]
    type = ParsedPostprocessor
    pp_names = 'generation_left generation_right'
    expression = 'generation_left + generation_right'
    execute_on = 'INITIAL TIMESTEP_END'
  []

  [outward_flux]
    type = ADSideDiffusiveFluxIntegral
    variable = c_rafm
    boundary = 'left right back front'
    diffusivity = diffusivity_rafm
    execute_on = TIMESTEP_END
  []
[]

[Preconditioning]
  [smp]
    type = SMP
    full = true
  []
[]

[Executioner]
  type = Steady
  solve_type = NEWTON

  petsc_options_iname = '-ksp_type -pc_type'
  petsc_options_value = 'preonly lu'

  nl_rel_tol = 1e-8
  nl_abs_tol = 1e-17
[]

[Outputs]
  exodus = true
  csv = true
[]

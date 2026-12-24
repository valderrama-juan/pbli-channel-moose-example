# This is a stand-alone tritium transport model of
# a single PbLi channel surrounded by RAFM (F82H)
# steel.
#
# It involves a 2D Cartesian cross-section.
# All spatial dimensions are in meters (m)

# Geometry parameters
pbli_half_width = 0.04
pbli_half_height = 0.06
rafm_thickness = 0.04

outer_half_width = ${fparse pbli_half_width + rafm_thickness}
outer_half_height = ${fparse pbli_half_height + rafm_thickness}

# Mesh resolution
nx = 32
ny = 40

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
tritium_source = 1.0e-7

# Numerical penalty coefficient for enforcing local
# thermodynamic equilibrium at the PbLi-RAFM interface.
# The penalized flux is proportional to
# (C_pbli/K_pbli - C_rafm/K_rafm).
# Not a measured physical mass transfer coefficient.
# Units in this formulation: mol T/(m^2 s Pa^0.5)
interface_penalty = 1e-3

[Mesh]
  # Generate the entire rectangular domain.
  [rectangle]
    type = GeneratedMeshGenerator
    dim = 2
    elem_type = QUAD4
    xmin = ${fparse -outer_half_width}
    xmax = ${outer_half_width}
    ymin = ${fparse -outer_half_height}
    ymax = ${outer_half_height}
    nx = ${nx}
    ny = ${ny}
  []

  # Assign elements inside the channel to block 1.
  # Elements outside the channel remain in block 0.
  [pbli_region]
    type = ParsedSubdomainMeshGenerator
    input = rectangle
    combinatorial_geometry = 'abs(x) < ${pbli_half_width} & abs(y) < ${pbli_half_height}'
    block_id = 1
  []

  # Assign meaningful names to the material blocks.
  [name_blocks]
    type = RenameBlockGenerator
    input = pbli_region
    old_block = '0 1'
    new_block = 'rafm pbli'
  []

  # Interface sideset, oriented from PbLi toward RAFM.
  [pbli_interface]
    type = SideSetsBetweenSubdomainsGenerator
    input = name_blocks
    primary_block = pbli
    paired_block = rafm
    new_boundary = pbli_rafm
  []

  # Reverse-oriented sideset for diagnostics.
  [rafm_interface]
    type = SideSetsBetweenSubdomainsGenerator
    input = pbli_interface
    primary_block = rafm
    paired_block = pbli
    new_boundary = rafm_pbli
    show_info = true
  []
[]

[Variables]
  [c_pbli]
    block = pbli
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
    block = pbli
    diffusivity = diffusivity_pbli
  []

  [diffusion_rafm]
    type = ADMatDiffusion
    variable = c_rafm
    block = rafm
    diffusivity = diffusivity_rafm
  []

  [generation_pbli]
    type = ADBodyForce
    variable = c_pbli
    block = pbli
    value = ${tritium_source}
  []
[]

[Materials]
  # PbLi properties
  [diffusivity_pbli]
    type = ADParsedMaterial
    block = pbli
    property_name = diffusivity_pbli
    coupled_variables = temperature
    expression = '${D0_pbli}*exp(-${ED_pbli}/(${R}*temperature))'
  []

  [solubility_pbli]
    type = ADParsedMaterial
    block = pbli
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
    boundary = pbli_rafm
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
    boundary = pbli_rafm
    jump_prop_name = solubility_ratio
    penalty = ${interface_penalty}
  []
[]

[BCs]
  [perfect_sink]
    type = DirichletBC
    variable = c_rafm
    boundary = 'left right top bottom'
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
    block = pbli
    mat_prop = diffusivity_pbli
    execute_on = INITIAL
  []

  [K_pbli_average]
    type = ADElementAverageMaterialProperty
    block = pbli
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

  [C_pbli_interface]
    type = SideAverageValue
    variable = c_pbli
    boundary = pbli_rafm
    execute_on = TIMESTEP_END
  []

  [C_rafm_interface]
    type = SideAverageValue
    variable = c_rafm
    boundary = rafm_pbli
    execute_on = TIMESTEP_END
  []

  [inventory_pbli]
    type = ElementIntegralVariablePostprocessor
    variable = c_pbli
    block = pbli
    execute_on = TIMESTEP_END
  []

  [inventory_rafm]
    type = ElementIntegralVariablePostprocessor
    variable = c_rafm
    block = rafm
    execute_on = TIMESTEP_END
  []

  [pbli_area]
    type = VolumePostprocessor
    block = pbli
    execute_on = 'INITIAL TIMESTEP_END'
  []

  [total_generation]
    type = ScalePostprocessor
    value = pbli_area
    scaling_factor = ${tritium_source}
    execute_on = 'INITIAL TIMESTEP_END'
  []

  [outward_flux]
    type = ADSideDiffusiveFluxIntegral
    variable = c_rafm
    boundary = 'left right top bottom'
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

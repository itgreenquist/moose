[Problem]
  coord_type = RZ
  rz_coord_axis = Y
[]

[Mesh]
  [clad]
    type = GeneratedMeshGenerator
    dim = 2
    xmin = 0.03
    xmax = 0.03556
    nx = 2
    ymin = 0.0
    ymax = 2.5
    ny = 900
  []
  [fuel]
    type = GeneratedMeshGenerator
    dim = 2
    xmin = 0.03556
    xmax = 0.043
    nx = 4
    ymin = 0.0
    ymax = 2.5
    ny = 900
  []
  [stitch]
    type = StitchedMeshGenerator
    inputs = 'clad fuel'
    stitch_boundaries_pairs = 'right left'
    clear_stitched_boundary_ids = true
  []
  [name_clad]
    type = SubdomainBoundingBoxGenerator
    input = stitch
    bottom_left = '0.03 0.0 0.0'
    top_right = '0.03556 2.5 0.0'
    location = INSIDE
    block_id = 0
    block_name = clad
  []
  [name_fuel]
    type = SubdomainBoundingBoxGenerator
    input = name_clad
    bottom_left = '0.03556 0.0 0.0'
    top_right = '0.043 2.5 0.0'
    location = INSIDE
    block_id = 1
    block_name = fuel
  []
[]

[Variables]
  [T]
    initial_condition = 498
  []
[]

[Kernels]
  [heat_conduction]
    type = HeatConduction
    variable = T
    diffusion_coefficient = k
    diffusion_coefficient_dT = k_dT
  []
  [heat_generation]
    type = HeatSource
    variable = T
    function = f_heat_gen
  []
[]

[Functions]
  [f_heat_gen]
    type = PiecewiseLinear
    data_file = q_test1.csv
    format = columns
    axis = y
  []
  [f_h_water]
    type = PiecewiseLinear
    data_file = h_test1.csv
    format = columns
    axis = y
  []
  [f_x]
    type = ParsedFunction
    value = 'x'
  []
[]

[Materials]
  [k_fuel]
    # https://link.springer.com/content/pdf/10.1007/BF02642559.pdf
    type = DerivativeParsedMaterial
    f_name = k
    block = fuel
    args = T
    function = '3.5887 + 0.0373 * T'
    derivative_order = 2
    outputs = exodus
  []
  [k_clad]
    # https://www.tandfonline.com/doi/pdf/10.1080/18811248.1975.9733170
    type = DerivativeParsedMaterial
    f_name = k
    block = clad
    args = T
    function = '100 * (0.113 + 2.25e-5 * T + 0.725e-8 * T^2)'
    derivative_order = 2
    outputs = exodus
  []
[]

[BCs]
  [zero_flux]
    type = NeumannBC
    variable = T
    boundary = 'bottom top right'
    value = 0
  []
  [convection]
    type = ConvectiveFluxFunction
    variable = T
    T_infinity = 498
    boundary = 'left'
    coefficient = f_heat_gen
    coefficient_function_type = TIME_AND_POSITION
  []
[]

[AuxVariables]
  [heat_gen_rate]
    order = CONSTANT
    family = MONOMIAL
  []
  [heat_transfer_coefficient]
    order = CONSTANT
    family = MONOMIAL
  []
  [flux_radial]
    order = CONSTANT
    family = MONOMIAL
  []
  [flux_axial]
    order = CONSTANT
    family = MONOMIAL
  []
[]

[AuxKernels]
  [heat_gen_rate]
    type = FunctionAux
    variable = heat_gen_rate
    function = f_heat_gen
  []
  [heat_transfer_coefficient]
    type = FunctionAux
    variable = heat_transfer_coefficient
    function = f_h_water
  []
  [flux_radial]
    type = DiffusionFluxAux
    variable = flux_radial
    component =  x
    diffusion_variable = T
    diffusivity = k
  []
  [flux_axial]
    type = DiffusionFluxAux
    variable = flux_axial
    component = y
    diffusion_variable = T
    diffusivity = k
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
  line_search = none
  automatic_scaling = true
  l_max_its = 2000
  nl_abs_tol = 1e-8
  nl_rel_tol = 1e-9
[]

[VectorPostprocessors]
  [radial_flux]
    type = SideValueSampler
    boundary = 'left'
    variable = flux_radial
    sort_by = y
  []
[]

[Outputs]
  exodus = true
  csv = True
[]

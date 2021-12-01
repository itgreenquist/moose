[Problem]
  coord_type = RZ
  rz_coord_axis = Y
[]

[Mesh]
  [clad]
    type = GeneratedMeshGenerator
    dim = 2
    xmin = 0.0250
    xmax = 0.0259
    nx = 2
    ymin = 0.0
    ymax = 2.5
    ny = 1800
  []
  [fuel]
    type = GeneratedMeshGenerator
    dim = 2
    xmin = 0.0259
    xmax = 0.0359
    nx = 4
    ymin = 0.0
    ymax = 2.5
    ny = 1800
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
    bottom_left = '0.0250 0.0 0.0'
    top_right = '0.0259 2.5 0.0'
    location = INSIDE
    block_id = 0
    block_name = clad
  []
  [name_fuel]
    type = SubdomainBoundingBoxGenerator
    input = name_clad
    bottom_left = '0.0259 0.0 0.0'
    top_right = '0.0359 2.5 0.0'
    location = INSIDE
    block_id = 1
    block_name = fuel
  []
[]

[Variables]
  [T]
    initial_condition = 600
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
    block = fuel
    function = f_heat_gen
  []
[]

[Functions]
  [f_heat_gen]
    type = PiecewiseLinear
    data_file = heat_generation_rate.csv
    #data_file = q_test1.csv
    format = columns
    axis = y
  []
  [f_h_water]
    type = PiecewiseLinear
    data_file = heat_transfer_coefficient.csv
    #data_file = h_test1.csv
    format = columns
    axis = y
  []
  [f_T_water]
    type = PiecewiseLinear
    data_file = water_temperatures.csv
    #data_file = T_test1.csv
    format = columns
    axis = y
  []
[]

[Materials]
  [k_liquidmetal]
    # https://link.springer.com/content/pdf/10.1007/BF02642559.pdf
    type = DerivativeParsedMaterial
    f_name = k_lm
    block = fuel
    args = T
    function = '3.5887 + 0.0373 * T'
    derivative_order = 1
    outputs = exodus
  []
  [k_uo2]
    # Harding and Martin, 1989
    type = DerivativeParsedMaterial
    f_name = k_uo2
    block = fuel
    args = T
    function = '(0.0375+2.165e-4*T)^-1 + 4.715e9*T^-2 * exp(-16363/T)'
    derivative_order = 2
    outputs = exodus
  []
  [rho_liquidmetal]
    # Gasior et al., 2000
    type = DerivativeParsedMaterial
    f_name = rho_lm
    block = fuel
    args = T
    function = '(8.256 - 0.001049 * T) * 1000'
    derivative_order = 1
    outputs = exodus
  []
  [rho_uo2]
    # Popov et al., 2000
    type = DerivativeParsedMaterial
    f_name = rho_uo2
    block = fuel
    args = T
    constant_names = '      al      bl       cl         dl        ah      bh      ch       dh       rho0'
    constant_expressions = '0.99734 9.802e-6 -2.705e-10 4.391e-13 0.99672 1.18e-5 -2.43e-9 1.22e-12 10970'
    function = 'if(T<=923, rho0 * (al + T * (bl + T * (cl + dl * T)))^-3,
                           rho0 * (ah + T * (bh * T * (ch + dh * T)))^-3)'
    derivative_order = 2
    outputs = exodus
  []
  [k_fuel]
    # https://link.springer.com/content/pdf/10.1007/PL00020339.pdf
    type = DerivativeParsedMaterial
    f_name = k
    block = fuel
    args = T
    material_property_names = 'k_lm(T) k_uo2(T) rho_lm(T) rho_uo2(T)'
    constant_names = 'w_uo2'
    constant_expressions = '0.2'
    function = 'v_uo2 := (w_uo2 / rho_uo2) / (w_uo2 / rho_uo2 + (1 - w_uo2) / rho_lm);
                f1 := (1 - k_uo2 / k_lm) / (2 + k_uo2 / k_lm);
                k_lm * (1 - 2 * v_uo2 * f1) / (1 + v_uo2 * f1)'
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
    T_infinity = f_T_water
    boundary = 'left'
    coefficient = f_h_water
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
  [T_water]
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
  [T_water]
    type = FunctionAux
    variable = T_water
    function = f_T_water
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
  petsc_options = '-snes_ksp_ew'
  petsc_options_iname = '-pc_type -pc_factor_mat_solver_package -ksp_gmres_restart'
  petsc_options_value = 'lu       superlu_dist                  51'
  line_search = none
  automatic_scaling = true
  l_max_its = 2000
  nl_abs_tol = 1e-8
  nl_rel_tol = 1e-9
[]

[Postprocessors]
  [T_fuel]
    type = AverageNodalVariableValue
    variable = T
    block = fuel
  []
  [T_clad]
    type = AverageNodalVariableValue
    variable = T
    block = clad
  []
  [T_fuel_max]
    type = NodalExtremeValue
    variable = T
    value_type = max
    block = fuel
  []
  [T_clad_max]
    type = NodalExtremeValue
    variable = T
    value_type = max
    block = clad
  []
[]

[VectorPostprocessors]
  [radial_flux]
    type = SideValueSampler
    boundary = 'left'
    variable = flux_radial
    sort_by = y
  []
  [pipe_temperature]
    type = NodalValueSampler
    boundary = 'left'
    variable = T
    sort_by = y
  []
[]

[Outputs]
  exodus = true
  csv = True
[]

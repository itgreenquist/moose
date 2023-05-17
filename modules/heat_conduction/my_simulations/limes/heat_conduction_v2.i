#   I accidentaly deleted all my input files :(, so I'm recovering this one from
#   a run log.

#   Heat transfer simulation of a heat pipe case study using UO2-Liquid Metal
#   Suspension (LIMES) fuel. This is meant to be coupled to neutronics,
#   heat transfer, and water state modules in Python. Results from those modules
#   are input here as CSV files. See the [Functions] block.

#   March 23, 2023
#   Ian Greenquist, PhD

[Mesh]
    [pipe]
        type = GeneratedMeshGenerator
        dim = 2
        xmin = 0.025
        xmax = 0.0259
        nx = 2
        ymin = 0
        ymax = 2.5
        ny = 1800
    []
    [fuel]
        type = GeneratedMeshGenerator
        dim = 2
        xmin = 0.0259
        xmax = 0.0359
        nx = 20
        ymin = 0
        ymax = 2.5
        ny = 1800
    []
    [stitch]
        type = StitchedMeshGenerator
        inputs = 'pipe fuel'
        stitch_boundaries_pairs = 'right left'
    []
    [name_pipe]
        type = SubdomainBoundingBoxGenerator
        input = stitch
        bottom_left = '0.025 0.0 0.0'
        top_right = '0.0259 2.5 0.0'
        block_id = 0
        block_name = pipe
    []
    [name_fuel]
        type = SubdomainBoundingBoxGenerator
        input = name_pipe
        bottom_left = '0.0259 0.0 0.0'
        top_right = '0.0359 2.5 0.0'
        block_id = 1
        block_name = fuel
    []
[]

[Functions]
    [f_T_water]
        type = PiecewiseLinear
        data_file = water_temperatures_test.csv
        format = columns
        axis = y
        x_index_in_file = 0
        y_index_in_file = 1
    []
    [f_h_water]
        type = PiecewiseLinear
        data_file = heat_transfer_coefficient_test.csv
        format = columns
        axis = y
        x_index_in_file = 0
        y_index_in_file = 1
        xy_in_file_only = false
    []
    [f_heat_gen]
        type = PiecewiseLinear
        data_file = heat_generation_rate_test.csv
        format = columns
        axis = y
        x_index_in_file = 0
        y_index_in_file = 1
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
        diffusion_coefficient_dT = dk_dT
    []
    [heat_generation]
        type = HeatSource
        variable = T
        function = f_heat_gen
    []
[]

[AuxVariables]
    [T_water]
        order = CONSTANT
        family = MONOMIAL
    []
    [avg_fuel_T]
        order = CONSTANT
        family = MONOMIAL
        block = fuel
    []
    [avg_pipe_T]
        order = CONSTANT
        family = MONOMIAL
        block = pipe
    []
    [flux_axial]
        order = CONSTANT
        family = MONOMIAL
    []
    [flux_radial]
        order = CONSTANT
        family = MONOMIAL
    []
    [heat_gen_rate]
        order = CONSTANT
        family = MONOMIAL
    []
    [heat_transfer_coefficient]
        order = CONSTANT
        family = MONOMIAL
    []
[]

[AuxKernels]
    [T_water]
        type = FunctionAux
        variable = T_water
        function = f_T_water
    []
    [avg_fuel_T]
        type = SpatialUserObjectAux
        variable = avg_fuel_T
        user_object = fuel_layered_avg_T
        block = fuel
    []
    [avg_pipe_T]
        type = SpatialUserObjectAux
        variable = avg_pipe_T
        user_object = pipe_layered_avg_T
        block = pipe
    []
    [flux_axial]
        type = DiffusionFluxAux
        variable = flux_axial
        diffusion_variable = T
        diffusivity = k
        component = y
    []
    [flux_radial]
        type = DiffusionFluxAux
        variable = flux_radial
        diffusion_variable = T
        diffusivity = k
        component = x
    []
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
[]

[UserObjects]
    [fuel_layered_avg_T]
        type = LayeredAverage
        variable = T
        direction = y
        num_layers = 125
        block = fuel
    []
    [pipe_layered_avg_T]
        type = LayeredAverage
        variable = T
        direction = y
        num_layers = 125
        block = pipe
    []
[]

[BCs]
    [convection]
        type = ConvectiveFluxFunction
        variable = T
        boundary = left
        coefficient = f_h_water
        T_infinity = f_T_water
    []
    [zero_flux]
        type = NeumannBC
        variable = T
        boundary = 'bottom top right'
        value = 0
    []
[]

[Materials]
    [rho_uo2]
        type = DerivativeParsedMaterial
        property_name = rho_uo2
        coupled_variables = 'T'
        block = fuel
        constant_names = 'al bl cl dl ah bh ch dh rho0'
        constant_expressions = '0.99734 9.802e-6 -2.705e-10 4.391e-13 0.99672 1.18e-5 -2.43e-9 1.22e-12 10970'
        expression = 'if(T<=923, rho0 * (al + T * (bl + T * (cl + dl * T)))^-3,
        rho0 * (ah + T * (bh * T * (ch + dh * T)))^-3)'
        derivative_order = 2
        outputs = exodus
    []
    [rho_liquidmetal]
        type = DerivativeParsedMaterial
        property_name = rho_lm
        coupled_variables = 'T'
        block = fuel
        expression = '(8.256 - 0.001049 * T) * 1000'
        derivative_order = 1
        outputs = exodus
    []
    [k_uo2]
        type = DerivativeParsedMaterial
        property_name = k_uo2
        coupled_variables = 'T'
        block = fuel
        expression = '(0.0375+2.165e-4*T)^-1 + 4.715e9*T^-2 * exp(-16363/T)'
        derivative_order = 2
        outputs = exodus
    []
    [k_liquidmetal]
        type = DerivativeParsedMaterial
        property_name = k_lm
        coupled_variables = 'T'
        block = fuel
        expression = '3.5887 + 0.0373 * T'
        derivative_order = 1
        outputs = exodus
    []
    [k_fuel]
        type = DerivativeParsedMaterial
        property_name = k
        coupled_variables = 'T'
        block = fuel
        constant_names = 'w_uo2'
        constant_expressions = '0.15'
        material_property_names = 'rho_uo2 rho_lm k_uo2 k_lm'
        expression = 'v_uo2 := (w_uo2 / rho_uo2) / (w_uo2 / rho_uo2 + (1 - w_uo2) /   rho_lm);
        f1 := (1 - k_uo2 / k_lm) / (2 + k_uo2 / k_lm);
        k_lm * (1 - 2 * v_uo2 * f1) / (1 + v_uo2 * f1)'
        derivative_order = 2
        outputs = exodus
    []
    [k_pipe]
        type = DerivativeParsedMaterial
        property_name = k
        coupled_variables = 'T'
        block = pipe
        expression = '100 * (0.113 + 2.25e-5 * T + 0.725e-8 * T^2)'
        derivative_order = 2
        outputs = exodus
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
    petsc_options = -snes_ksp_ew
    petsc_options_iname = '-pc_type -pc_factor_mat_solver_package -ksp_gmres_restart'
    petsc_options_value = 'lu superlu_dist 51'
[]

[Postprocessors]
    [T_fuel]
        type = AverageNodalVariableValue
        variable = T
        block = fuel
    []
    [T_fuel_max]
        type = NodalExtremeValue
        variable = T
        block = fuel
        value_type = max
    []
    [T_pipe]
        type = AverageNodalVariableValue
        variable = T
        block = pipe
    []
    [T_pipe_max]
        type = NodalExtremeValue
        variable = T
        block = pipe
        value_type = max
    []
[]

[VectorPostprocessors]
    [fuel_average_T]
        type = SpatialUserObjectVectorPostprocessor
        userobject = fuel_layered_avg_T
    []
    [pipe_average_T]
        type = SpatialUserObjectVectorPostprocessor
        userobject = pipe_layered_avg_T
    []
    [pipe_surface_T]
        type = NodalValueSampler
        variable = T
        boundary = left
        sort_by = y
    []
    [radial_flux]
        type = SideValueSampler
        variable = flux_radial
        boundary = left
        sort_by = y
    []
[]

[Outputs]
    exodus = true
    csv = true
[]

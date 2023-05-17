[Mesh]
    type = GeneratedMesh
    dim = 2
    xmin = 0
    xmax = 4
    nx = 16
    ymin = 0
    ymax = 4
    ny = 16
[]

[Variables]
    [T]
        initial_condition = 250
    []
[]

[Kernels]
    [heat_conduction]
        type = HeatConduction
        variable = T
        diffusion_coefficient = k
        diffusion_coefficient_dT = 0
    []
[]

[Functions]
    [f_top_T]
        type = ParsedFunction
        expression = '300 + 50 * sin(0.4 * t)'
    []
    [f_bot_T]
        type = ParsedFunction
        expression = '150 - 50 * cos(0.25 * t)'
    []
[]

[BCs]
    [sides]
        type = NeumannBC
        variable = T
        value = 0
        boundary = 'left right'
    []
    [top]
        type = FunctionDirichletBC
        variable = T
        function = f_top_T
        boundary = 'top'
    []
    [bottom]
        type = FunctionDirichletBC
        variable = T
        function = f_bot_T
        boundary = 'bottom'
    []
[]

[Materials]
    [k]
        type = GenericConstantMaterial
        prop_names = 'k'
        prop_values = '0.006'
    []
[]

[UserObjects]
    [test_uo]
        type = LinkExternalCode
        command = "./linked_test.py"
        execute_on = TIMESTEP_END
        variable = T
        sort_by = id
        execution_order_group = 1
    []
[]

[Preconditioning]
    [smp]
        type = SMP
        full = true
    []
[]

[Executioner]
    type = Transient
    solve_type = NEWTON
    petsc_options = -snes_ksp_ew
    petsc_options_iname = '-pc_type -pc_factor_mat_solver_package -ksp_gmres_restart'
    petsc_options_value = 'lu superlu_dist 51'
    dt = 1
    end_time = 30
    nl_rel_tol = 1e-6
    nl_abs_tol = 1e-6
    l_abs_tol = 1e-6
    line_search = none
[]

[VectorPostprocessors]
    [temperatures]
        type = NodalValueSampler
        variable = 'T'
        sort_by = id
        execute_on = LINEAR
        execution_order_group = 0
    []
[]

[Outputs]
    exodus = true
    xda = true
    csv = true
[]
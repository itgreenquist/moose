#   This is the first input file designed for the 3/23 Milestone sintering
#   simulation. 250 particles sinter for 4 hours after heating up for 4 hours.
#   The sintering temperature is 1700 C (1973 K).
#   This simulation is used as the initial sintering of all subsequent cases.
#   Those cases will use the results of this simulation as their initial
#   conditions.

[Mesh]
    type = GeneratedMesh
    dim = 3
    xmin = 0
    xmax = 10000
    ymin = 0
    ymax = 10000
    zmin = 0
    zmax = 10000
    nx = 25
    ny = 25
    nz = 25
    uniform_refine = 2
    #parallel_type = DISTRIBUTED
[]
  
[GlobalParams]
    op_num = 28
    var_name_base = gr
    int_width = 300
    file_name = '3d_600_uniform.txt'
    enable_jit = false
[]
  
[Functions]
    [f_T]                           # Function that defines the temperature behavior
        type = PiecewiseLinear
        x = '0 14400 28800'         # time (s)
        y = '300 1973 1973'         # temperature (K)
    []
    [f_A]                           # Arrhenius function values. Change depending on
        type = ParsedFunction       # temperature/dopant. Using values for
        vars = 'T T_tr0 T_tr1'      # Fe-doped. UPDATED
        vals = 'temp 1108.6 1896.4' # temp is the name of a postprocessor that returns the system temperature
        value = 'if(T<T_tr0, 2.751e-5, if(T<T_tr1, 1.957e-18, 3.048e-4))'
    []
    [f_B]                           # UPDATED
        type = ParsedFunction
        vars = 'T T_tr0 T_tr1'
        vals = 'temp 1108.6 1896.4'
        value = 'if(T<T_tr0, 0.26, if(T<T_tr1, 3.15, -2.19))'
    []
[]

[UserObjects]
    [grain_tracker]                 # Reassigns grains to different order parameters to prevent grain mergining
        type = GrainTracker
        compute_halo_maps = true
        halo_level = 2
        execute_on = 'TIMESTEP_END'
        compute_var_to_feature_map = true
        remap_grains = true
        threshold = 0.3
        connecting_threshold = 0.2
        tolerate_failure = true
    []
    [void_tracker]                  # Tracks voids, but does not reassign like GrainTracker.
        type = FeatureFloodCount
        variable = 'phi'
        compute_var_to_feature_map = true
        execute_on = 'INITIAL TIMESTEP_END'
        threshold = 0.4
        connecting_threshold = 0.3
    []
    [arnold]
        type = Terminator
        expression = 'grain_tracker = 1'
        execute_on = TIMESTEP_END
        fail_mode = HARD
        message = "Sintering complete"
    []
[]
  
[Variables]
    [w]
    []
    [phi]
    []
    [PolycrystalVariables]
    []
[]

[Modules]
    [PhaseField]
        [GrandPotential]            # Automatically generates the core grand potential kernels
            switching_function_names = 'hs hv'
            anisotropic = 'true'

            chemical_potentials = 'w'
            susceptibilities = 'chi'
            free_energies_w = 'rhos rhov'
            mobilities = 'chiD'

            kappa_gr = kappa
            gamma_gr = gamma
            free_energies_gr = 'omegas omegav'
            mobility_name_gr = L

            additional_ops = 'phi'
            kappa_op = kappa
            gamma_op = gamma
            gamma_grxop = gamma
            free_energies_op = 'omegas omegav'
            mobility_name_op = Lv
        []
    []
[]

[Kernels]
    [barrier_phi]
        type = ACBarrierFunction
        variable = phi
        v = 'gr0 gr1 gr2 gr3 gr4 gr5 gr6 gr7 gr8 gr9 gr10 gr11 gr12 gr13 gr14 gr15 gr16 gr17 gr18 gr19 gr20 gr21 gr22 gr23 gr24 gr25 gr26 gr27'
        gamma = gamma
        mob_name = Lv
    []
    [kappa_phi]
        type = ACKappaFunction
        variable = phi
        mob_name = Lv
        kappa_name = kappa
    []
[]
  
[AuxVariables]
    [bnds]                          # Views all grains
    []
    [T]                             # Temperature (K)
        order = CONSTANT
        family = MONOMIAL
    []
    [grains]                        # Views grains by number
        order = CONSTANT
        family = MONOMIAL
    []
    [halos]                         # Views halos that GrainTracker generates
        order = CONSTANT
        family = MONOMIAL
    []
    [voids]                         # Views voids tracked by FeatureFloodCount
        order = CONSTANT
        family = MONOMIAL
    []
[]
  
[AuxKernels]
    [aux_bnds]
        type = BndsCalcAux
        variable = bnds
        execute_on = 'INITIAL TIMESTEP_END'
    []
    [aux_T]
        type = FunctionAux
        variable = T
        function = f_T
    []
    [aux_grains]
        type = FeatureFloodCountAux
        variable = grains
        flood_counter = grain_tracker
        field_display = UNIQUE_REGION
    []
    [aux_halos]
        type = FeatureFloodCountAux
        variable = halos
        flood_counter = grain_tracker
        field_display = HALOS
    []
    [aux_voids]
        type = FeatureFloodCountAux
        variable = voids
        flood_counter = void_tracker
        field_display = UNIQUE_REGION
    []
[]

[ICs]
    [phi_IC]
        type = SmoothCircleFromFileIC
        variable = phi
        invalue = 0
        outvalue = 1
    []
    [gr0_IC]
        type = SmoothCircleFromFileIC
        variable = gr0
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.00.txt
    []
    [gr1_IC]
        type = SmoothCircleFromFileIC
        variable = gr1
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.01.txt
    []
    [gr2_IC]
        type = SmoothCircleFromFileIC
        variable = gr2
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.02.txt
    []
    [gr3_IC]
        type = SmoothCircleFromFileIC
        variable = gr3
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.03.txt
    []
    [gr4_IC]
        type = SmoothCircleFromFileIC
        variable = gr4
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.04.txt
    []
    [gr5_IC]
        type = SmoothCircleFromFileIC
        variable = gr5
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.05.txt
    []
    [gr6_IC]
        type = SmoothCircleFromFileIC
        variable = gr6
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.06.txt
    []
    [gr7_IC]
        type = SmoothCircleFromFileIC
        variable = gr7
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.07.txt
    []
    [gr8_IC]
        type = SmoothCircleFromFileIC
        variable = gr8
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.08.txt
    []
    [gr9_IC]
        type = SmoothCircleFromFileIC
        variable = gr9
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.09.txt
    []
    [gr10_IC]
        type = SmoothCircleFromFileIC
        variable = gr10
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.10.txt
    []
    [gr11_IC]
        type = SmoothCircleFromFileIC
        variable = gr11
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.11.txt
    []
    [gr12_IC]
        type = SmoothCircleFromFileIC
        variable = gr12
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.12.txt
    []
    [gr13_IC]
        type = SmoothCircleFromFileIC
        variable = gr13
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.13.txt
    []
    [gr14_IC]
        type = SmoothCircleFromFileIC
        variable = gr14
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.14.txt
    []
    [gr15_IC]
        type = SmoothCircleFromFileIC
        variable = gr15
        invalue = 1
        outvalue = 0
        file_name = 3d_600_uniform.15.txt
    []
    [T_IC]
        type = FunctionIC
        variable = T
        function = f_T
    []
[]

[Materials]
    [k]                             # void energy coefficients used in IED paper
        type = GenericConstantMaterial  # VERIFIED
        prop_names = 'ks kv'
        prop_values = '26.8 26.8'
    []
    [chiD]                          # Diffusivity and mobility tensors
        type = GrandPotentialTensorMaterial
        f_name = chiD
        solid_mobility = L
        void_mobility = Lv
        chi = chi
        surface_energy = 19.7       # VERIFIED
        c = phi
        T = T
        D0 = 8.33e9                 # VERIFIED
        GBmob0 = 1.4759e9           # VERIFIED
        Q = 2.77                    # VERIFIED
        Em = 3.608                  # VERIFIED
        bulkindex = 1
        gbindex = 1e6               # VERIFIED
        surfindex = 1e9             # VERIFIED
    []
    [function_materials]            # Materials transferred from functions
        type = GenericFunctionMaterial
        prop_names = 'A B fT'
        prop_values = 'f_A f_B f_T'
        outputs = nem
    []
    [cs_eq]                         # Equilibrium vacancy concentration. VERIFIED
        type = DerivativeParsedMaterial
        f_name = cs_eq
        derivative_order = 2
        args = 'gr0 gr1 gr2 gr3 gr4 gr5 gr6 gr7 gr8 gr9 gr10 gr11 gr12 gr13 gr14 gr15 gr16 gr17 gr18 gr19 gr20 gr21 gr22 gr23 gr24 gr25 gr26 gr27'
        material_property_names = 'A B fT'
        constant_names = 'Egb kB'
        constant_expressions = '1.5 8.617343e-5'
        function = 'cB := A*exp(B/(kB*fT)); cGB := min(cB * exp(1.5/(kB*fT)), 0.1);
                    bnds := gr0^2  + gr1^2  + gr2^2  + gr3^2  + gr4^2  + gr5^2  + gr6^2  + gr7^2  + gr8^2  + gr9^2 +
                            gr10^2 + gr11^2 + gr12^2 + gr13^2 + gr14^2 + gr15^2 + gr16^2 + gr17^2 + gr18^2 + gr19^2 +
                            gr20^2 + gr21^2 + gr22^2 + gr23^2 + gr24^2 + gr25^2 + gr26^2 + gr27^2;
                    min(max(cB + (cGB - cB) * 4 * (1 - bnds)^2, 0), 0.9)'
        outputs = nem
    []
    [sintering]                     # Switching functions, susceptibilities, vacancy
        type = GrandPotentialSinteringMaterial  # densities, concentrations, potential
        chemical_potential = w      # densities, phase field free energy terms
        void_op = phi
        Temperature = T
        solid_energy_coefficient = ks
        void_energy_coefficient = kv
        atomic_volume = 0.04092     # VERIFIED
        surface_energy = 19.7       # VERIFIED
        grainboundary_energy = 9.86 # VERIFIED
        equilibrium_vacancy_concentration = cs_eq
        surface_switch_value = 0.3  # VERIFIED
        solid_energy_model = PARABOLIC
    []
    [rho]
        type = ParsedMaterial
        f_name = rho
        material_property_names = 'hs rhos hv rhov'
        function = 'hs * rhos + hv * rhov'
        outputs = nem
    []
    [c]                             # Vacancy concentration (visualization only)
        type = ParsedMaterial
        f_name = c
        material_property_names = 'rho'
        constant_names = 'Va'       # atomic volume of material
        constant_expressions = '0.04092'
        function = 'Va*rho'
        outputs = nem
    []
[]

[VectorPostprocessors]
    [grain_vol]
        type = FeatureVolumeVectorPostprocessor
        flood_counter = grain_tracker
        output_centroids = true
    []
    [void_vol]
        type = FeatureVolumeVectorPostprocessor
        flood_counter = void_tracker
    []
[]

[Postprocessors]
    [elapsed]
        type = PerfGraphData
        section_name = 'Root'
        data_type = TOTAL
    []
    [memory]
        type = PerfGraphData
        section_name = 'Root'
        data_type = TOTAL_MEMORY
    []
    [temp]
        type = FunctionValuePostprocessor
        function = f_T
    []
[]

[Preconditioning]
    [SMP]
        type = SMP
        off_diag_column = 'w phi'
        off_diag_row = 'phi w'
    []
[]
  
[Executioner]
    type = Transient
    scheme = bdf2
    solve_type = PJFNK
    petsc_options_iname = '-pc_type -pc_hypre_type -ksp_gmres_restart -pc_hypre_boomeramg_strong_threshold'
    petsc_options_value = 'hypre    boomeramg      31                 0.7'
    l_max_its = 30
    nl_max_its = 20
    l_tol = 1.0e-4
    l_abs_tol = 1e-5
    nl_rel_tol = 1e-7
    nl_abs_tol = 1e-5
    dtmax = 1e4
    dtmin = 1e-2
    end_time = 28800
    automatic_scaling = true
    line_search = none
    abort_on_solve_fail = false
    [TimeStepper]
        type = IterationAdaptiveDT
        dt = 10
        optimal_iterations = 12
        iteration_window = 3
        growth_factor = 1.25
        cutback_factor = 0.512
    []
    [Adaptivity]
        refine_fraction = 0.9
        coarsen_fraction = 0.1
        max_h_level = 2
        interval = 3
        initial_adaptivity = 1
    []
[]
  
[Outputs]
    [nem]
        type = Nemesis
        interval = 12
    []
    csv = true
    [check]
        type = Checkpoint
        num_files = 3
        interval = 3
    []
[]
  

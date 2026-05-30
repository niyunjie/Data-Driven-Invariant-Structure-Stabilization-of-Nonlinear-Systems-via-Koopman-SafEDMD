function sys = make_system(name, cfg)
%MAKE_SYSTEM Dispatch system definitions.

switch lower(char(name))
    case 'equilibrium_unstable'
        sys = system_equilibrium_unstable(cfg);
    case 'equilibrium_stable'
        sys = system_equilibrium_stable(cfg);
    case 'saddle_equilibrium'
        sys = system_saddle_equilibrium(cfg);
    case 'unstable_hopf'
        sys = system_unstable_hopf(cfg);
    case 'unstable_hopf_shear'
        sys = system_unstable_hopf_shear(cfg);
    case 'unstable_hopf_strong'
        sys = system_unstable_hopf_strong(cfg);
    case 'unstable_ellipse'
        sys = system_unstable_ellipse(cfg);
    case 'unstable_ellipse_shear'
        sys = system_unstable_ellipse_shear(cfg);
    case 'van_der_pol'
        sys = system_van_der_pol(cfg);
    case 'van_der_pol_mu2'
        sys = system_van_der_pol_mu2(cfg);
    case 'rayleigh'
        sys = system_rayleigh(cfg);
    case 'stable_limit_cycle'
        sys = system_stable_limit_cycle(cfg);
    case 'forced_duffing'
        sys = system_forced_duffing(cfg);
    case 'forced_duffing_hard'
        sys = system_forced_duffing_hard(cfg);
    case 'forced_pendulum'
        sys = system_forced_pendulum(cfg);
    case 'rossler_upo'
        sys = system_rossler_upo(cfg);
    case 'rossler_upo_c8'
        sys = system_rossler_upo_c8(cfg);
    case 'lorenz_upo'
        sys = system_lorenz_upo(cfg);
    case 'halvorsen_upo'
        sys = system_halvorsen_upo(cfg);
    case 'quasiperiodic_torus'
        sys = system_quasiperiodic_torus(cfg);
    case 'quasiperiodic_torus_weak'
        sys = system_quasiperiodic_torus_weak(cfg);
    case 'torus_challenge'
        sys = system_torus_challenge(cfg);
    case 'slow_manifold_parabola'
        sys = system_slow_manifold_parabola(cfg);
    case 'slow_manifold_sine'
        sys = system_slow_manifold_sine(cfg);
    case 'slow_manifold_3d'
        sys = system_slow_manifold_3d(cfg);
    case 'center_manifold_cubic'
        sys = system_center_manifold_cubic(cfg);
    case 'fold_slow_manifold_challenge'
        sys = system_fold_slow_manifold_challenge(cfg);
    case 'nhim_circle'
        sys = system_nhim_circle(cfg);
    case 'nhim_cylinder'
        sys = system_nhim_cylinder(cfg);
    case 'saddle_boundary'
        sys = system_saddle_boundary(cfg);
    case 'stable_manifold_line'
        sys = system_stable_manifold_line(cfg);
    case 'invariant_plane_3d'
        sys = system_invariant_plane_3d(cfg);
    case 'invariant_sphere'
        sys = system_invariant_sphere(cfg);
    case 'invariant_cylinder_surface'
        sys = system_invariant_cylinder_surface(cfg);
    case 'underactuated_surface_challenge'
        sys = system_underactuated_surface_challenge(cfg);
    case 'invariant_curve_map'
        sys = system_invariant_curve_map(cfg);
    case 'invariant_curve_challenge'
        sys = system_invariant_curve_challenge(cfg);
    otherwise
        error("Unknown system: %s", name);
end
end

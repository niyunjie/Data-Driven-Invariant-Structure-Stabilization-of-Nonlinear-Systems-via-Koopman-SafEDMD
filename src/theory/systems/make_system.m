function sys = make_system(name, cfg)
%MAKE_SYSTEM Dispatch a named invariant-structure chart library.

name = string(name);
sys = struct();
sys.name = name;
sys.label = name;
sys.structures = {};

switch lower(name)
    case "multi_equilibria"
        [sys.label, sys.structures] = make_multi_equilibria_system(cfg);
    case {"shear_limit_cycle", "strong_shear_limit_cycle", ...
            "multi_invariant_circles", "henon_periodic_chart"}
        [sys.label, sys.structures] = make_circle_system(name, cfg);
    case {"torus_t2", "multi_tori"}
        [sys.label, sys.structures] = make_torus_system(name, cfg);
    case {"slow_surface", "folded_slow_surface", "nhim_cylinder", ...
            "basin_boundary_line", "underactuated_surface"}
        [sys.label, sys.structures] = make_surface_system(name, cfg);
    case {"invariant_circle_map", "henon_fixed_point", ...
            "ikeda_fixed_point", "standard_map_circle"}
        [sys.label, sys.structures] = make_map_system(name, cfg);
    case "empirical_cloud_attractor"
        [sys.label, sys.structures] = make_empirical_system(name, cfg);
    case {"lorenz_wing_cycles", "lorenz_wing_strict", "lorenz_upo_surrogate"}
        [sys.label, sys.structures, meta] = make_lorenz_wing_system(cfg, "strict");
        sys = merge_system_meta(sys, meta);
    case {"lorenz_wing_u0", "lorenz_upo_surrogate_u0"}
        [sys.label, sys.structures, meta] = make_lorenz_wing_system(cfg, "u0");
        sys = merge_system_meta(sys, meta);
    case "rossler_upo_surrogate"
        [sys.label, sys.structures] = make_chaotic_upo_system(name, cfg);
    case {"forced_duffing_vibration", "coupled_structure_sloshing_tld"}
        [sys.label, sys.structures] = make_engineering_system(name, cfg);
    otherwise
        error("Unknown system: %s.", name);
end
end

function sys = merge_system_meta(sys, meta)
if nargin < 2 || isempty(meta)
    return;
end
names = fieldnames(meta);
for i = 1:numel(names)
    sys.(names{i}) = meta.(names{i});
end
end

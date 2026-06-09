function [label, structures] = make_engineering_system(name, cfg)
%MAKE_ENGINEERING_SYSTEM Dispatch reduced-order engineering chart libraries.

switch lower(string(name))
    case "forced_duffing_vibration"
        [label, structures] = make_forced_duffing_vibration_system(cfg);
    case "coupled_structure_sloshing_tld"
        [label, structures] = make_structure_sloshing_tld_system(cfg);
    otherwise
        error("Unknown engineering system: %s.", name);
end
end

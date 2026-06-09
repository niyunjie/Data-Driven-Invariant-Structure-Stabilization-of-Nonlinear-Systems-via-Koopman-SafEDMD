function summaries = run_theory(mode)
%RUN_THEORY Unified entry for chart-atlas experiment modes.
%
% Common modes:
%   quick, core, geometry, multichart, maps, chaotic_upo, stress,
%   engineering, complete, supplement, massive

if nargin < 1 || strlength(string(mode)) == 0
    mode = "quick";
end

mode = normalize_mode(mode);
rootDir = fileparts(mfilename("fullpath"));
addpath(genpath(fullfile(rootDir, "src")));
addpath(genpath(fullfile(rootDir, "config")));
addpath(genpath(fullfile(rootDir, "experiments")));

if mode == "supplement"
    summaries = run_supplement_suite();
else
    summaries = run_suite(mode);
end
end

function mode = normalize_mode(mode)
mode = lower(string(mode));
switch mode
    case {"rich"}
        mode = "core";
    case {"map", "discrete_maps"}
        mode = "maps";
    case {"upo", "chaotic", "rossler"}
        mode = "chaotic_upo";
    case {"lorenz", "lorenz_wing", "lorenz_cycles", "lorenz_strict"}
        mode = "lorenz_strict";
    case {"lorenz_u0", "lorenz_extension", "lorenz_extended"}
        mode = "lorenz_u0";
    case {"multi_chart", "charts"}
        mode = "multichart";
    case {"engineering_systems", "engineering_rom", "sloshing_vibration"}
        mode = "engineering";
    case {"all", "full"}
        mode = "complete";
    case {"overnight", "sweep"}
        mode = "massive";
end
end

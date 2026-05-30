function summaries = rich()
%RICH Representative invariant-structure experiment run.

rootDir = fileparts(mfilename("fullpath"));
addpath(genpath(fullfile(rootDir, "src")));
addpath(genpath(fullfile(rootDir, "config")));
addpath(genpath(fullfile(rootDir, "experiments")));
summaries = run_structure_suite("rich");
end

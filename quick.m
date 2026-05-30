function summaries = quick()
%QUICK Fast invariant-structure stability experiment run.

rootDir = fileparts(mfilename("fullpath"));
addpath(genpath(fullfile(rootDir, "src")));
addpath(genpath(fullfile(rootDir, "config")));
addpath(genpath(fullfile(rootDir, "experiments")));
summaries = run_structure_suite("quick");
end

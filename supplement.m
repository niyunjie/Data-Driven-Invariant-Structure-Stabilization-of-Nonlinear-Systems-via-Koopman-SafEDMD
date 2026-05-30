function summaries = supplement()
%SUPPLEMENT Run robustness and ablation studies.

rootDir = fileparts(mfilename("fullpath"));
addpath(genpath(fullfile(rootDir, "src")));
addpath(genpath(fullfile(rootDir, "config")));
addpath(genpath(fullfile(rootDir, "experiments")));
summaries = run_supplement_suite();
end

function summaries = run_structure_suite(mode)
%RUN_STRUCTURE_SUITE Run a configured invariant-structure suite.

if nargin < 1
    mode = "quick";
end

rootDir = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(rootDir, "src")));
addpath(genpath(fullfile(rootDir, "config")));
addpath(genpath(fullfile(rootDir, "experiments")));

cfg = default_config(mode, rootDir);
ensure_dir(cfg.outputDir);
ensure_dir(cfg.figureDir);
ensure_dir(cfg.tableDir);
rng(cfg.seed);

summaryCells = cell(numel(cfg.systemNames), 1);
for i = 1:numel(cfg.systemNames)
    name = cfg.systemNames{i};
    fprintf("\n=== [%d/%d] %s ===\n", i, numel(cfg.systemNames), name);
    result = run_single_structure_experiment(name, cfg);
    summaryCells{i} = result.summary;
    save(fullfile(cfg.resultDir, [name '_result.mat']), "result");
end

summaries = [summaryCells{:}]';
summaryTable = struct2table(summaries);
writetable(summaryTable, fullfile(cfg.outputDir, "results_summary.csv"));
writetable(summaryTable, fullfile(cfg.tableDir, "results_summary.csv"));
plot_suite_summary(summaryTable, cfg);

disp(summaryTable);
fprintf("\nSaved summary to %s\n", fullfile(cfg.outputDir, "results_summary.csv"));
end

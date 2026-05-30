function summaries = run_supplement_suite()
%RUN_SUPPLEMENT_SUITE Robustness, saturation, and dictionary studies.

rootDir = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(rootDir, "src")));
addpath(genpath(fullfile(rootDir, "config")));
addpath(genpath(fullfile(rootDir, "experiments")));

cfg = default_config("supplement", rootDir);
ensure_dir(cfg.outputDir);
ensure_dir(cfg.figureDir);
ensure_dir(cfg.tableDir);
rng(cfg.seed);

baseResults = cell(numel(cfg.systemNames), 1);
summaryCells = cell(numel(cfg.systemNames), 1);
for i = 1:numel(cfg.systemNames)
    name = cfg.systemNames{i};
    fprintf("\n=== supplement base [%d/%d] %s ===\n", i, numel(cfg.systemNames), name);
    baseResults{i} = run_single_structure_experiment(name, cfg);
    summaryCells{i} = baseResults{i}.summary;
    result = baseResults{i}; %#ok<NASGU>
    save(fullfile(cfg.resultDir, [name '_supplement_base_result.mat']), "result");
end

summaries = [summaryCells{:}]';
summaryTable = struct2table(summaries);
writetable(summaryTable, fullfile(cfg.outputDir, "supplement_base_summary.csv"));
writetable(summaryTable, fullfile(cfg.tableDir, "supplement_base_summary.csv"));
plot_suite_summary(summaryTable, cfg);

dictTable = run_dictionary_ablation(baseResults, cfg);
saturationTable = run_saturation_scan(baseResults, cfg);
feedbackNoiseTable = run_feedback_noise_scan(baseResults, cfg);
dataTable = run_data_sensitivity(cfg);
trainingNoiseTable = run_training_noise_scan(cfg);

save(fullfile(cfg.resultDir, "supplement_tables.mat"), "summaryTable", "dictTable", ...
    "saturationTable", "feedbackNoiseTable", "dataTable", "trainingNoiseTable");
fprintf("\nSaved supplement tables to %s\n", cfg.outputDir);
end

function tbl = run_dictionary_ablation(baseResults, cfg)
rows = {};
for i = 1:numel(baseResults)
    result = baseResults{i};
    for j = 1:numel(result.candidateResults)
        c = result.candidateResults{j};
        rows(end+1, :) = {string(result.system.name), string(c.candidate.label), ...
            c.validation.zetaRmse, c.selection.successRate, c.theory.rhoAK, ...
            c.theory.smallGainMargin, c.theory.commonP && c.theory.smallGainMargin > 0}; %#ok<AGROW>
    end
    plot_dictionary_ablation(result, cfg);
end
tbl = cell2table(rows, "VariableNames", ...
    ["system", "dictionary", "validationRmse", "screenSuccess", "rhoAK", "smallGainMargin", "theoryPass"]);
writetable(tbl, fullfile(cfg.tableDir, "dictionary_ablation.csv"));
end

function tbl = run_saturation_scan(baseResults, cfg)
rows = {};
for i = 1:numel(baseResults)
    result = baseResults{i};
    sys = result.system;
    dict = result.selected.dict;
    K = result.selected.selected.K;
    for vClip = cfg.supplementVClips
        cfgEval = cfg;
        cfgEval.vClip = vClip;
        eval = evaluate_structure_controller(sys, dict, K, cfgEval, cfg.supplementScanTrials, sys.testRadius);
        sat = mean(abs(eval.controls(:)) >= 0.98 * vClip, "omitnan");
        rows(end+1, :) = {string(sys.name), vClip, eval.successRate, eval.medianFinal, sat}; %#ok<AGROW>
    end
end
tbl = cell2table(rows, "VariableNames", ...
    ["system", "vClip", "closedSuccess", "closedMedianFinal", "saturationRate"]);
writetable(tbl, fullfile(cfg.tableDir, "control_saturation.csv"));
plot_scan_table(tbl, cfg, "vClip", "closedSuccess", "control_saturation_closedSuccess.png", "Control saturation success");
plot_scan_table(tbl, cfg, "vClip", "closedMedianFinal", "control_saturation_closedMedianFinal.png", "Control saturation final error");
plot_scan_table(tbl, cfg, "vClip", "saturationRate", "control_saturation_saturationRate.png", "Control saturation rate");
end

function tbl = run_feedback_noise_scan(baseResults, cfg)
rows = {};
for i = 1:numel(baseResults)
    result = baseResults{i};
    sys = result.system;
    dict = result.selected.dict;
    K = result.selected.selected.K;
    for sigma = cfg.supplementFeedbackNoise
        cfgEval = cfg;
        cfgEval.feedbackNoiseStd = sigma;
        eval = evaluate_structure_controller(sys, dict, K, cfgEval, cfg.supplementScanTrials, sys.testRadius);
        sat = mean(abs(eval.controls(:)) >= 0.98 * cfgEval.vClip, "omitnan");
        rows(end+1, :) = {string(sys.name), sigma, eval.successRate, eval.medianFinal, sat}; %#ok<AGROW>
    end
end
tbl = cell2table(rows, "VariableNames", ...
    ["system", "noiseStd", "closedSuccess", "closedMedianFinal", "saturationRate"]);
writetable(tbl, fullfile(cfg.tableDir, "feedback_measurement_noise.csv"));
plot_scan_table(tbl, cfg, "noiseStd", "closedSuccess", "feedback_noise_closedSuccess.png", "Feedback noise success");
plot_scan_table(tbl, cfg, "noiseStd", "closedMedianFinal", "feedback_noise_closedMedianFinal.png", "Feedback noise final error");
end

function tbl = run_data_sensitivity(cfg)
rows = {};
for i = 1:numel(cfg.systemNames)
    for nTrain = cfg.supplementDataCounts
        cfgRun = compact_supplement_cfg(cfg);
        cfgRun.forceNTrainPerControl = nTrain;
        result = run_single_structure_experiment(cfg.systemNames{i}, cfgRun);
        s = result.summary;
        rows(end+1, :) = {s.system, nTrain, s.validationRmse, s.closedSuccess, ...
            s.rhoAK, s.smallGainMargin, s.theoryPass}; %#ok<AGROW>
    end
end
tbl = cell2table(rows, "VariableNames", ...
    ["system", "nTrainPerControl", "validationRmse", "closedSuccess", "rhoAK", "smallGainMargin", "theoryPass"]);
writetable(tbl, fullfile(cfg.tableDir, "data_sensitivity.csv"));
plot_scan_table(tbl, cfg, "nTrainPerControl", "closedSuccess", "data_sensitivity_closedSuccess.png", "Data sensitivity success");
plot_scan_table(tbl, cfg, "nTrainPerControl", "validationRmse", "data_sensitivity_validationRmse.png", "Data sensitivity RMSE");
plot_scan_table(tbl, cfg, "nTrainPerControl", "smallGainMargin", "data_sensitivity_smallGainMargin.png", "Data sensitivity margin");
end

function tbl = run_training_noise_scan(cfg)
rows = {};
for i = 1:numel(cfg.systemNames)
    for sigma = cfg.supplementTrainingNoise
        cfgRun = compact_supplement_cfg(cfg);
        cfgRun.trainingNoiseStd = sigma;
        result = run_single_structure_experiment(cfg.systemNames{i}, cfgRun);
        s = result.summary;
        rows(end+1, :) = {s.system, sigma, s.validationRmse, s.closedSuccess, ...
            s.rhoAK, s.smallGainMargin, s.theoryPass}; %#ok<AGROW>
    end
end
tbl = cell2table(rows, "VariableNames", ...
    ["system", "noiseStd", "validationRmse", "closedSuccess", "rhoAK", "smallGainMargin", "theoryPass"]);
writetable(tbl, fullfile(cfg.tableDir, "training_noise.csv"));
plot_scan_table(tbl, cfg, "noiseStd", "closedSuccess", "training_noise_closedSuccess.png", "Training noise success");
plot_scan_table(tbl, cfg, "noiseStd", "validationRmse", "training_noise_validationRmse.png", "Training noise RMSE");
plot_scan_table(tbl, cfg, "noiseStd", "smallGainMargin", "training_noise_smallGainMargin.png", "Training noise margin");
end

function cfgRun = compact_supplement_cfg(cfg)
cfgRun = cfg;
cfgRun.skipPlots = true;
cfgRun.richDictionaries = false;
cfgRun.forceNVal = 80;
cfgRun.forceNTrials = 22;
cfgRun.forceNSteps = 12;
cfgRun.nSelectTrials = 7;
cfgRun.nTheorySamples = 48;
cfgRun.nRadiusTrials = 8;
cfgRun.plotExampleCount = 1;
end

function plot_dictionary_ablation(result, cfg)
n = numel(result.candidateResults);
labels = strings(1, n);
rmse = nan(1, n);
succ = nan(1, n);
rho = nan(1, n);
margin = nan(1, n);
for i = 1:n
    c = result.candidateResults{i};
    labels(i) = string(c.candidate.label);
    rmse(i) = c.validation.zetaRmse;
    succ(i) = c.selection.successRate;
    rho(i) = c.theory.rhoAK;
    margin(i) = c.theory.smallGainMargin;
end
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1100 720]);
tiledlayout(3, 1, "Padding", "compact", "TileSpacing", "compact");
nexttile; bar(rmse, "FaceColor", cfg.colors.structure); grid on; ylabel("RMSE");
set(gca, "XTick", 1:n, "XTickLabel", labels); xtickangle(25);
nexttile; bar(succ, "FaceColor", cfg.colors.closed); ylim([0 1.05]); grid on; ylabel("success");
set(gca, "XTick", 1:n, "XTickLabel", labels); xtickangle(25);
nexttile; yyaxis left; plot(1:n, rho, "o-", "LineWidth", 1.4); ylabel("rho(A_K)");
yyaxis right; bar(margin, 0.35); ylabel("margin"); grid on;
set(gca, "XTick", 1:n, "XTickLabel", labels); xtickangle(25);
title("Dictionary ablation: " + string(result.system.name), "Interpreter", "none");
save_supplement_png(fig, cfg, "dictionary_ablation_" + string(result.system.name) + ".png");
end

function plot_scan_table(tbl, cfg, xName, yName, fileName, titleText)
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1150 620]);
systems = unique(tbl.system, "stable");
hold on;
for i = 1:numel(systems)
    rows = tbl(tbl.system == systems(i), :);
    plot(rows.(xName), rows.(yName), "o-", "LineWidth", 1.5, "DisplayName", systems(i));
end
grid on;
xlabel(xName, "Interpreter", "none");
ylabel(yName, "Interpreter", "none");
title(titleText);
legend("Location", "best", "Interpreter", "none");
if contains(lower(yName), "final") || contains(lower(yName), "rmse")
    set(gca, "YScale", "log");
end
save_supplement_png(fig, cfg, fileName);
end

function save_supplement_png(fig, cfg, fileName)
outDir = fullfile(cfg.figureDir, "supplement");
ensure_dir(outDir);
outPath = fullfile(outDir, fileName);
try
    exportgraphics(fig, char(outPath), 'Resolution', cfg.plotDpi);
catch
    print(fig, char(outPath), '-dpng', ['-r' num2str(cfg.plotDpi)]);
end
close(fig);
end

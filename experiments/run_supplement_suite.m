function summaries = run_supplement_suite()
%RUN_THEORY_SUPPLEMENT_SUITE Chart-atlas ablation and robustness tables.

rootDir = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(rootDir, "src")));
addpath(genpath(fullfile(rootDir, "config")));
addpath(genpath(fullfile(rootDir, "experiments")));

cfg = theory_config("supplement", rootDir);
ensure_dir(cfg.outputDir);
ensure_dir(cfg.figureDir);
ensure_dir(cfg.tableDir);
rng(cfg.seed);

baseResults = {};
summaryCells = {};
idx = 0;
for s = 1:numel(cfg.systemNames)
    sys = make_system(cfg.systemNames{s}, cfg);
    for j = 1:numel(sys.structures)
        idx = idx + 1;
        fprintf("\n=== supplement base [%d] %s/%s ===\n", idx, sys.name, sys.structures{j}.id);
        result = run_chart_experiment(sys, sys.structures{j}, cfg);
        result.summary.seed = cfg.seed;
        baseResults{idx, 1} = result; %#ok<AGROW>
        summaryCells{idx, 1} = result.summary; %#ok<AGROW>
        save(fullfile(cfg.resultDir, char(sys.name + "_" + sys.structures{j}.id + "_supplement_base_result.mat")), "result");
    end
end

summaries = [summaryCells{:}]';
summaryTable = struct2table(summaries);
writetable(summaryTable, fullfile(cfg.tableDir, "supplement_base_summary.csv"));
writetable(summaryTable, fullfile(cfg.outputDir, "supplement_base_summary.csv"));
write_rankings(summaryTable, cfg);
plot_suite_summary(summaryTable, cfg);

dictTable = dictionary_ablation(cfg);
thetaTable = theta_density_scan(cfg);
dataTable = data_count_scan(cfg);
clipTable = input_clip_scan(baseResults, cfg);
radiusTable = radius_scan(baseResults, cfg);
feedbackNoiseTable = feedback_noise_scan(baseResults, cfg);
processDisturbanceTable = process_disturbance_scan(baseResults, cfg);
trainingNoiseTable = training_noise_scan(cfg);

save(fullfile(cfg.resultDir, "supplement_tables.mat"), "summaryTable", ...
    "dictTable", "thetaTable", "dataTable", "clipTable", "radiusTable", ...
    "feedbackNoiseTable", "processDisturbanceTable", "trainingNoiseTable");
fprintf("\nSaved supplement tables to %s\n", cfg.tableDir);
end

function tbl = dictionary_ablation(cfg)
rows = {};
names = supplement_ablation_names(cfg);
for s = 1:numel(names)
    for degree = cfg.theorySupplementDictionaryDegrees
        cfgRun = compact_cfg(cfg);
        cfgRun.theoryDictionaryDegree = degree;
        result = first_structure_result(names{s}, cfgRun);
        rows(end+1, :) = row_from_result(result, "dictionaryDegree", degree); %#ok<AGROW>
    end
end
tbl = write_rows(rows, "dictionary_ablation.csv", cfg);
plot_scan(tbl, cfg, "scanValue", "closedSuccessRate", "dictionary_success.png", "Dictionary degree success");
plot_scan(tbl, cfg, "scanValue", "bestMargin", "dictionary_margin.png", "Dictionary degree margin");
end

function tbl = theta_density_scan(cfg)
rows = {};
names = supplement_ablation_names(cfg);
for s = 1:numel(names)
    for scale = cfg.theorySupplementThetaScales
        cfgRun = compact_cfg(cfg);
        cfgRun = scale_theta_grid(cfgRun, scale);
        result = first_structure_result(names{s}, cfgRun);
        rows(end+1, :) = row_from_result(result, "thetaGridScale", scale); %#ok<AGROW>
    end
end
tbl = write_rows(rows, "chart_theta_density.csv", cfg);
plot_scan(tbl, cfg, "scanValue", "validationRmse", "theta_density_rmse.png", "Theta density validation RMSE");
plot_scan(tbl, cfg, "scanValue", "bestMargin", "theta_density_margin.png", "Theta density margin");
end

function tbl = data_count_scan(cfg)
rows = {};
names = supplement_ablation_names(cfg);
for s = 1:numel(names)
    for nTrain = cfg.theorySupplementTrainCounts
        cfgRun = compact_cfg(cfg);
        cfgRun.zetaTrainPerThetaControl = nTrain;
        result = first_structure_result(names{s}, cfgRun);
        rows(end+1, :) = row_from_result(result, "nTrainPerThetaControl", nTrain); %#ok<AGROW>
    end
end
tbl = write_rows(rows, "data_sensitivity.csv", cfg);
plot_scan(tbl, cfg, "scanValue", "validationRmse", "data_rmse.png", "Training sample validation RMSE");
plot_scan(tbl, cfg, "scanValue", "closedSuccessRate", "data_success.png", "Training sample success");
end

function tbl = input_clip_scan(baseResults, cfg)
rows = {};
for i = 1:numel(baseResults)
    result = baseResults{i};
    for clip = cfg.theorySupplementInputClips
        cfgEval = cfg;
        cfgEval.skipPlots = true;
        controller = result.controller;
        controller.inputClip = clip * result.structure.inputScale;
        closed = simulate_ensemble(result.structure, result.dict, controller, cfgEval, true);
        sat = mean(abs(closed.inputs(:)) >= 0.98 * controller.inputClip, "omitnan");
        rows(end+1, :) = {result.sys.name, result.structure.id, "inputClip", clip, ...
            result.certificate.status, result.model.validation.zetaRmse, result.certificate.bestMargin, ...
            closed.successRate, closed.finalMedian, sat}; %#ok<AGROW>
    end
end
tbl = write_rows(rows, "input_clip.csv", cfg);
plot_scan(tbl, cfg, "scanValue", "closedSuccessRate", "clip_success.png", "Input clip success");
plot_scan(tbl, cfg, "scanValue", "saturationRate", "clip_saturation.png", "Input saturation rate");
end

function tbl = radius_scan(baseResults, cfg)
rows = {};
for i = 1:numel(baseResults)
    result = baseResults{i};
    for scale = cfg.theorySupplementRadiusScales
        cfgEval = cfg;
        cfgEval.skipPlots = true;
        cfgEval.theoryInitialRadius = scale * result.structure.testRadius;
        closed = simulate_ensemble(result.structure, result.dict, result.controller, cfgEval, true);
        sat = mean(abs(closed.inputs(:)) >= 0.98 * result.controller.inputClip, "omitnan");
        rows(end+1, :) = {result.sys.name, result.structure.id, "initialRadiusScale", scale, ...
            result.certificate.status, result.model.validation.zetaRmse, result.certificate.bestMargin, ...
            closed.successRate, closed.finalMedian, sat}; %#ok<AGROW>
    end
end
tbl = write_rows(rows, "radius_scan.csv", cfg);
plot_scan(tbl, cfg, "scanValue", "closedSuccessRate", "radius_success.png", "Initial radius success");
plot_scan(tbl, cfg, "scanValue", "closedFinalMedian", "radius_final.png", "Initial radius final error");
end

function tbl = feedback_noise_scan(baseResults, cfg)
rows = {};
for i = 1:numel(baseResults)
    result = baseResults{i};
    for sigma = cfg.theorySupplementFeedbackNoise
        cfgEval = cfg;
        cfgEval.skipPlots = true;
        cfgEval.theoryFeedbackNoiseStd = sigma;
        closed = simulate_ensemble(result.structure, result.dict, result.controller, cfgEval, true);
        sat = mean(abs(closed.inputs(:)) >= 0.98 * result.controller.inputClip, "omitnan");
        rows(end+1, :) = {result.sys.name, result.structure.id, "feedbackNoiseStd", sigma, ...
            result.certificate.status, result.model.validation.zetaRmse, result.certificate.bestMargin, ...
            closed.successRate, closed.finalMedian, sat}; %#ok<AGROW>
    end
end
tbl = write_rows(rows, "chart_feedback_noise.csv", cfg);
plot_scan(tbl, cfg, "scanValue", "closedSuccessRate", "feedback_noise_success.png", "Feedback noise success");
plot_scan(tbl, cfg, "scanValue", "closedFinalMedian", "feedback_noise_final.png", "Feedback noise final error");
end

function tbl = process_disturbance_scan(baseResults, cfg)
rows = {};
for i = 1:numel(baseResults)
    result = baseResults{i};
    for sigma = cfg.theorySupplementProcessDisturbance
        cfgEval = cfg;
        cfgEval.skipPlots = true;
        cfgEval.theoryProcessDisturbanceStd = sigma;
        closed = simulate_ensemble(result.structure, result.dict, result.controller, cfgEval, true);
        sat = mean(abs(closed.inputs(:)) >= 0.98 * result.controller.inputClip, "omitnan");
        rows(end+1, :) = {result.sys.name, result.structure.id, "processDisturbanceStd", sigma, ...
            result.certificate.status, result.model.validation.zetaRmse, result.certificate.bestMargin, ...
            closed.successRate, closed.finalMedian, sat}; %#ok<AGROW>
    end
end
tbl = write_rows(rows, "chart_process_disturbance.csv", cfg);
plot_scan(tbl, cfg, "scanValue", "closedSuccessRate", "process_disturbance_success.png", "Process disturbance success");
plot_scan(tbl, cfg, "scanValue", "closedFinalMedian", "process_disturbance_final.png", "Process disturbance final error");
end

function tbl = training_noise_scan(cfg)
rows = {};
noiseLevels = [0, 0.01, 0.03, 0.06];
names = supplement_ablation_names(cfg);
for s = 1:numel(names)
    for sigma = noiseLevels
        cfgRun = compact_cfg(cfg);
        cfgRun.theoryTrainingNoiseStd = sigma;
        result = first_structure_result(names{s}, cfgRun);
        rows(end+1, :) = row_from_result(result, "trainingNoiseStd", sigma); %#ok<AGROW>
    end
end
tbl = write_rows(rows, "chart_training_noise.csv", cfg);
plot_scan(tbl, cfg, "scanValue", "validationRmse", "training_noise_rmse.png", "Training noise validation RMSE");
plot_scan(tbl, cfg, "scanValue", "closedSuccessRate", "training_noise_success.png", "Training noise success");
end

function names = supplement_ablation_names(cfg)
if isfield(cfg, "theorySupplementAblationSystemNames") && ~isempty(cfg.theorySupplementAblationSystemNames)
    names = cfg.theorySupplementAblationSystemNames;
else
    names = cfg.systemNames;
end
end

function result = first_structure_result(systemName, cfg)
sys = make_system(systemName, cfg);
result = run_chart_experiment(sys, sys.structures{1}, cfg);
end

function row = row_from_result(result, scanName, scanValue)
row = {result.sys.name, result.structure.id, scanName, scanValue, ...
    result.certificate.status, result.model.validation.zetaRmse, result.certificate.bestMargin, ...
    result.closedLoop.successRate, result.closedLoop.finalMedian, NaN};
end

function tbl = write_rows(rows, fileName, cfg)
tbl = cell2table(rows, "VariableNames", ["system", "structure", "scanName", "scanValue", ...
    "certificateStatus", "validationRmse", "bestMargin", "closedSuccessRate", ...
    "closedFinalMedian", "saturationRate"]);
writetable(tbl, fullfile(cfg.tableDir, fileName));
end

function cfgRun = compact_cfg(cfg)
cfgRun = cfg;
cfgRun.skipPlots = true;
cfgRun.thetaGridSize.circle = max(8, round(cfg.thetaGridSize.circle * 0.65));
cfgRun.thetaGridSize.torus = max([5, 5], round(cfg.thetaGridSize.torus * 0.65));
cfgRun.thetaGridSize.box = max([5, 5], round(cfg.thetaGridSize.box * 0.65));
cfgRun.thetaGridSize.interval = max(8, round(cfg.thetaGridSize.interval * 0.65));
cfgRun.zetaTrainPerThetaControl = max(8, round(cfg.zetaTrainPerThetaControl * 0.55));
cfgRun.zetaValPerTheta = max(5, round(cfg.zetaValPerTheta * 0.5));
cfgRun.thetaCertificateSamples = max(36, round(cfg.thetaCertificateSamples * 0.4));
cfgRun.thetaSimulationTrials = 22;
cfgRun.thetaSimulationSteps = 16;
cfgRun.thetaResidualSamples = max(40, round(cfg.thetaResidualSamples * 0.35));
cfgRun.orbitChartSamples = max(220, round(cfg.orbitChartSamples * 0.55));
end

function cfgRun = scale_theta_grid(cfgRun, scale)
cfgRun.thetaGridSize.circle = max(5, round(cfgRun.thetaGridSize.circle * scale));
cfgRun.thetaGridSize.torus = max([4, 4], round(cfgRun.thetaGridSize.torus * scale));
cfgRun.thetaGridSize.box = max([4, 4], round(cfgRun.thetaGridSize.box * scale));
cfgRun.thetaGridSize.interval = max(5, round(cfgRun.thetaGridSize.interval * scale));
end

function plot_scan(tbl, cfg, xName, yName, fileName, titleText)
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1150 620]);
groups = unique(string(tbl.system) + "/" + string(tbl.structure), "stable");
hold on;
for i = 1:numel(groups)
    parts = split(groups(i), "/");
    rows = tbl(tbl.system == parts(1) & tbl.structure == parts(2), :);
    plot(rows.(xName), rows.(yName), "o-", "LineWidth", 1.4, "DisplayName", groups(i));
end
grid on;
xlabel(xName, "Interpreter", "none");
ylabel(yName, "Interpreter", "none");
title(titleText);
legend("Location", "best", "Interpreter", "none");
if contains(lower(yName), "final") || contains(lower(yName), "rmse")
    set(gca, "YScale", "log");
end
outDir = fullfile(cfg.figureDir, "supplement", scan_subdir(fileName));
ensure_dir(outDir);
try
    exportgraphics(fig, char(fullfile(outDir, fileName)), "Resolution", cfg.theoryPlotDpi);
catch
    print(fig, char(fullfile(outDir, fileName)), "-dpng", ["-r" num2str(cfg.theoryPlotDpi)]);
end
close(fig);
end

function subdir = scan_subdir(fileName)
name = lower(string(fileName));
if contains(name, "dictionary")
    subdir = "dictionary";
elseif contains(name, "theta")
    subdir = "theta_density";
elseif contains(name, "data")
    subdir = "data_sensitivity";
elseif contains(name, "clip")
    subdir = "input_clip";
elseif contains(name, "radius")
    subdir = "radius";
elseif contains(name, "feedback")
    subdir = "feedback_noise";
elseif contains(name, "process")
    subdir = "process_disturbance";
elseif contains(name, "training")
    subdir = "training_noise";
else
    subdir = "misc";
end
end

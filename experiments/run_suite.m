function summaries = run_suite(mode)
%RUN_THEORY_SUITE Run chart-atlas invariant-structure experiments.

if nargin < 1
    mode = "quick";
end

rootDir = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(rootDir, "src")));
addpath(genpath(fullfile(rootDir, "config")));
addpath(genpath(fullfile(rootDir, "experiments")));

cfg = theory_config(mode, rootDir);
ensure_dir(cfg.outputDir);
ensure_dir(cfg.figureDir);
ensure_dir(cfg.tableDir);
rng(cfg.seed);
if isfield(cfg, "massiveSeeds")
    seeds = cfg.massiveSeeds;
else
    seeds = cfg.seed;
end

summaryCells = {};
idx = 0;
for seedIdx = 1:numel(seeds)
    cfg.seed = seeds(seedIdx);
    rng(cfg.seed);
    for s = 1:numel(cfg.systemNames)
        systemName = cfg.systemNames{s};
        fprintf("\n=== chart seed %d [%d/%d] %s ===\n", cfg.seed, s, numel(cfg.systemNames), systemName);
        sys = make_system(systemName, cfg);
        if isfield(sys, "selectionMode") && strcmpi(string(sys.selectionMode), "best_by_margin")
            selectedResults = run_margin_selected_system(sys, cfg);
            for r = 1:numel(selectedResults)
                idx = idx + 1;
                result = selectedResults{r};
                result.summary.seed = cfg.seed;
                summaryCells{idx, 1} = result.summary; %#ok<AGROW>
                if numel(seeds) > 1
                    resultName = char(sys.name + "_" + result.structure.id + "_seed" + string(cfg.seed) + "_result.mat");
                else
                    resultName = char(sys.name + "_" + result.structure.id + "_result.mat");
                end
                save(fullfile(cfg.resultDir, resultName), "result");
            end
            continue;
        end
        for j = 1:numel(sys.structures)
            idx = idx + 1;
            S = sys.structures{j};
            fprintf("  -> chart [%d/%d] %s\n", j, numel(sys.structures), S.name);
            result = run_chart_experiment(sys, S, cfg);
            result.summary.seed = cfg.seed;
            summaryCells{idx, 1} = result.summary; %#ok<AGROW>
            if numel(seeds) > 1
                resultName = char(sys.name + "_" + S.id + "_seed" + string(cfg.seed) + "_result.mat");
            else
                resultName = char(sys.name + "_" + S.id + "_result.mat");
            end
            save(fullfile(cfg.resultDir, resultName), "result");
        end
    end
end

summaries = [summaryCells{:}]';
summaryTable = struct2table(summaries);
writetable(summaryTable, fullfile(cfg.outputDir, "results_summary.csv"));
writetable(summaryTable, fullfile(cfg.tableDir, "results_summary.csv"));
write_rankings(summaryTable, cfg);
plot_suite_summary(summaryTable, cfg);

disp(summaryTable);
fprintf("\nSaved summary to %s\n", fullfile(cfg.outputDir, "results_summary.csv"));
end

function selectedResults = run_margin_selected_system(sys, cfg)
ensure_dir(cfg.outputDir);
ensure_dir(cfg.figureDir);
ensure_dir(cfg.tableDir);
ensure_dir(cfg.resultDir);
cfgNoPlot = cfg;
cfgNoPlot.skipPlots = true;
candidateResults = cell(numel(sys.structures), 1);
candidateSummaries = cell(numel(sys.structures), 1);
for j = 1:numel(sys.structures)
    S = sys.structures{j};
    fprintf("  -> candidate [%d/%d] %s\n", j, numel(sys.structures), S.name);
    result = run_chart_experiment(sys, S, cfgNoPlot);
    result.summary.seed = cfg.seed;
    candidateResults{j} = result;
    candidateSummaries{j} = result.summary;
end

candidateTable = struct2table([candidateSummaries{:}]');
writetable(candidateTable, fullfile(cfg.tableDir, char(sys.name + "_candidate_summary.csv")));
writetable(candidateTable, fullfile(cfg.outputDir, char(sys.name + "_candidate_summary.csv")));

groups = strings(numel(candidateResults), 1);
for j = 1:numel(candidateResults)
    S = candidateResults{j}.structure;
    if isfield(S, "selectionGroup")
        groups(j) = string(S.selectionGroup);
    else
        groups(j) = string(S.id);
    end
end
uniqueGroups = unique(groups, "stable");
selectedResults = cell(numel(uniqueGroups), 1);
for g = 1:numel(uniqueGroups)
    idx = find(groups == uniqueGroups(g));
    bestLocal = idx(1);
    bestScore = -Inf;
    for kk = 1:numel(idx)
        score = margin_selection_score(candidateResults{idx(kk)}.summary);
        if score > bestScore
            bestScore = score;
            bestLocal = idx(kk);
        end
    end
    selectedResults{g} = candidateResults{bestLocal};
    selectedResults{g}.structure.selectedByMargin = true;
    selectedResults{g}.structure.selectionScore = bestScore;
    selectedResults{g}.summary.selectionScore = bestScore;
    fprintf("  -> selected %s: %s (score %.6g)\n", ...
        uniqueGroups(g), selectedResults{g}.structure.name, bestScore);
end

selectedOrbits = cell(1, numel(selectedResults));
for i = 1:numel(selectedResults)
    selectedOrbits{i} = selectedResults{i}.structure.orbit;
end
for i = 1:numel(selectedResults)
    selectedResults{i}.structure.lorenz.allOrbits = selectedOrbits;
    if ~cfg.skipPlots
        plot_result(selectedResults{i}, cfg);
    end
end
end

function score = margin_selection_score(summary)
margin = summary.sampleBestMargin;
if ~isfinite(margin)
    margin = summary.bestMargin;
end
if ~isfinite(margin)
    margin = -Inf;
end

openSuccess = finite_or(summary.openSuccessRate, 0);
closedSuccess = finite_or(summary.closedSuccessRate, 0);
openFinal = finite_or(summary.openFinalMedian, NaN);
closedFinal = finite_or(summary.closedFinalMedian, NaN);
if isfinite(openFinal) && isfinite(closedFinal)
    finalGain = max(0, openFinal - closedFinal);
else
    finalGain = 0;
end
closedDecay = finite_or(summary.closedDecayRatio, 1);
controlEnergy = finite_or(summary.controlEnergyMedian, 0);
nominalRms = finite_or(summary.nominalControlRms, 0);

successGain = closedSuccess - openSuccess;
decayBonus = max(0, 1 - closedDecay);
if isfield(summary, "lorenzVariant") && strcmpi(string(summary.lorenzVariant), "u0_extension")
    score = margin ...
        + 100.0 * successGain ...
        + 20.0 * closedSuccess ...
        + 25.0 * finalGain ...
        + 8.0 * decayBonus ...
        - 1.0e-4 * controlEnergy ...
        - 1.0e-5 * nominalRms;
else
    score = margin ...
        + 10.0 * successGain ...
        + 2.0 * closedSuccess ...
        + 4.0 * finalGain ...
        + 1.5 * decayBonus ...
        - 1.0e-4 * controlEnergy ...
        - 1.0e-5 * nominalRms;
end
end

function y = finite_or(x, fallback)
if isfinite(x)
    y = x;
else
    y = fallback;
end
end

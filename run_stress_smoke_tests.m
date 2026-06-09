function report = run_stress_smoke_tests()
%RUN_STRESS_SMOKE_TESTS Compact checks for stress and non-smooth channels.

rootDir = fileparts(mfilename("fullpath"));
addpath(genpath(fullfile(rootDir, "src")));
addpath(genpath(fullfile(rootDir, "config")));
addpath(genpath(fullfile(rootDir, "experiments")));

cfg = theory_config("stress", rootDir);
cfg.skipPlots = true;
cfg.thetaGridSize.circle = 8;
cfg.thetaGridSize.box = [4, 4];
cfg.thetaGridSize.torus = [4, 4];
cfg.thetaGridSize.interval = 7;
cfg.zetaTrainPerThetaControl = 5;
cfg.zetaValPerTheta = 3;
cfg.thetaCertificateSamples = 18;
cfg.thetaSimulationTrials = 5;
cfg.thetaSimulationSteps = 5;
cfg.thetaResidualSamples = 18;
cfg.orbitChartSamples = 160;
cfg.theoryEmpiricalGridMax = 24;

rows = {};
for s = 1:numel(cfg.systemNames)
    sys = make_system(cfg.systemNames{s}, cfg);
    for j = 1:numel(sys.structures)
        fprintf("stress smoke: %s / %s\n", sys.name, sys.structures{j}.id);
        result = run_chart_experiment(sys, sys.structures{j}, cfg);
        finiteClosed = all(isfinite(result.closedLoop.norms(:)) | isnan(result.closedLoop.norms(:)));
        ok = result.chartDiagnostics.roundTripMax < max(1e-4, getfield_with_default(sys.structures{j}, "chartTolerance", 1e-4)) ...
            && finiteClosed;
        rows(end+1, :) = {string(sys.name), string(sys.structures{j}.id), ...
            string(result.structure.type), string(result.certificate.status), ...
            result.closedLoop.successRate, ok}; %#ok<AGROW>
    end
end

report = cell2table(rows, "VariableNames", ["system", "structure", "structureType", ...
    "certificateStatus", "closedSuccessRate", "stressSmokePass"]);
disp(report);
end

function value = getfield_with_default(S, name, fallback)
if isfield(S, name)
    value = S.(name);
else
    value = fallback;
end
end

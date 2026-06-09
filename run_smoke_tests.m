function report = run_smoke_tests()
%RUN_SMOKE_TESTS Compact non-plotting checks for chart-atlas framework.

rootDir = fileparts(mfilename("fullpath"));
addpath(genpath(fullfile(rootDir, "src")));
addpath(genpath(fullfile(rootDir, "config")));
addpath(genpath(fullfile(rootDir, "experiments")));

cfg = theory_config("quick", rootDir);
cfg.skipPlots = true;
cfg.thetaGridSize.circle = 7;
cfg.thetaGridSize.torus = [4, 4];
cfg.thetaGridSize.box = [4, 4];
cfg.thetaGridSize.interval = 7;
cfg.zetaTrainPerThetaControl = 5;
cfg.zetaValPerTheta = 3;
cfg.thetaCertificateSamples = 18;
cfg.thetaSimulationTrials = 5;
cfg.thetaSimulationSteps = 5;
cfg.thetaResidualSamples = 18;
cfg.orbitChartSamples = 160;
cfg.systemNames = {'multi_equilibria', 'shear_limit_cycle', ...
    'torus_t2', 'slow_surface', 'invariant_circle_map'};

rows = {};
for s = 1:numel(cfg.systemNames)
    sys = make_system(cfg.systemNames{s}, cfg);
    for j = 1:numel(sys.structures)
        result = run_chart_experiment(sys, sys.structures{j}, cfg);
        norms = result.closedLoop.norms(:);
        ok = result.chartDiagnostics.roundTripMax < max(1e-4, getfield_with_default(sys.structures{j}, "chartTolerance", 1e-4)) ...
            && all(isfinite(norms) | isnan(norms));
        rows(end+1, :) = {string(sys.name), string(sys.structures{j}.id), ...
            string(result.certificate.status), result.closedLoop.successRate, ok}; %#ok<AGROW>
    end
end

report = cell2table(rows, "VariableNames", ["system", "structure", "certificateStatus", ...
    "closedSuccessRate", "smokePass"]);
disp(report);
end

function value = getfield_with_default(S, name, fallback)
if isfield(S, name)
    value = S.(name);
else
    value = fallback;
end
end

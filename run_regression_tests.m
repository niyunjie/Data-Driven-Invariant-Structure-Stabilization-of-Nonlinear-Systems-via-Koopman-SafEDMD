function report = run_regression_tests()
%RUN_REGRESSION_TESTS Entry-level regression checks without long massive run.

rootDir = fileparts(mfilename("fullpath"));
addpath(genpath(fullfile(rootDir, "src")));
addpath(genpath(fullfile(rootDir, "config")));
addpath(genpath(fullfile(rootDir, "experiments")));

cfg = theory_config("core", rootDir);
cfg.skipPlots = true;
cfg.thetaGridSize.circle = 10;
cfg.thetaGridSize.torus = [5, 5];
cfg.thetaGridSize.box = [5, 5];
cfg.thetaGridSize.interval = 9;
cfg.zetaTrainPerThetaControl = 8;
cfg.zetaValPerTheta = 4;
cfg.thetaCertificateSamples = 32;
cfg.thetaSimulationTrials = 8;
cfg.thetaSimulationSteps = 8;
cfg.thetaResidualSamples = 32;
cfg.systemNames = {'multi_equilibria', 'multi_invariant_circles', ...
    'torus_t2', 'nhim_cylinder', 'basin_boundary_line', 'henon_fixed_point'};

rows = {};
for s = 1:numel(cfg.systemNames)
    sys = make_system(cfg.systemNames{s}, cfg);
    for j = 1:numel(sys.structures)
        result = run_chart_experiment(sys, sys.structures{j}, cfg);
        stableStatus = any(strcmp(string(result.certificate.status), ...
            ["pass", "sample_grid_pass", "sample_pass_grid_warn", "margin_fail"]));
        rows(end+1, :) = {string(sys.name), string(sys.structures{j}.id), ...
            string(result.structure.type), string(result.certificate.status), ...
            result.model.validation.zetaRmse, result.closedLoop.successRate, stableStatus}; %#ok<AGROW>
    end
end

report = cell2table(rows, "VariableNames", ["system", "structure", "structureType", ...
    "certificateStatus", "validationRmse", "closedSuccessRate", "regressionPass"]);
disp(report);
end

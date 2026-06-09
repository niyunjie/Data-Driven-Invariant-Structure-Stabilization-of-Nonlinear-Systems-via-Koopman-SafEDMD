function cfg = theory_config(mode, rootDir)
%THEORY_CONFIG Configuration for the chart-atlas theory runner.

if nargin < 1
    mode = "quick";
end
if nargin < 2
    rootDir = fileparts(fileparts(mfilename("fullpath")));
end

cfg = default_config("quick", rootDir);
cfg.mode = char(string(mode));
cfg.outputDir = fullfile(rootDir, "output", cfg.mode);
cfg.figureDir = fullfile(cfg.outputDir, "figures");
cfg.tableDir = fullfile(cfg.outputDir, "tables");
cfg.resultDir = cfg.outputDir;

cfg.chartTheory = true;
cfg.thetaGridSize.circle = 24;
cfg.thetaGridSize.torus = [12, 12];
cfg.thetaGridSize.interval = 25;
cfg.thetaGridSize.box = [11, 11];
cfg.thetaGridSize.point = 1;

cfg.thetaFitSamples = 36;
cfg.zetaTrainPerThetaControl = 36;
cfg.zetaValPerTheta = 28;
cfg.thetaCertificateSamples = 220;
cfg.thetaSimulationTrials = 80;
cfg.thetaSimulationSteps = 35;
cfg.thetaRadiusTrials = 30;
cfg.thetaResidualSamples = 320;
cfg.thetaDensePlotSamples = 260;
cfg.orbitChartSamples = 360;
cfg.orbitStepFraction = 1/24;
cfg.theoryEmpiricalGridMax = 96;

cfg.theoryTrainControls = [-1.0, -0.5, 0, 0.5, 1.0];
cfg.theoryValidationControlMax = 0.85;
cfg.theoryRidge = 1e-7;
cfg.theoryDictionaryDegree = 1;
cfg.theoryRbfCenters = 0;
cfg.theoryInterpScale = 0.35;
cfg.theoryMinDenom = 1e-10;
cfg.theoryInputClip = 1.25;
cfg.theoryTrainingNoiseStd = 0;
cfg.theoryFeedbackNoiseStd = 0;
cfg.theoryProcessDisturbanceStd = 0;
cfg.theoryInitialRadius = [];
cfg.theorySupplementDictionaryDegrees = [1, 2];
cfg.theorySupplementAblationSystemNames = {};
cfg.theorySupplementTrainCounts = [8, 16, 32];
cfg.theorySupplementThetaScales = [0.55, 1.0, 1.55];
cfg.theorySupplementRadiusScales = [0.35, 0.70, 1.00, 1.35, 1.70];
cfg.theorySupplementInputClips = [0.45, 0.85, 1.25, 1.75];
cfg.theorySupplementFeedbackNoise = [0, 0.01, 0.03, 0.06];
cfg.theorySupplementProcessDisturbance = [0, 0.01, 0.025, 0.05];
cfg.theoryLyapMaxIter = 1800;
cfg.theoryLyapTol = 2e-9;
cfg.theoryRiccatiMaxIter = 900;
cfg.theoryRiccatiTol = 2e-9;
cfg.theoryQFeature = 0.12;
cfg.theoryQZeta = 18;
cfg.theoryR = 0.35;
cfg.theoryOptimizeController = true;
cfg.theoryGainScales = [0.45, 0.65, 0.85, 1.00, 1.15, 1.35, 1.60];
cfg.theoryGainSmoothPasses = 1;
cfg.theoryLocalGainOptimizeMaxGrid = 64;
cfg.theoryGainScoreMaxIter = 260;
cfg.theoryMarginRadii = linspace(0.01, 0.35, 34);
cfg.theoryLpFloor = 1e-10;
cfg.theoryCertificateGridCorrection = true;
cfg.theoryGridCorrectionScale = 0.35;
cfg.theoryPlotDpi = cfg.plotDpi;
cfg.lorenzVariant = "strict";
cfg.lorenzU0CandidatesPerWing = 4;
cfg.lorenzStrictMinTargetSpan = 1.0;
cfg.lorenzStrictMinWingRadius = 0.8;

switch lower(cfg.mode)
    case 'quick'
        cfg.systemNames = {'multi_equilibria', 'shear_limit_cycle', ...
            'torus_t2', 'slow_surface', 'lorenz_upo_surrogate'};
        cfg.thetaGridSize.circle = 16;
        cfg.thetaGridSize.torus = [7, 7];
        cfg.thetaGridSize.box = [7, 7];
        cfg.zetaTrainPerThetaControl = 18;
        cfg.zetaValPerTheta = 12;
        cfg.thetaCertificateSamples = 80;
        cfg.thetaSimulationTrials = 28;
        cfg.thetaSimulationSteps = 18;
        cfg.thetaResidualSamples = 80;
        cfg.thetaDensePlotSamples = 100;
        cfg.theoryEmpiricalGridMax = 48;
    case 'core'
        cfg.systemNames = {'multi_equilibria', 'multi_invariant_circles', ...
            'shear_limit_cycle', 'torus_t2', 'slow_surface', ...
            'nhim_cylinder', 'basin_boundary_line'};
    case 'geometry'
        cfg.systemNames = {'multi_invariant_circles', 'torus_t2', ...
            'slow_surface', 'folded_slow_surface', 'nhim_cylinder'};
    case 'multichart'
        cfg.systemNames = {'multi_equilibria', 'multi_invariant_circles', ...
            'multi_tori'};
    case 'maps'
        cfg.systemNames = {'invariant_circle_map', 'henon_fixed_point', ...
            'ikeda_fixed_point', 'standard_map_circle', 'henon_periodic_chart'};
    case 'chaotic_upo'
        cfg.systemNames = {'rossler_upo_surrogate', 'lorenz_upo_surrogate', ...
            'lorenz_upo_surrogate_u0'};
        cfg.thetaGridSize.circle = 14;
        cfg.zetaTrainPerThetaControl = 10;
        cfg.zetaValPerTheta = 6;
        cfg.thetaCertificateSamples = 60;
        cfg.thetaSimulationTrials = 16;
        cfg.thetaSimulationSteps = 12;
        cfg.thetaResidualSamples = 70;
        cfg.orbitChartSamples = 500;
    case {'lorenz_wing', 'lorenz_strict'}
        cfg.systemNames = {'lorenz_upo_surrogate'};
        cfg.lorenzVariant = "strict";
        cfg.thetaGridSize.circle = 24;
        cfg.zetaTrainPerThetaControl = 28;
        cfg.zetaValPerTheta = 18;
        cfg.thetaCertificateSamples = 140;
        cfg.thetaSimulationTrials = 60;
        cfg.thetaSimulationSteps = 48;
        cfg.thetaResidualSamples = 160;
        cfg.thetaDensePlotSamples = 180;
    case 'lorenz_u0'
        cfg.systemNames = {'lorenz_upo_surrogate_u0'};
        cfg.lorenzVariant = "u0";
        cfg.thetaGridSize.circle = 24;
        cfg.zetaTrainPerThetaControl = 22;
        cfg.zetaValPerTheta = 14;
        cfg.thetaCertificateSamples = 140;
        cfg.thetaSimulationTrials = 60;
        cfg.thetaSimulationSteps = 48;
        cfg.thetaResidualSamples = 160;
        cfg.thetaDensePlotSamples = 180;
        cfg.lorenzU0CandidatesPerWing = 4;
    case 'stress'
        cfg.systemNames = {'strong_shear_limit_cycle', 'folded_slow_surface', ...
            'underactuated_surface', 'empirical_cloud_attractor'};
    case 'engineering'
        cfg.systemNames = {'forced_duffing_vibration', 'coupled_structure_sloshing_tld'};
        cfg.thetaGridSize.circle = 22;
        cfg.zetaTrainPerThetaControl = 10;
        cfg.zetaValPerTheta = 10;
        cfg.thetaCertificateSamples = 150;
        cfg.thetaSimulationTrials = 55;
        cfg.thetaSimulationSteps = 44;
        cfg.thetaResidualSamples = 180;
        cfg.thetaDensePlotSamples = 300;
        cfg.orbitChartSamples = 520;
        cfg.theoryTrainControls = [-0.8, -0.4, 0, 0.4, 0.8];
        cfg.theoryValidationControlMax = 0.70;
        cfg.theoryInputClip = 1.45;
        cfg.theoryQZeta = 36;
        cfg.theoryR = 0.24;
        cfg.theoryGainScales = [0.55, 0.75, 0.95, 1.15, 1.40, 1.75, 2.10];
        cfg.theoryMarginRadii = linspace(0.002, 0.12, 32);
        cfg.engineeringSettlePeriods = 260;
    case 'complete'
        cfg.systemNames = {'multi_equilibria', 'multi_invariant_circles', ...
            'shear_limit_cycle', 'strong_shear_limit_cycle', 'torus_t2', ...
            'multi_tori', 'slow_surface', 'folded_slow_surface', ...
            'nhim_cylinder', 'basin_boundary_line', 'invariant_circle_map', ...
            'henon_fixed_point', 'ikeda_fixed_point', 'standard_map_circle', ...
            'henon_periodic_chart', 'underactuated_surface', ...
            'empirical_cloud_attractor', 'rossler_upo_surrogate', ...
            'lorenz_upo_surrogate', 'lorenz_upo_surrogate_u0'};
        cfg.thetaGridSize.circle = 32;
        cfg.thetaGridSize.torus = [14, 14];
        cfg.thetaGridSize.box = [13, 13];
        cfg.zetaTrainPerThetaControl = 48;
        cfg.zetaValPerTheta = 36;
        cfg.thetaCertificateSamples = 360;
        cfg.thetaSimulationTrials = 140;
        cfg.thetaSimulationSteps = 42;
        cfg.thetaResidualSamples = 520;
        cfg.theoryEmpiricalGridMax = 120;
    case 'supplement'
        cfg.systemNames = {'shear_limit_cycle', 'torus_t2', ...
            'slow_surface', 'nhim_cylinder', 'rossler_upo_surrogate'};
        cfg.theorySupplementAblationSystemNames = {'shear_limit_cycle', 'torus_t2', ...
            'slow_surface', 'nhim_cylinder'};
        cfg.thetaGridSize.circle = 30;
        cfg.thetaGridSize.torus = [13, 13];
        cfg.zetaTrainPerThetaControl = 44;
        cfg.thetaCertificateSamples = 320;
        cfg.thetaSimulationTrials = 120;
        cfg.thetaSimulationSteps = 40;
        cfg.theorySupplementTrainCounts = [12, 28, 48];
    case 'massive'
        cfg = theory_config("complete", rootDir);
        cfg.mode = 'massive';
        cfg.outputDir = fullfile(rootDir, "output", cfg.mode);
        cfg.figureDir = fullfile(cfg.outputDir, "figures");
        cfg.tableDir = fullfile(cfg.outputDir, "tables");
        cfg.resultDir = cfg.outputDir;
        cfg.massiveSeeds = 1;
        cfg.thetaGridSize.circle = 44;
        cfg.thetaGridSize.torus = [18, 18];
        cfg.thetaGridSize.box = [17, 17];
        cfg.zetaTrainPerThetaControl = 70;
        cfg.zetaValPerTheta = 50;
        cfg.thetaCertificateSamples = 720;
        cfg.thetaSimulationTrials = 260;
        cfg.thetaSimulationSteps = 65;
        cfg.thetaResidualSamples = 900;
        cfg.orbitChartSamples = 900;
        cfg.theoryEmpiricalGridMax = 180;
    otherwise
        error("Unknown mode: %s.", cfg.mode);
end
end

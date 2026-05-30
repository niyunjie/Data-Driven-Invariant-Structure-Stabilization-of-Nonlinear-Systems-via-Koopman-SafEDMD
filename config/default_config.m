function cfg = default_config(mode, rootDir)
%DEFAULT_CONFIG Shared experiment configuration.

if nargin < 1
    mode = "quick";
end
if nargin < 2
    rootDir = fileparts(fileparts(mfilename("fullpath")));
end

cfg = struct();
cfg.mode = char(string(mode));
cfg.rootDir = rootDir;
cfg.outputDir = fullfile(rootDir, "output", cfg.mode);
cfg.figureDir = fullfile(cfg.outputDir, "figures");
cfg.tableDir = fullfile(cfg.outputDir, "tables");
cfg.resultDir = cfg.outputDir;
cfg.cacheDir = fullfile(rootDir, "output", "cache");
cfg.seed = 42;

cfg.odeRelTol = 2e-7;
cfg.odeAbsTol = 1e-9;
cfg.trajectoryPoints = 900;
cfg.maxSampleAttemptsFactor = 10;
cfg.trainControls = [-1, 0, 1];
cfg.validationControlMax = 0.85;
cfg.ridge = 1e-7;
cfg.vClip = 1.25;

cfg.riccatiMaxIter = 800;
cfg.riccatiTol = 1e-9;
cfg.lyapMaxIter = 5000;
cfg.lyapTol = 1e-10;
cfg.minTheoryDenom = 1e-10;
cfg.gainScales = [0.4, 0.65, 0.9, 1.1, 1.3];
cfg.radiusScales = [0.45, 0.70, 1.0, 1.3, 1.6];
cfg.plotDpi = 260;
cfg.saveFig = false;

cfg.colors.structure = [0.05 0.32 0.62];
cfg.colors.open = [0.86 0.33 0.12];
cfg.colors.closed = [0.00 0.00 0.00];
cfg.colors.cloud = [0.72 0.78 0.86];
cfg.colors.accent = [0.46 0.16 0.58];
cfg.plotExampleCount = 4;
cfg.openContextTrajCount = 5;
cfg.chaoticContextPoints = 4500;
cfg.nOnStructureSamples = 9;
cfg.trainingNoiseStd = 0;
cfg.feedbackNoiseStd = 0;
cfg.forceNTrainPerControl = [];
cfg.forceNVal = [];
cfg.forceNTrials = [];
cfg.forceNSteps = [];
cfg.skipPlots = false;
cfg.useUpoCache = true;
cfg.supplementDataCounts = [40, 80, 160];
cfg.supplementTrainingNoise = [0, 0.02, 0.05, 0.10];
cfg.supplementFeedbackNoise = [0, 0.03, 0.06, 0.10, 0.15];
cfg.supplementVClips = [0.25, 0.50, 0.85, 1.25, 1.80];
cfg.supplementScanTrials = 28;

switch lower(cfg.mode)
    case 'quick'
        cfg.systemNames = {'equilibrium_unstable', 'unstable_hopf', 'van_der_pol', ...
            'rossler_upo', 'slow_manifold_parabola', 'nhim_circle'};
        cfg.trajectoryPoints = 520;
        cfg.plotDpi = 220;
        cfg.plotExampleCount = 3;
        cfg.openContextTrajCount = 3;
        cfg.chaoticContextPoints = 2400;
        cfg.nValDefault = 72;
        cfg.nSelectTrials = 7;
        cfg.nTheorySamples = 48;
        cfg.nTrialsDefault = 22;
        cfg.nStepsDefault = 13;
        cfg.nRadiusTrials = 8;
        cfg.richDictionaries = false;
    case 'rich'
        cfg.systemNames = {'equilibrium_unstable', 'equilibrium_stable', 'saddle_equilibrium', ...
            'unstable_hopf', 'unstable_hopf_shear', 'unstable_ellipse', ...
            'stable_limit_cycle', 'van_der_pol', 'rayleigh', ...
            'forced_duffing', 'forced_pendulum', ...
            'rossler_upo', 'lorenz_upo', ...
            'quasiperiodic_torus', 'quasiperiodic_torus_weak', ...
            'slow_manifold_parabola', 'slow_manifold_sine', 'slow_manifold_3d', ...
            'center_manifold_cubic', 'invariant_plane_3d', 'invariant_sphere', ...
            'invariant_cylinder_surface', ...
            'nhim_circle', 'nhim_cylinder', 'saddle_boundary', 'invariant_curve_map'};
        cfg.trajectoryPoints = 1100;
        cfg.nValDefault = 260;
        cfg.nSelectTrials = 24;
        cfg.nTheorySamples = 180;
        cfg.nTrialsDefault = 100;
        cfg.nStepsDefault = 22;
        cfg.nRadiusTrials = 30;
        cfg.richDictionaries = true;
    case 'complete'
        cfg.systemNames = {'equilibrium_unstable', 'equilibrium_stable', 'saddle_equilibrium', ...
            'unstable_hopf', 'unstable_hopf_shear', 'unstable_hopf_strong', ...
            'unstable_ellipse', 'unstable_ellipse_shear', 'stable_limit_cycle', ...
            'van_der_pol', 'van_der_pol_mu2', 'rayleigh', 'forced_duffing', ...
            'forced_duffing_hard', 'forced_pendulum', ...
            'rossler_upo', 'rossler_upo_c8', 'lorenz_upo', 'halvorsen_upo', ...
            'quasiperiodic_torus', 'quasiperiodic_torus_weak', 'torus_challenge', ...
            'slow_manifold_parabola', 'slow_manifold_sine', 'slow_manifold_3d', ...
            'center_manifold_cubic', 'fold_slow_manifold_challenge', ...
            'nhim_circle', 'nhim_cylinder', ...
            'saddle_boundary', 'stable_manifold_line', ...
            'invariant_plane_3d', 'invariant_sphere', 'invariant_cylinder_surface', ...
            'underactuated_surface_challenge', ...
            'invariant_curve_map', 'invariant_curve_challenge'};
        cfg.trajectoryPoints = 1600;
        cfg.plotDpi = 300;
        cfg.plotExampleCount = 5;
        cfg.openContextTrajCount = 6;
        cfg.chaoticContextPoints = 8500;
        cfg.nValDefault = 700;
        cfg.nSelectTrials = 48;
        cfg.nTheorySamples = 420;
        cfg.nTrialsDefault = 260;
        cfg.nStepsDefault = 30;
        cfg.nRadiusTrials = 60;
        cfg.richDictionaries = true;
    case 'supplement'
        cfg.systemNames = {'unstable_hopf', 'van_der_pol', 'rossler_upo', 'nhim_circle'};
        cfg.trajectoryPoints = 1000;
        cfg.nValDefault = 320;
        cfg.nSelectTrials = 30;
        cfg.nTheorySamples = 220;
        cfg.nTrialsDefault = 160;
        cfg.nStepsDefault = 24;
        cfg.nRadiusTrials = 36;
        cfg.richDictionaries = true;
    otherwise
        error("Unknown mode: %s. Use quick, rich, complete, or supplement.", cfg.mode);
end
end

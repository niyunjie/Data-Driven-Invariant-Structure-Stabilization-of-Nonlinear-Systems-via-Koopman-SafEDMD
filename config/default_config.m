function cfg = default_config(mode, rootDir)
%DEFAULT_CONFIG Shared defaults for invariant-structure chart experiments.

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
cfg.plotDpi = 260;
cfg.saveFig = false;
cfg.skipPlots = false;
cfg.useUpoCache = true;

cfg.colors.structure = [0.05 0.32 0.62];
cfg.colors.open = [0.86 0.33 0.12];
cfg.colors.closed = [0.00 0.00 0.00];
cfg.colors.cloud = [0.72 0.78 0.86];
cfg.colors.accent = [0.46 0.16 0.58];

cfg.plotExampleCount = 4;
cfg.chaoticContextPoints = 4500;
end

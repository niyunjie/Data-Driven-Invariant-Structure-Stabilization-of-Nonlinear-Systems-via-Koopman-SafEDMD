function sys = system_saddle_boundary(cfg)
%SYSTEM_SADDLE_BOUNDARY Invariant basin-boundary manifold x=0.

sys = base_structure_system("saddle_boundary", "Saddle basin-boundary invariant manifold", ...
    "basin_boundaries", "basin_boundary", 1, 2);
sys.chartType = "sampled_flow";
sys.stepTime = 0.10;
sys.ode = @(t, x, u) [0.28*x(1) - x(1)^3 + u; -0.25*x(2)];
sys.chart.toState = @(zeta) [zeta(1); 0];
sys.chart.fromState = @(x) x(1);
sys.structureTrajectory = @(cfgLocal) [zeros(cfgLocal.trajectoryPoints, 1), linspace(-1.5, 1.5, cfgLocal.trajectoryPoints)'];
sys.inputScale = 0.10;
sys.trainRadius = 0.20;
sys.testRadius = 0.14;
sys.escapeRadius = 1.0;
sys.successTol = 0.018;
sys.nTrainPerControl = choose_by_mode(cfg, 180, 2200);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 620; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 800);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = 75;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.65;
end

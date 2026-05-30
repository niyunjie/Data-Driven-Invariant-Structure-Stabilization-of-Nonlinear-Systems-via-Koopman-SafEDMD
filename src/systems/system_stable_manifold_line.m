function sys = system_stable_manifold_line(cfg)
%SYSTEM_STABLE_MANIFOLD_LINE Stable manifold line y = 0 in a saddle-like flow.

sys = base_structure_system("stable_manifold_line", "Stable manifold line", ...
    "invariant_manifolds", "stable_manifold", 1, 2);
sys.structureSubtype = "stable_manifold";
sys.experimentRole = "challenge";
sys.theoryFit = "plausible";
sys.expectedOutcome = "uncertain";
sys.normalBehavior = "unstable_transverse_without_feedback";
sys.chartType = "sampled_flow";
sys.stepTime = 0.08;
sys.ode = @(t, x, u) [-0.25*x(1); 0.32*x(2) - 0.15*x(2)^3 + u];
sys.chart.toState = @(zeta) [0; zeta(1)];
sys.chart.fromState = @(x) x(2);
sys.structureTrajectory = @(cfgLocal) [linspace(-1.8, 1.8, cfgLocal.trajectoryPoints)', zeros(cfgLocal.trajectoryPoints, 1)];
sys.inputScale = 0.14;
sys.trainRadius = 0.24;
sys.testRadius = 0.16;
sys.escapeRadius = 1.3;
sys.successTol = 0.02;
sys.nTrainPerControl = choose_by_mode(cfg, 170, 2000);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 600; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 720);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = 75;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.75;
end

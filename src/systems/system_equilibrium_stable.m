function sys = system_equilibrium_stable(cfg)
%SYSTEM_EQUILIBRIUM_STABLE Open-loop stable equilibrium, noninvasive check.

sys = base_structure_system("equilibrium_stable", "Open-loop stable equilibrium", ...
    "equilibria", "equilibrium", 2, 2);
sys.structureSubtype = "equilibrium";
sys.experimentRole = "noninvasive_stable";
sys.theoryFit = "clean";
sys.expectedOutcome = "stable_no_harm";
sys.normalBehavior = "already_transversely_stable";
sys.chartType = "sampled_flow";
sys.stepTime = 0.16;
sys.ode = @(t, x, u) [x(2); -0.80*x(1) - 0.50*x(2) - 0.05*x(1)^3 + u];
sys.chart = make_chart([0; 0], eye(2));
sys.structureTrajectory = @(cfgLocal) zeros(cfgLocal.trajectoryPoints, 2);
sys.inputScale = 0.18;
sys.trainRadius = 0.35;
sys.testRadius = 0.22;
sys.escapeRadius = 2.0;
sys.successTol = 0.040;
sys.nTrainPerControl = choose_by_mode(cfg, 160, 1800);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 520; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 700);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = max(cfg.nStepsDefault, 28);
sys.lqrQState = 35;
sys.lqrQFeature = 0.02;
sys.lqrR = 1.20;
end

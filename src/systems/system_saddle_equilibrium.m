function sys = system_saddle_equilibrium(cfg)
%SYSTEM_SADDLE_EQUILIBRIUM Saddle equilibrium challenge with one input.

sys = base_structure_system("saddle_equilibrium", "Saddle equilibrium challenge", ...
    "equilibria", "saddle_equilibrium", 2, 2);
sys.structureSubtype = "equilibrium";
sys.experimentRole = "challenge";
sys.theoryFit = "plausible";
sys.expectedOutcome = "uncertain";
sys.normalBehavior = "mixed_stable_unstable";
sys.chartType = "sampled_flow";
sys.stepTime = 0.07;
sys.ode = @(t, x, u) [0.35*x(1) + 0.12*x(1)*x(2) + u; -0.42*x(2) + 0.04*x(1)^2];
sys.chart = make_chart([0; 0], eye(2));
sys.structureTrajectory = @(cfgLocal) zeros(cfgLocal.trajectoryPoints, 2);
sys.inputScale = 0.22;
sys.trainRadius = 0.28;
sys.testRadius = 0.18;
sys.escapeRadius = 1.4;
sys.successTol = 0.03;
sys.nTrainPerControl = choose_by_mode(cfg, 170, 2000);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 560; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 750);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = 55;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.95;
end

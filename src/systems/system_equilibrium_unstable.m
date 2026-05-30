function sys = system_equilibrium_unstable(cfg)
%SYSTEM_EQUILIBRIUM_UNSTABLE Unstable equilibrium as 0D invariant structure.

sys = base_structure_system("equilibrium_unstable", "Unstable equilibrium", ...
    "equilibria", "equilibrium", 2, 2);
sys.structureSubtype = "equilibrium";
sys.experimentRole = "theory_positive";
sys.theoryFit = "clean";
sys.normalBehavior = "unstable_open_loop_stabilized_by_feedback";
sys.chartType = "sampled_flow";
sys.stepTime = 0.10;
sys.ode = @(t, x, u) [x(2); 0.65*x(1) - 0.18*x(2) + 0.08*x(1)^3 + u];
sys.chart = make_chart([0; 0], eye(2));
sys.structureTrajectory = @(cfgLocal) zeros(cfgLocal.trajectoryPoints, 2);
sys.inputScale = 1.40;
sys.trainRadius = 0.40;
sys.testRadius = 0.26;
sys.escapeRadius = 2.0;
sys.successTol = 0.02;
sys.nTrainPerControl = choose_by_mode(cfg, 180, 2200);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 620; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 800);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = max(cfg.nStepsDefault, 22);
sys.lqrQState = 70;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.35;
end

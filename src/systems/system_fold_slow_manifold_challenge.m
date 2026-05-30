function sys = system_fold_slow_manifold_challenge(cfg)
%SYSTEM_FOLD_SLOW_MANIFOLD_CHALLENGE Folded slow manifold local challenge.

sys = base_structure_system("fold_slow_manifold_challenge", "Folded slow manifold challenge", ...
    "slow_manifolds", "folded_slow_manifold", 1, 2);
sys.experimentRole = "challenge";
sys.theoryFit = "weak";
sys.expectedOutcome = "uncertain";
sys.normalBehavior = "normal_rate_degrades_near_fold";
sys.chartType = "sampled_flow";
sys.stepTime = 0.07;
epsFast = 0.09;
sys.ode = @(~, x, u) [0.12*(1 - 2.5*x(1)^2); (-(x(2) - x(1)^2 + 0.45*x(1)^4) + 0.07*u) / epsFast];
sys.chart.toState = @(zeta) [0.42; 0.42^2 - 0.45*0.42^4 + zeta(1)];
sys.chart.fromState = @(x) x(2) - x(1)^2 + 0.45*x(1)^4;
sys.structureTrajectory = @(cfgLocal) folded_trace(cfgLocal);
sys.plotWindow = [-0.35, 0.75, -0.08, 0.48];
sys.inputScale = 0.08;
sys.trainRadius = 0.22;
sys.testRadius = 0.16;
sys.escapeRadius = 1.1;
sys.successTol = 0.025;
sys.nTrainPerControl = choose_by_mode(cfg, 180, 2200);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 620; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 760);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = 95;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.95;
end

function X = folded_trace(cfg)
x = linspace(-0.65, 0.95, cfg.trajectoryPoints)';
X = [x, x.^2 - 0.45*x.^4];
end

function sys = system_slow_manifold_parabola(cfg)
%SYSTEM_SLOW_MANIFOLD_PARABOLA Slow manifold y = x^2.

sys = base_structure_system("slow_manifold_parabola", "Parabolic slow manifold", ...
    "slow_manifolds", "slow_manifold", 1, 2);
sys.structureSubtype = "slow_manifold";
sys.experimentRole = "theory_positive";
sys.theoryFit = "clean";
sys.normalBehavior = "fast_stable_transverse";
sys.chartType = "sampled_flow";
sys.stepTime = 0.08;
epsFast = 0.08;
sys.ode = @(t, x, u) parabola_slow_ode(x, u, epsFast);
sys.chart.toState = @(zeta) [0; zeta(1)];
sys.chart.fromState = @(x) x(2) - x(1)^2;
sys.structureTrajectory = @(cfgLocal) parabola_curve(cfgLocal);
sys.plotWindow = [-0.35, 0.35, -0.10, 0.24];
sys.inputScale = 0.20;
sys.trainRadius = 0.32;
sys.testRadius = 0.20;
sys.escapeRadius = 1.3;
sys.successTol = 0.018;
sys.nTrainPerControl = choose_by_mode(cfg, 180, 2200);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 640; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 760);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = 80;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.75;
end

function dx = parabola_slow_ode(x, u, epsFast)
xDot = 0.18 * (1 - x(1)^2);
hDot = 2 * x(1) * xDot;
zeta = x(2) - x(1)^2;
dx = [xDot; hDot + (-zeta + 0.20*u) / epsFast];
end

function X = parabola_curve(cfg)
x = linspace(-1.5, 1.5, cfg.trajectoryPoints)';
X = [x, x.^2];
end

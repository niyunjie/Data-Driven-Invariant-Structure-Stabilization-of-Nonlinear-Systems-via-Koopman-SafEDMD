function sys = system_center_manifold_cubic(cfg)
%SYSTEM_CENTER_MANIFOLD_CUBIC Cubic center manifold y=x^3.

sys = base_structure_system("center_manifold_cubic", "Cubic center manifold", ...
    "center_manifolds", "center_manifold", 1, 2);
sys.experimentRole = "theory_positive";
sys.theoryFit = "clean";
sys.normalBehavior = "fast_stable_transverse";
sys.chartType = "sampled_flow";
sys.stepTime = 0.08;
epsFast = 0.07;
sys.ode = @(~, x, u) cubic_center_ode(x, u, epsFast);
sys.chart.toState = @(zeta) [0; zeta(1)];
sys.chart.fromState = @(x) x(2) - x(1)^3;
sys.structureTrajectory = @(cfgLocal) cubic_trace(cfgLocal);
sys.plotWindow = [-0.55, 0.55, -0.22, 0.22];
sys.inputScale = 0.18;
sys.trainRadius = 0.28;
sys.testRadius = 0.18;
sys.escapeRadius = 1.2;
sys.successTol = 0.018;
sys.nTrainPerControl = choose_by_mode(cfg, 180, 2200);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 620; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 760);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = 80;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.75;
end

function dx = cubic_center_ode(x, u, epsFast)
xDot = -0.08*x(1)^3;
hDot = 3*x(1)^2*xDot;
zeta = x(2) - x(1)^3;
dx = [xDot; hDot + (-zeta + 0.18*u) / epsFast];
end

function X = cubic_trace(cfg)
x = linspace(-1.1, 1.1, cfg.trajectoryPoints)';
X = [x, x.^3];
end

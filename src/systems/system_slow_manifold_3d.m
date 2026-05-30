function sys = system_slow_manifold_3d(cfg)
%SYSTEM_SLOW_MANIFOLD_3D Surface z = x^2 + 0.5 sin(y).

sys = base_structure_system("slow_manifold_3d", "Three-dimensional slow manifold surface", ...
    "slow_manifolds", "slow_manifold_surface", 1, 3);
sys.structureSubtype = "slow_manifold_surface";
sys.experimentRole = "theory_positive";
sys.theoryFit = "clean";
sys.normalBehavior = "fast_stable_transverse";
sys.chartType = "sampled_flow";
sys.stepTime = 0.06;
epsFast = 0.06;
h = @(x, y) 0.35*x.^2 + 0.45*sin(y);
sys.ode = @(t, x, u) slow_surface_ode(x, u, epsFast, h);
sys.chart.toState = @(zeta) [0; 0; zeta(1)];
sys.chart.fromState = @(x) x(3) - h(x(1), x(2));
sys.structureTrajectory = @(cfgLocal) slow_surface_curve(cfgLocal, h);
sys.inputScale = 0.18;
sys.trainRadius = 0.28;
sys.testRadius = 0.18;
sys.escapeRadius = 1.4;
sys.successTol = 0.02;
sys.nTrainPerControl = choose_by_mode(cfg, 180, 2400);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 680; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 800);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = 80;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.75;
end

function dx = slow_surface_ode(x, u, epsFast, h)
xDot = 0.12*(1 - x(1)^2);
yDot = 0.18*cos(x(2));
hDot = 0.70*x(1)*xDot + 0.45*cos(x(2))*yDot;
zeta = x(3) - h(x(1), x(2));
dx = [xDot; yDot; hDot + (-zeta + 0.18*u) / epsFast];
end

function X = slow_surface_curve(cfg, h)
t = linspace(-2, 2, cfg.trajectoryPoints)';
y = 1.4*sin(1.2*t);
X = [t, y, h(t, y)];
end

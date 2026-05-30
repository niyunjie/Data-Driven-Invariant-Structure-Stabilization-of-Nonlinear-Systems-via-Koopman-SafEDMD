function sys = system_slow_manifold_sine(cfg)
%SYSTEM_SLOW_MANIFOLD_SINE Slow manifold y = sin(x).

sys = base_structure_system("slow_manifold_sine", "Sinusoidal slow manifold", ...
    "slow_manifolds", "slow_manifold", 1, 2);
sys.structureSubtype = "slow_manifold";
sys.experimentRole = "theory_positive";
sys.theoryFit = "clean";
sys.normalBehavior = "fast_stable_transverse";
sys.chartType = "sampled_flow";
sys.stepTime = 0.06;
epsFast = 0.06;
sys.ode = @(t, x, u) sine_slow_ode(x, u, epsFast);
sys.chart.toState = @(zeta) [0; zeta(1)];
sys.chart.fromState = @(x) x(2) - sin(x(1));
sys.structureTrajectory = @(cfgLocal) sine_curve(cfgLocal);
sys.plotWindow = [-0.45, 0.45, -0.18, 0.26];
sys.inputScale = 0.16;
sys.trainRadius = 0.28;
sys.testRadius = 0.18;
sys.escapeRadius = 1.2;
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

function dx = sine_slow_ode(x, u, epsFast)
xDot = 0.22*cos(0.5*x(1));
hDot = cos(x(1)) * xDot;
zeta = x(2) - sin(x(1));
dx = [xDot; hDot + (-zeta + 0.16*u) / epsFast];
end

function X = sine_curve(cfg)
x = linspace(-2*pi, 2*pi, cfg.trajectoryPoints)';
X = [x, sin(x)];
end

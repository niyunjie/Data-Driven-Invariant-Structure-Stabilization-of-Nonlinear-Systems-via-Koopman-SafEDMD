function sys = system_invariant_sphere(cfg)
%SYSTEM_INVARIANT_SPHERE Unit sphere with one radial transverse chart.

sys = base_structure_system("invariant_sphere", "Invariant sphere shell", ...
    "invariant_manifolds", "invariant_sphere", 1, 3);
sys.experimentRole = "theory_positive";
sys.theoryFit = "clean";
sys.normalBehavior = "radial_transverse_stabilized";
sys.chartType = "sampled_flow";
sys.stepTime = 0.12;
sys.ode = @(~, x, u) sphere_ode(x, u);
sys.chart.toState = @(zeta) (1 + zeta(1)) * [1; 0; 0];
sys.chart.fromState = @(x) norm(x) - 1;
sys.structureTrajectory = @(cfgLocal) sphere_trace(cfgLocal);
sys.linearDictionaryOnly = true;
sys.inputScale = 0.55;
sys.trainRadius = 0.12;
sys.testRadius = 0.08;
sys.escapeRadius = 1.2;
sys.successTol = 0.012;
sys.nTrainPerControl = choose_by_mode(cfg, 170, 2300);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 580; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 760);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = 90;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.65;
end

function dx = sphere_ode(x, u)
r = norm(x);
Omega = [0, -1.0, 0.0; 1.0, 0, -0.35; 0.0, 0.35, 0];
rot = Omega * x(:);
radial = (0.35*(r - 1) - 0.12*(r - 1)^3 + u) * x(:) / max(r, 1e-12);
dx = rot + radial;
end

function X = sphere_trace(cfg)
t = linspace(0, 2*pi, cfg.trajectoryPoints)';
X = [cos(t), sin(t), zeros(size(t))];
end

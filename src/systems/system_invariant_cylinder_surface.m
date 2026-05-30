function sys = system_invariant_cylinder_surface(cfg)
%SYSTEM_INVARIANT_CYLINDER_SURFACE Unit cylinder as a local invariant surface.

sys = base_structure_system("invariant_cylinder_surface", "Invariant cylinder surface", ...
    "invariant_manifolds", "invariant_cylinder", 1, 3);
sys.experimentRole = "theory_positive";
sys.theoryFit = "clean";
sys.normalBehavior = "radial_transverse_stabilized";
sys.chartType = "sampled_flow";
sys.stepTime = 0.10;
sys.ode = @(~, x, u) cylinder_ode(x, u);
sys.chart.toState = @(zeta) [1 + zeta(1); 0; 0];
sys.chart.fromState = @(x) norm(x(1:2)) - 1;
sys.structureTrajectory = @(cfgLocal) cylinder_trace(cfgLocal);
sys.linearDictionaryOnly = true;
sys.inputScale = 0.50;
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

function dx = cylinder_ode(x, u)
r = norm(x(1:2));
er = x(1:2) / max(r, 1e-12);
rot = [-x(2); x(1)];
radial = (0.34*(r - 1) - 0.10*(r - 1)^3 + u) * er;
dx = [rot + radial; 0.18*cos(x(3))];
end

function X = cylinder_trace(cfg)
t = linspace(0, 5*pi, cfg.trajectoryPoints)';
z = linspace(-1, 1, cfg.trajectoryPoints)';
X = [cos(t), sin(t), z];
end

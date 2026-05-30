function sys = system_invariant_curve_map(cfg)
%SYSTEM_INVARIANT_CURVE_MAP Discrete-time invariant circle map.

sys = base_structure_system("invariant_curve_map", "Discrete invariant curve", ...
    "discrete_invariant_sets", "invariant_curve", 1, 2);
sys.chartType = "analytic_map";
sys.stepTime = 1;
sys.map = @(x, u, h) curve_map(x, u);
sys.chart.toState = @(zeta) [1 + zeta(1); 0];
sys.chart.fromState = @(x) norm(x(1:2)) - 1;
sys.structureTrajectory = @(cfgLocal) circle_curve(cfgLocal);
sys.inputScale = 0.08;
sys.trainRadius = 0.18;
sys.testRadius = 0.12;
sys.escapeRadius = 0.9;
sys.successTol = 0.015;
sys.nTrainPerControl = choose_by_mode(cfg, 170, 1800);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 520; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 700);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = 80;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.55;
end

function xp = curve_map(x, u)
theta = atan2(x(2), x(1)) + 0.43;
r = norm(x);
rp = r + 0.18*(r - 1)*(0.65 - abs(r - 1)) + u;
xp = [rp*cos(theta); rp*sin(theta)];
end

function X = circle_curve(cfg)
th = linspace(0, 2*pi, cfg.trajectoryPoints)';
X = [cos(th), sin(th)];
end

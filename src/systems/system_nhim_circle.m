function sys = system_nhim_circle(cfg)
%SYSTEM_NHIM_CIRCLE Normally hyperbolic invariant circle.

sys = base_structure_system("nhim_circle", "Normally hyperbolic invariant circle", ...
    "nhim", "nhim_circle", 2, 3);
sys.chartType = "section_return";
sys.returnMode = "event";
sys.period = 2*pi;
sys.tMax = 1.5 * sys.period;
sys.eventDirection = 1;
sys.ode = @(t, x, u) nhim_circle_ode(t, x, u);
sys.p = [1; 0; 0];
sys.chart = make_chart(sys.p, [1 0; 0 0; 0 1]);
sys.structureTrajectory = @(cfgLocal) nhim_circle_trajectory(cfgLocal);
sys.inputScale = 0.18;
sys.trainRadius = 0.22;
sys.testRadius = 0.14;
sys.escapeRadius = 0.9;
sys.successTol = 0.025;
sys.nTrainPerControl = choose_by_mode(cfg, 190, 2600);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 720; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 900);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = 85;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.70;
end

function dx = nhim_circle_ode(~, x, u)
r = norm(x(1:2));
e = r - 1;
radial = (-0.08 * e + u) * x(1:2) / max(r, 1e-12);
rot = [-x(2); x(1)];
dx = [radial + rot; -0.35 * x(3) + 0.35 * u];
end

function X = nhim_circle_trajectory(cfg)
th = linspace(0, 2*pi, cfg.trajectoryPoints)';
X = [cos(th), sin(th), zeros(size(th))];
end

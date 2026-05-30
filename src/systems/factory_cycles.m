function sys = factory_cycles(kind, cfg, name, label, params, inputScale, trainRadius, testRadius)
%FACTORY_CYCLES Planar cycle and oscillator systems.

switch kind
    case "hopf"
        sys = base_structure_system(name, label, "limit_cycles", "periodic_orbit", 1, 2);
        sys.p = [params.r0; 0];
        sys.ode = @(t, x, u) unstable_hopf_ode(t, x, u, params);
        sys.period = 2*pi/params.omega;
        sys.tMax = 1.5 * sys.period;
        sys.eventDirection = 1;
        sys.chart = make_chart(sys.p, [1; 0]);
        sys.structureTrajectory = @(cfgLocal) planar_orbit_from_param(@(th) params.r0 * [cos(th); sin(th)], cfgLocal);
        sys.escapeRadius = 0.8;
        sys.successTol = 0.018;
        sys.lqrQState = 90;
        sys.lqrR = 0.65;
    case "ellipse"
        sys = base_structure_system(name, label, "limit_cycles", "periodic_orbit", 1, 2);
        S = ellipse_transform(params);
        sys.p = S * [params.r0; 0];
        sys.ode = @(t, x, u) unstable_ellipse_ode(t, x, u, params);
        sys.period = 2*pi/params.omega;
        sys.tMax = 1.5 * sys.period;
        sys.eventDirection = 1;
        sys.chart = make_chart(sys.p, [1; 0]);
        sys.structureTrajectory = @(cfgLocal) planar_orbit_from_param(@(th) S * (params.r0 * [cos(th); sin(th)]), cfgLocal);
        sys.escapeRadius = 0.9;
        sys.successTol = 0.022;
        sys.lqrQState = 90;
        sys.lqrR = 0.7;
    case "vdp"
        sys = base_structure_system(name, label, "limit_cycles", "periodic_orbit", 1, 2);
        p = struct("mu", params.mu, "inputGain", 1.0);
        sys.ode = @(t, x, u) van_der_pol_ode(t, x, u, p);
        fixed = find_planar_poincare_fixed_point(sys.ode, [2.0; 0], -1, 28, cfg);
        sys.p = fixed(:);
        sys.tMax = 28;
        sys.eventDirection = -1;
        sys.chart = make_chart(sys.p, [1; 0]);
        sys.structureTrajectory = @(cfgLocal) one_structure_trajectory(sys, cfgLocal);
        sys.escapeRadius = 1.8;
        sys.successTol = 0.04;
        sys.lqrQState = 50;
        sys.lqrR = 0.85;
    case "rayleigh"
        sys = base_structure_system(name, label, "limit_cycles", "periodic_orbit", 1, 2);
        p = struct("mu", params.mu, "inputGain", 1.0);
        sys.ode = @(t, x, u) rayleigh_ode(t, x, u, p);
        fixed = find_planar_poincare_fixed_point(sys.ode, [2.0; 0], -1, 30, cfg);
        sys.p = fixed(:);
        sys.tMax = 30;
        sys.eventDirection = -1;
        sys.chart = make_chart(sys.p, [1; 0]);
        sys.structureTrajectory = @(cfgLocal) one_structure_trajectory(sys, cfgLocal);
        sys.escapeRadius = 1.8;
        sys.successTol = 0.04;
        sys.lqrQState = 50;
        sys.lqrR = 0.85;
end

sys.inputScale = inputScale;
sys.trainRadius = trainRadius;
sys.testRadius = testRadius;
sys.nTrainPerControl = choose_by_mode(cfg, 180, 2600);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 620; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 900);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
end

function dx = unstable_hopf_ode(~, x, u, p)
r = norm(x);
er = x(:) / max(r, 1e-10);
radial = p.alpha * r * (r - p.r0) * (p.rOuter - r) + p.inputGain * u;
omega = p.omega + p.shear * (r - p.r0);
dx = omega * [-x(2); x(1)] + radial * er;
end

function dx = unstable_ellipse_ode(~, x, u, p)
S = ellipse_transform(p);
y = S \ x(:);
r = norm(y);
er = y / max(r, 1e-10);
radial = p.alpha * r * (r - p.r0) * (p.rOuter - r) + p.inputGain * u;
omega = p.omega + p.shear * (r - p.r0);
dy = omega * [-y(2); y(1)] + radial * er;
dx = S * dy;
end

function S = ellipse_transform(p)
skew = 0;
if isfield(p, "skew")
    skew = p.skew;
end
S = [p.a, skew; 0, p.b];
end

function dx = van_der_pol_ode(~, x, u, p)
dx = [x(2); p.mu * (1 - x(1)^2) * x(2) - x(1) + p.inputGain * u];
end

function dx = rayleigh_ode(~, x, u, p)
dx = [x(2); -x(1) + p.mu * (1 - x(2)^2) * x(2) + p.inputGain * u];
end

function X = planar_orbit_from_param(param, cfg)
theta = linspace(0, 2*pi, cfg.trajectoryPoints)';
X = zeros(numel(theta), 2);
for i = 1:numel(theta)
    X(i, :) = param(theta(i))';
end
end

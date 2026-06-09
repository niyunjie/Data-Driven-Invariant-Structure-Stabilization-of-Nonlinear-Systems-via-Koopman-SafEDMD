function S = engineering_periodic_chart(spec, target, cfg)
%ENGINEERING_PERIODIC_CHART Build one independent chart for a response curve.

domain = theta_domain("circle", 1);
zetaDim = size(target.X, 1) - 1;
S = base_structure(target.id, spec.type, domain, zetaDim);
S.name = target.name;
S.inputDim = spec.inputDim;
S.inputScale = spec.inputScale;
S.trainRadius = spec.trainRadius;
S.testRadius = spec.testRadius;
S.escapeRadius = spec.escapeRadius;
S.successTol = spec.successTol;
S = tune_engineering_local_radii(S, spec, target);
S.omega = target.omega;
S.targetSource = target.source;
S.targetResidual = target.residual;
S.nominalControlRms = 0;
S.nominalControlMax = 0;
S.engineering = struct();
S.engineering.kind = spec.kind;
S.engineering.params = spec.params;
S.engineering.stateLabels = spec.stateLabels;
S.engineering.controlLabel = spec.controlLabel;
S.engineering.target = target;
S.engineering.rhs = spec.rhs;
S.orbit = target;
S.chart.toState = @(theta, zeta) engineering_to_state(target, theta, zeta);
S.chart.fromState = @(x) engineering_from_state(target, x);
S.chart.distance = @(x) norm(engineering_from_state_zeta(target, x));
S.nominal.g = @(theta) theta_wrap(domain, theta + target.omega);
S.step = @(theta, zeta, u) engineering_step(S, theta, zeta, u, cfg);
S.openLoopStep = @(theta, zeta) engineering_step(S, theta, zeta, zeros(S.inputDim, 1), cfg);
end

function S = tune_engineering_local_radii(S, spec, target)
if contains(lower(string(spec.kind)), "duffing") && contains(lower(string(target.id)), "high")
    S.inputScale = 1.25;
    S.trainRadius = 0.055;
    S.testRadius = 0.032;
    S.escapeRadius = 0.34;
    S.successTol = 0.010;
elseif contains(lower(string(spec.kind)), "duffing")
    S.trainRadius = 0.090;
    S.testRadius = 0.055;
    S.escapeRadius = 0.40;
    S.successTol = 0.014;
elseif contains(lower(string(spec.kind)), "sloshing")
    S.trainRadius = 0.036;
    S.testRadius = 0.022;
    S.escapeRadius = 0.36;
    S.successTol = 0.009;
end
end

function [thetaPlus, zetaPlus] = engineering_step(S, theta, zeta, u, cfg)
x0 = engineering_to_state(S.engineering.target, theta, zeta);
opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol);
try
    [~, X] = ode45(@(~, x) engineering_rhs_eval(S, x, u), [0, S.engineering.target.dt], x0, opts);
    xEnd = X(end, :)';
    thetaPlus = theta_wrap(S.thetaDomain, xEnd(end));
    zetaPlus = engineering_from_state_zeta(S.engineering.target, xEnd);
catch
    thetaPlus = S.nominal.g(theta);
    zetaPlus = nan(S.zetaDim, 1);
end
end

function dx = engineering_rhs_eval(S, x, u)
dx = S.engineering.rhs(x, u);
end

function x = engineering_to_state(target, theta, zeta)
theta = mod(theta(1), 2*pi);
base = engineering_interp(target, theta);
x = base;
x(1:end-1) = x(1:end-1) + zeta(:);
x(end) = theta;
end

function [theta, zeta] = engineering_from_state(target, x)
x = x(:);
theta = mod(x(end), 2*pi);
base = engineering_interp(target, theta);
zeta = x(1:end-1) - base(1:end-1);
end

function zeta = engineering_from_state_zeta(target, x)
[~, zeta] = engineering_from_state(target, x);
end

function base = engineering_interp(target, theta)
theta = mod(theta, 2*pi);
n = numel(target.thetaGrid);
pos = theta / (2*pi) * n + 1;
i0 = floor(pos);
alpha = pos - i0;
i0 = mod(i0 - 1, n) + 1;
i1 = mod(i0, n) + 1;
base = (1 - alpha) * target.X(:, i0) + alpha * target.X(:, i1);
base(end) = theta;
end

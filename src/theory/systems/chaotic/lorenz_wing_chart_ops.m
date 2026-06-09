function ops = lorenz_wing_chart_ops()
%LORENZ_WING_CHART_OPS Chart projection and stepping operations.

ops.toState = @orbit_to_state;
ops.fromState = @orbit_from_state;
ops.fromStateZeta = @orbit_from_state_zeta;
ops.step = @lorenz_wing_step;
ops.originalStep = @lorenz_original_step;
end

function [thetaPlus, zetaPlus] = lorenz_wing_step(S, theta, zeta, u, cfg)
if isscalar(u) && S.inputDim > 1
    u = u * ones(S.inputDim, 1);
end
x0 = orbit_to_state(S.orbit, theta, zeta);
opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol);
try
    theta0 = theta(1);
    [~, X] = ode45(@(t, x) controlled_lorenz_rhs(S, theta0, t, x, u), ...
        [0, S.orbit.dt], x0, opts);
    xEnd = X(end, :)';
    thetaNom = S.nominal.g(theta);
    [thetaMeasured, zetaPlus] = orbit_from_state_near(S.orbit, xEnd, thetaNom);
    thetaPlus = blend_orbit_theta(S.thetaDomain, thetaNom, thetaMeasured, zetaPlus);
catch
    thetaPlus = S.nominal.g(theta);
    zetaPlus = nan(S.zetaDim, 1);
end
end

function [thetaPlus, zetaPlus] = lorenz_original_step(S, theta, zeta, cfg)
x0 = orbit_to_state(S.orbit, theta, zeta);
opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol);
try
    [~, X] = ode45(@(t, x) lorenz_rhs_eval(x, S.lorenz.params), [0, S.orbit.dt], x0, opts);
    xEnd = X(end, :)';
    thetaNom = S.nominal.g(theta);
    [thetaMeasured, zetaPlus] = orbit_from_state_near(S.orbit, xEnd, thetaNom);
    thetaPlus = blend_orbit_theta(S.thetaDomain, thetaNom, thetaMeasured, zetaPlus);
catch
    thetaPlus = S.nominal.g(theta);
    zetaPlus = nan(S.zetaDim, 1);
end
end

function dx = controlled_lorenz_rhs(S, theta0, t, x, u)
theta = mod(theta0 + 2*pi*t/S.orbit.period, 2*pi);
[u0Vec, g] = orbit_control_interp(S.orbit, theta);
dx = lorenz_rhs_eval(x, S.lorenz.params) + u0Vec + g * u(:);
end

function dx = lorenz_rhs_eval(x, p)
persistent dyn
if isempty(dyn)
    dyn = lorenz_dynamics();
end
dx = dyn.rhs(x, p);
end

function x = orbit_to_state(orbit, theta, zeta)
[base, E] = orbit_interp(orbit, theta(1));
x = base + E*zeta(:);
end

function [theta, zeta] = orbit_from_state(orbit, x)
[theta, base, E] = orbit_project(orbit, x(:));
zeta = E' * (x(:) - base);
end

function zeta = orbit_from_state_zeta(orbit, x)
[~, zeta] = orbit_from_state(orbit, x);
end

function [base, E] = orbit_interp(orbit, theta)
theta = mod(theta, 2*pi);
base = periodic_interp(orbit.thetaGrid, orbit.X, theta);
Eraw = periodic_interp_3d(orbit.thetaGrid, orbit.frames, theta);
[Q, ~] = qr(Eraw, 0);
E = Q(:, 1:2);
end

function [u0Vec, g] = orbit_control_interp(orbit, theta)
theta = mod(theta, 2*pi);
u0Vec = periodic_interp(orbit.thetaGrid, orbit.nominalControlVec, theta);
g = periodic_interp_3d(orbit.thetaGrid, orbit.transverseG, theta);
[Q, ~] = qr(g, 0);
g = Q(:, 1:2);
end

function Y = periodic_interp(thetaGrid, values, theta)
n = numel(thetaGrid);
pos = mod(theta, 2*pi) / (2*pi) * n + 1;
i0 = floor(pos);
alpha = pos - i0;
i0 = mod(i0 - 1, n) + 1;
i1 = mod(i0, n) + 1;
Y = (1 - alpha) * values(:, i0) + alpha * values(:, i1);
end

function E = periodic_interp_3d(thetaGrid, values, theta)
n = numel(thetaGrid);
pos = mod(theta, 2*pi) / (2*pi) * n + 1;
i0 = floor(pos);
alpha = pos - i0;
i0 = mod(i0 - 1, n) + 1;
i1 = mod(i0, n) + 1;
E = (1 - alpha) * values(:, :, i0) + alpha * values(:, :, i1);
end

function [theta, base, E] = orbit_project(orbit, x)
n = numel(orbit.thetaGrid);
bestDist = Inf;
bestIdx = 1;
bestAlpha = 0;
for i0 = 1:n
    i1 = mod(i0, n) + 1;
    p0 = orbit.X(:, i0);
    p1 = orbit.X(:, i1);
    v = p1 - p0;
    alpha = dot(x - p0, v) / max(dot(v, v), 1e-12);
    alpha = min(max(alpha, 0), 1);
    pLine = p0 + alpha*v;
    d = norm(x - pLine);
    if d < bestDist
        bestDist = d;
        bestIdx = i0;
        bestAlpha = alpha;
    end
end
theta = 2*pi * ((bestIdx - 1 + bestAlpha) / n);
[base, E] = orbit_interp(orbit, theta);
end

function [theta, zeta] = orbit_from_state_near(orbit, x, thetaGuess)
[theta, base, E] = orbit_project_near(orbit, x(:), thetaGuess(1), 0.70);
zeta = E' * (x(:) - base);
end

function [theta, base, E] = orbit_project_near(orbit, x, thetaGuess, window)
n = numel(orbit.thetaGrid);
center = round(mod(thetaGuess, 2*pi) / (2*pi) * n) + 1;
halfWindow = max(4, ceil(window / (2*pi) * n));
bestDist = Inf;
bestIdx = mod(center - 1, n) + 1;
bestAlpha = 0;
for offset = -halfWindow:halfWindow
    i0 = mod(center + offset - 1, n) + 1;
    i1 = mod(i0, n) + 1;
    p0 = orbit.X(:, i0);
    p1 = orbit.X(:, i1);
    v = p1 - p0;
    alpha = dot(x - p0, v) / max(dot(v, v), 1e-12);
    alpha = min(max(alpha, 0), 1);
    pLine = p0 + alpha*v;
    d = norm(x - pLine);
    if d < bestDist
        bestDist = d;
        bestIdx = i0;
        bestAlpha = alpha;
    end
end
theta = 2*pi * ((bestIdx - 1 + bestAlpha) / n);
[base, E] = orbit_interp(orbit, theta);
end

function thetaPlus = blend_orbit_theta(domain, thetaNom, thetaMeasured, zetaPlus)
if any(~isfinite(zetaPlus))
    thetaPlus = thetaNom;
    return;
end
delta = atan2(sin(thetaMeasured - thetaNom), cos(thetaMeasured - thetaNom));
thetaPlus = theta_wrap(domain, thetaNom + delta);
end

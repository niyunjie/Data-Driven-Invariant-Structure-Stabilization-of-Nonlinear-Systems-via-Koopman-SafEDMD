function [label, structures] = make_chaotic_upo_system(name, cfg)
%MAKE_CHAOTIC_UPO_SYSTEM Approximate chaotic orbit chart systems.

label = string(name);
switch lower(string(name))
    case "rossler_upo_surrogate"
        structures = {ode_upo_structure("rossler_upo", cfg, 1), ...
            ode_upo_structure("rossler_upo", cfg, 2)};
    case "lorenz_upo_surrogate"
        structures = {ode_upo_structure("lorenz_upo", cfg, 1), ...
            ode_upo_structure("lorenz_upo", cfg, 2), ...
            ode_upo_structure("lorenz_upo", cfg, 3)};
    otherwise
        error("Unknown chaotic UPO system: %s.", string(name));
end
end

function S = ode_upo_structure(kind, cfg, variant)
if nargin < 3
    variant = 1;
end
domain = theta_domain("circle", 1);
cfgOrbit = cfg;
switch string(kind)
    case "rossler_upo"
        odeSys = ode_upo_system("rossler", cfg, variant);
        S = base_structure("rossler_upo_orbit_" + variant_label(variant), "chaotic_upo_orbit", domain, 2);
        S.trainRadius = 0.045; S.testRadius = 0.030; S.escapeRadius = 0.55; S.successTol = 0.018;
    case "lorenz_upo"
        odeSys = ode_upo_system("lorenz", cfg, variant);
        cfgOrbit.orbitStepFraction = 1/80;
        S = base_structure("lorenz_upo_orbit_" + variant_label(variant), "chaotic_upo_orbit", domain, 2);
        S.trainRadius = 0.028; S.testRadius = 0.016; S.escapeRadius = 0.45; S.successTol = 0.014;
    otherwise
        error("Unknown ODE UPO kind: %s.", kind);
end

orbit = build_orbit_chart(odeSys, cfgOrbit);
S.odeSystem = odeSys;
S.orbit = orbit;
S.chartTolerance = 3e-3;
S.inputScale = odeSys.inputScale;
S.omega = 2*pi*cfgOrbit.orbitStepFraction;
S.chart.toState = @(theta, zeta) orbit_to_state(orbit, theta, zeta);
S.chart.fromState = @(x) orbit_from_state(orbit, x);
S.chart.distance = @(x) norm(orbit_from_state_zeta(orbit, x));
S.nominal.g = @(theta) theta_wrap(domain, theta + S.omega);
S.step = @(theta, zeta, u) ode_orbit_step(S, theta, zeta, u, cfg);
end

function odeSys = ode_upo_system(kind, cfg, variant)
label = variant_label(variant);
switch string(kind)
    case "rossler"
        params = struct("a", 0.2, "b", 0.2, "c", 5.7, "inputGain", 1.0);
        inits = {[1; 0; 0], [0.25; -4.0; 0.8], [3.0; 2.0; 1.5]};
        xInit = inits{min(variant, numel(inits))};
        odeSys = upo_factory("rossler", cfg, "rossler_upo_" + label, ...
            "Rossler UPO chart " + label, params, xInit, 0.45, 0.30, 0.15);
    case "lorenz"
        params = struct("sigma", 10, "rho", 28, "beta", 8/3, "inputGain", 1.0);
        inits = {[1; 1; 20], [-8; 8; 27], [6; 6; 22], [0; 10; 25]};
        xInit = inits{min(variant, numel(inits))};
        odeSys = upo_factory("lorenz", cfg, "lorenz_upo_" + label, ...
            "Lorenz UPO chart " + label, params, xInit, 2.0, 0.10, 0.04);
        odeSys.experimentRole = "challenge";
        odeSys.theoryFit = "weak";
        odeSys.expectedOutcome = "uncertain";
    otherwise
        error("Unknown ODE UPO kind: %s.", kind);
end
end

function label = variant_label(variant)
labels = ["a", "b", "c", "d", "e"];
label = labels(min(variant, numel(labels)));
end

function orbit = build_orbit_chart(odeSys, cfg)
n = cfg.orbitChartSamples;
tGrid = linspace(0, odeSys.period, n + 1);
opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol);
[~, X] = ode45(@(t, x) odeSys.ode(t, x, 0), tGrid, odeSys.target.point(:), opts);
X = X(1:end-1, :)';
nPlot = max(1200, 4*n);
tPlot = linspace(0, odeSys.period, nPlot);
[~, XPlot] = ode45(@(t, x) odeSys.ode(t, x, 0), tPlot, odeSys.target.point(:), opts);
n = size(X, 2);
thetaGrid = linspace(0, 2*pi, n + 1);
thetaGrid = thetaGrid(1:end-1);
frames = zeros(3, 2, n);
for i = 1:n
    f = odeSys.ode(0, X(:, i), 0);
    tangent = f / max(norm(f), 1e-12);
    ref = [0; 0; 1];
    if abs(dot(ref, tangent)) > 0.92
        ref = [0; 1; 0];
    end
    e1 = ref - tangent * dot(tangent, ref);
    e1 = e1 / max(norm(e1), 1e-12);
    e2 = cross(tangent, e1);
    e2 = e2 / max(norm(e2), 1e-12);
    frames(:, :, i) = [e1, e2];
end
orbit = struct();
orbit.thetaGrid = thetaGrid;
orbit.X = X;
orbit.plotX = XPlot';
orbit.plotT = tPlot;
orbit.frames = frames;
orbit.period = odeSys.period;
orbit.dt = cfg.orbitStepFraction * odeSys.period;
orbit.ode = odeSys.ode;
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
n = numel(orbit.thetaGrid);
pos = theta / (2*pi) * n + 1;
i0 = floor(pos);
alpha = pos - i0;
i0 = mod(i0 - 1, n) + 1;
i1 = mod(i0, n) + 1;
base = (1 - alpha) * orbit.X(:, i0) + alpha * orbit.X(:, i1);
Eraw = (1 - alpha) * orbit.frames(:, :, i0) + alpha * orbit.frames(:, :, i1);
[Q, ~] = qr(Eraw, 0);
E = Q(:, 1:2);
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
    p = p0 + alpha*v;
    d = norm(x - p);
    if d < bestDist
        bestDist = d;
        bestIdx = i0;
        bestAlpha = alpha;
    end
end
theta = 2*pi * ((bestIdx - 1 + bestAlpha) / n);
[base, E] = orbit_interp(orbit, theta);
end

function [thetaPlus, zetaPlus] = ode_orbit_step(S, theta, zeta, u, cfg)
x0 = orbit_to_state(S.orbit, theta, zeta);
opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol);
try
    [~, X] = ode45(@(t, x) S.orbit.ode(t, x, u), [0, S.orbit.dt], x0, opts);
    xEnd = X(end, :)';
    thetaNom = S.nominal.g(theta);
    [thetaMeasured, zetaPlus] = orbit_from_state_near(S.orbit, xEnd, thetaNom);
    thetaPlus = blend_orbit_theta(S.thetaDomain, thetaNom, thetaMeasured, zetaPlus);
catch
    thetaPlus = S.nominal.g(theta);
    zetaPlus = nan(S.zetaDim, 1);
end
end

function [theta, zeta] = orbit_from_state_near(orbit, x, thetaGuess)
[theta, base, E] = orbit_project_near(orbit, x(:), thetaGuess(1), 0.55);
zeta = E' * (x(:) - base);
end

function [theta, base, E] = orbit_project_near(orbit, x, thetaGuess, window)
n = numel(orbit.thetaGrid);
center = round(mod(thetaGuess, 2*pi) / (2*pi) * n) + 1;
halfWindow = max(3, ceil(window / (2*pi) * n));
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
    p = p0 + alpha*v;
    d = norm(x - p);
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

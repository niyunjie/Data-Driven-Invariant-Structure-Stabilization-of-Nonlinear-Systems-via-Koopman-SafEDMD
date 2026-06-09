function [label, structures] = make_map_system(name, cfg) %#ok<INUSD>
%MAKE_MAP_SYSTEM Discrete map and invariant-curve chart systems.

label = string(name);
switch lower(string(name))
    case "invariant_circle_map"
        structures = {circle_map_structure("invariant_circle_map")};
    case "henon_fixed_point"
        structures = {henon_fixed_point_structure("henon_fixed_point")};
    case "ikeda_fixed_point"
        structures = {ikeda_fixed_point_structure("ikeda_fixed_point")};
    case "standard_map_circle"
        structures = {standard_map_circle_structure("standard_map_circle")};
    otherwise
        error("Unknown map system: %s.", string(name));
end
end

function S = circle_map_structure(id)
domain = theta_domain("circle", 1);
S = base_structure(id, "discrete_invariant_curve", domain, 1);
S.radius = 1.0;
S.omega = 0.47;
S.shear = 0.18;
S.trainRadius = 0.20;
S.testRadius = 0.13;
S.escapeRadius = 0.75;
S.successTol = 0.018;
S.chart.toState = @(theta, zeta) (S.radius + zeta(1)) * [cos(theta(1)); sin(theta(1))];
S.chart.fromState = @(x) circle_from_state(x, S.radius);
S.chart.distance = @(x) abs(norm(x(:)) - S.radius);
S.nominal.g = @(theta) theta_wrap(S.thetaDomain, theta + S.omega + 0.08*sin(theta(1)));
S.step = @(theta, zeta, u) circle_map_step(S, theta, zeta, u);
end

function [theta, zeta] = circle_from_state(x, radius)
theta = mod(atan2(x(2), x(1)), 2*pi);
zeta = norm(x(:)) - radius;
end

function [thetaPlus, zetaPlus] = circle_map_step(S, theta, zeta, u)
th = theta(1);
a = 1.04 + 0.12*cos(3*th);
b = 0.62 + 0.15*cos(th);
zetaPlus = a*zeta(1) + b*u + 0.18*u*zeta(1) + 0.03*zeta(1)^2;
thetaPlus = theta_wrap(S.thetaDomain, theta + S.omega + 0.08*sin(th) + 0.10*zeta(1));
end

function S = henon_fixed_point_structure(id)
a = 1.4; b = 0.3;
xStar = fixed_henon_point(a, b);
domain = theta_domain("point", 1);
S = base_structure(id, "discrete_map_fixed_point", domain, 2);
S.mapParams = struct("a", a, "b", b);
S.center = xStar;
S.trainRadius = 0.08;
S.testRadius = 0.045;
S.escapeRadius = 0.65;
S.successTol = 0.018;
S.chart.toState = @(theta, zeta) S.center + zeta(:);
S.chart.fromState = @(x) deal(0, x(:) - S.center);
S.chart.distance = @(x) norm(x(:) - S.center);
S.nominal.g = @(theta) theta;
S.step = @(theta, zeta, u) henon_step(S, theta, zeta, u);
end

function xStar = fixed_henon_point(a, b)
rootsCoeff = [a, 1 - b, -1];
r = roots(rootsCoeff);
[~, idx] = min(abs(r));
x = real(r(idx));
xStar = [x; b*x];
end

function [thetaPlus, zetaPlus] = henon_step(S, theta, zeta, u)
x = S.center + zeta(:);
a = S.mapParams.a; b = S.mapParams.b;
xp = [1 - a*x(1)^2 + x(2) + 0.45*u; b*x(1) + 0.12*u];
zetaPlus = xp - S.center;
thetaPlus = theta;
end

function S = ikeda_fixed_point_structure(id)
params = struct("u", 0.82, "a", 0.90, "b", 0.40, "k", 6.0);
xStar = refine_map_fixed_point(@(x) ikeda_map(x, 0, params), [1; 0]);
domain = theta_domain("point", 1);
S = base_structure(id, "discrete_map_fixed_point", domain, 2);
S.params = params;
S.center = xStar;
S.trainRadius = 0.06;
S.testRadius = 0.035;
S.escapeRadius = 0.60;
S.successTol = 0.015;
S.chart.toState = @(theta, zeta) S.center + zeta(:);
S.chart.fromState = @(x) deal(0, x(:) - S.center);
S.chart.distance = @(x) norm(x(:) - S.center);
S.nominal.g = @(theta) theta;
S.step = @(theta, zeta, u) ikeda_step(S, theta, zeta, u);
end

function xNext = ikeda_map(x, u, p)
t = p.a - p.k / (1 + x(1)^2 + x(2)^2);
c = cos(t); s = sin(t);
xNext = [1 + p.u*(x(1)*c - x(2)*s) + 0.25*u; ...
         p.u*(x(1)*s + x(2)*c) + 0.08*u];
end

function [thetaPlus, zetaPlus] = ikeda_step(S, theta, zeta, u)
xp = ikeda_map(S.center + zeta(:), u, S.params);
zetaPlus = xp - S.center;
thetaPlus = theta;
end

function xStar = refine_map_fixed_point(mapFn, x0)
x = x0(:);
for iter = 1:30
    r = mapFn(x) - x;
    if norm(r) < 1e-11
        break;
    end
    J = zeros(numel(x));
    h = 1e-6 * max(1, norm(x));
    for j = 1:numel(x)
        e = zeros(numel(x), 1); e(j) = 1;
        J(:, j) = ((mapFn(x + h*e) - (x + h*e)) - r) / h;
    end
    x = x - pinv(J) * r;
end
xStar = x;
end

function S = standard_map_circle_structure(id)
domain = theta_domain("circle", 1);
S = base_structure(id, "standard_map_invariant_circle", domain, 1);
S.omega = 0.44;
S.kappa = 0.18;
S.trainRadius = 0.10;
S.testRadius = 0.055;
S.escapeRadius = 0.45;
S.successTol = 0.014;
S.chart.toState = @(theta, zeta) [theta_wrap(domain, theta(1)); zeta(1)];
S.chart.fromState = @(x) deal(theta_wrap(domain, x(1)), x(2));
S.chart.distance = @(x) abs(x(2));
S.nominal.g = @(theta) theta_wrap(domain, theta + S.omega);
S.step = @(theta, zeta, u) standard_map_step(S, theta, zeta, u);
end

function [thetaPlus, zetaPlus] = standard_map_step(S, theta, zeta, u)
th = theta(1);
p = zeta(1);
pNext = (0.96 + 0.08*cos(th))*p + S.kappa*sin(th)*p + 0.55*u + 0.12*u*p;
thetaPlus = theta_wrap(S.thetaDomain, theta + S.omega + pNext);
zetaPlus = pNext;
end

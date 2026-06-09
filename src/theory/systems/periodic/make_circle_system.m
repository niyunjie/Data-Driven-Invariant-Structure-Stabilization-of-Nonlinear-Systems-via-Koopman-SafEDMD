function [label, structures] = make_circle_system(name, cfg) %#ok<INUSD>
%THEORY_MAKE_CIRCLE_SYSTEM Circle and periodic-orbit chart examples.

label = string(name);
switch lower(string(name))
    case "shear_limit_cycle"
        structures = {circle_structure("shear_limit_cycle", 1.0, 0.33, 0.32)};
    case "strong_shear_limit_cycle"
        S = circle_structure("strong_shear_limit_cycle", 1.0, 0.42, 0.62);
        S.trainRadius = 0.16; S.testRadius = 0.10; S.escapeRadius = 0.55;
        structures = {S};
    case "multi_invariant_circles"
        structures = {circle_structure("inner_circle", 0.85, 0.28, 0.22), ...
            circle_structure("outer_circle", 1.75, 0.18, 0.36)};
    case "henon_periodic_chart"
        S = circle_structure("henon_periodic_surrogate", 1.0, 0.51, 0.46);
        S.type = "discrete_periodic_chart";
        structures = {S};
    otherwise
        error("Unknown circle system: %s.", string(name));
end
end

function S = circle_structure(id, radius, omega, shear)
domain = theta_domain("circle", 1);
S = base_structure(id, "periodic_orbit", domain, 1);
S.radius = radius;
S.omega = omega;
S.shear = shear;
S.trainRadius = 0.20;
S.testRadius = 0.13;
S.escapeRadius = 0.75;
S.successTol = 0.018;
S.chart.toState = @(theta, zeta) (radius + zeta(1)) * [cos(theta(1)); sin(theta(1))];
S.chart.fromState = @(x) circle_from_state(x, radius);
S.chart.distance = @(x) abs(norm(x(:)) - radius);
S.nominal.g = @(theta) theta_wrap(domain, theta + omega);
S.step = @(theta, zeta, u) circle_step(S, theta, zeta, u);
end

function [theta, zeta] = circle_from_state(x, radius)
theta = mod(atan2(x(2), x(1)), 2*pi);
zeta = norm(x(:)) - radius;
end

function [thetaPlus, zetaPlus] = circle_step(S, theta, zeta, u)
th = theta(1);
a = 1.08 + 0.18*cos(th) - 0.10*sin(2*th);
b = 0.72 + 0.18*sin(th);
bil = 0.22*cos(th + 0.4);
z = zeta(1);
zetaPlus = a*z + b*u + bil*u*z + 0.035*z^2;
thetaPlus = theta_wrap(S.thetaDomain, theta + S.omega + S.shear*z + 0.035*u);
end

function [label, structures] = make_torus_system(name, cfg) %#ok<INUSD>
%MAKE_TORUS_SYSTEM Quasiperiodic torus chart systems.

label = string(name);
switch lower(string(name))
    case "torus_t2"
        structures = {torus_structure("quasiperiodic_torus_t2", [1.0; 0.72], [0.31; sqrt(2)/5])};
    case "multi_tori"
        structures = {torus_structure("inner_torus", [0.82; 0.55], [0.29; 0.41]), ...
            torus_structure("outer_torus", [1.35; 0.92], [0.22; 0.37])};
    otherwise
        error("Unknown torus system: %s.", string(name));
end
end

function S = torus_structure(id, radii, omega)
domain = theta_domain("torus", 2);
S = base_structure(id, "quasiperiodic_torus", domain, 2);
S.radii = radii(:);
S.omega = omega(:);
S.trainRadius = 0.16;
S.testRadius = 0.10;
S.escapeRadius = 0.70;
S.successTol = 0.020;
S.chart.toState = @(theta, zeta) torus_to_state(theta, zeta, radii);
S.chart.fromState = @(x) torus_from_state(x, radii);
S.chart.distance = @(x) norm(torus_from_state_zeta(x, radii));
S.nominal.g = @(theta) theta_wrap(domain, theta + omega(:));
S.step = @(theta, zeta, u) torus_step(S, theta, zeta, u);
end

function x = torus_to_state(theta, zeta, radii)
r1 = radii(1) + zeta(1);
r2 = radii(2) + zeta(2);
x = [r1*cos(theta(1)); r1*sin(theta(1)); r2*cos(theta(2)); r2*sin(theta(2))];
end

function [theta, zeta] = torus_from_state(x, radii)
theta = [mod(atan2(x(2), x(1)), 2*pi); mod(atan2(x(4), x(3)), 2*pi)];
zeta = [norm(x(1:2)) - radii(1); norm(x(3:4)) - radii(2)];
end

function zeta = torus_from_state_zeta(x, radii)
[~, zeta] = torus_from_state(x, radii);
end

function [thetaPlus, zetaPlus] = torus_step(S, theta, zeta, u)
t1 = theta(1); t2 = theta(2);
A = [0.98 + 0.04*cos(t1), 0.04*sin(t2); -0.03*cos(t2), 0.84 + 0.04*sin(t1 - t2)];
B = [0.88 + 0.08*sin(t1); 0.62 + 0.06*cos(t2)];
BT = [0.04*cos(t2), 0.015; -0.015, 0.035*sin(t1)];
zetaPlus = A*zeta(:) + B*u + BT*(u*zeta(:)) + 0.025*[zeta(1)^2; zeta(1)*zeta(2)];
thetaPlus = theta_wrap(S.thetaDomain, theta + S.omega + [0.08; -0.05].*zeta(:) + [0.015; 0.010]*u);
end

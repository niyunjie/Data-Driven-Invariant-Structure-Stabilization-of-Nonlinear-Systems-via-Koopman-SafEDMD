function [label, structures] = make_surface_system(name, cfg) %#ok<INUSD>
%MAKE_SURFACE_SYSTEM Surface, NHIM, boundary, and underactuated charts.

label = string(name);
switch lower(string(name))
    case "slow_surface"
        structures = {slow_surface_structure("slow_surface", false)};
    case "folded_slow_surface"
        structures = {slow_surface_structure("folded_slow_surface", true)};
    case "nhim_cylinder"
        structures = {nhim_cylinder_structure("nhim_cylinder")};
    case "basin_boundary_line"
        structures = {boundary_line_structure("basin_boundary_line")};
    case "underactuated_surface"
        structures = {underactuated_surface_structure("underactuated_surface")};
    otherwise
        error("Unknown surface system: %s.", string(name));
end
end

function S = slow_surface_structure(id, folded)
domain = theta_domain("box", 2, [-1.1, 1.1; -1.1, 1.1]);
S = base_structure(id, "slow_manifold_surface", domain, 1);
S.folded = folded;
S.trainRadius = 0.18;
S.testRadius = 0.11;
S.escapeRadius = 0.65;
S.successTol = 0.018;
S.chart.toState = @(theta, zeta) [theta(:); surface_h(theta, folded) + zeta(1)];
S.chart.fromState = @(x) deal(x(1:2), x(3) - surface_h(x(1:2), folded));
S.chart.distance = @(x) abs(x(3) - surface_h(x(1:2), folded));
S.nominal.g = @(theta) theta_wrap(domain, theta + [0.10*sin(theta(2)); -0.08*sin(theta(1))]);
S.step = @(theta, zeta, u) slow_surface_step(S, theta, zeta, u);
end

function h = surface_h(theta, folded)
if folded
    h = theta(1)^2 - 0.45*theta(1)^4 + 0.35*sin(theta(2));
else
    h = 0.45*theta(1)^2 - 0.25*theta(2)^2 + 0.20*sin(theta(1)*theta(2));
end
end

function [thetaPlus, zetaPlus] = slow_surface_step(S, theta, zeta, u)
g = S.nominal.g(theta);
a = 1.10 + 0.08*sin(theta(1)) - 0.06*cos(theta(2));
b = 0.58 + 0.12*cos(theta(1) + theta(2));
zetaPlus = a*zeta(1) + b*u + 0.18*u*zeta(1) + 0.035*zeta(1)^2;
thetaPlus = theta_wrap(S.thetaDomain, g + [0.05; -0.03]*zeta(1) + [0.008; 0.006]*u);
end

function S = nhim_cylinder_structure(id)
domain = theta_domain("surface_param", 2, [0, 2*pi; -1.0, 1.0]);
S = base_structure(id, "nhim_cylinder", domain, 2);
S.trainRadius = 0.15;
S.testRadius = 0.09;
S.escapeRadius = 0.70;
S.successTol = 0.020;
S.chart.toState = @(theta, zeta) [(1+zeta(1))*cos(theta(1)); (1+zeta(1))*sin(theta(1)); theta(2); zeta(2)];
S.chart.fromState = @(x) deal([mod(atan2(x(2), x(1)), 2*pi); x(3)], [norm(x(1:2))-1; x(4)]);
S.chart.distance = @(x) norm([norm(x(1:2))-1; x(4)]);
S.nominal.g = @(theta) theta_wrap(domain, theta + [0.35 + 0.08*theta(2); 0.08*(1 - theta(2)^2)]);
S.step = @(theta, zeta, u) nhim_step(S, theta, zeta, u);
end

function [thetaPlus, zetaPlus] = nhim_step(S, theta, zeta, u)
A = [1.05 + 0.05*cos(theta(1)), 0.05; -0.03, 0.74 + 0.04*sin(theta(2))];
B = [0.82; 0.24 + 0.05*cos(theta(1))];
BT = [0.06, 0.01; -0.02, 0.035];
zetaPlus = A*zeta(:) + B*u + BT*(u*zeta(:));
thetaPlus = theta_wrap(S.thetaDomain, S.nominal.g(theta) + [0.04; -0.03].*zeta(:) + [0.010; 0.004]*u);
end

function S = boundary_line_structure(id)
domain = theta_domain("interval", 1, [-1.5, 1.5]);
S = base_structure(id, "basin_boundary", domain, 1);
S.trainRadius = 0.16;
S.testRadius = 0.10;
S.escapeRadius = 0.75;
S.successTol = 0.016;
S.chart.toState = @(theta, zeta) [zeta(1); theta(1)];
S.chart.fromState = @(x) deal(x(2), x(1));
S.chart.distance = @(x) abs(x(1));
S.nominal.g = @(theta) theta_wrap(domain, theta + 0.12*(1 - theta.^2));
S.step = @(theta, zeta, u) boundary_step(S, theta, zeta, u);
end

function [thetaPlus, zetaPlus] = boundary_step(S, theta, zeta, u)
a = 1.16 - 0.12*cos(theta(1));
b = 0.62 + 0.05*sin(theta(1));
zetaPlus = a*zeta(1) + b*u + 0.12*u*zeta(1) + 0.03*zeta(1)^2;
thetaPlus = theta_wrap(S.thetaDomain, S.nominal.g(theta) + 0.04*zeta(1));
end

function S = underactuated_surface_structure(id)
domain = theta_domain("box", 2, [-1, 1; -1, 1]);
S = base_structure(id, "underactuated_surface", domain, 2);
S.trainRadius = 0.12;
S.testRadius = 0.08;
S.escapeRadius = 0.55;
S.successTol = 0.025;
S.chart.toState = @(theta, zeta) [theta(:); zeta(:)];
S.chart.fromState = @(x) deal(x(1:2), x(3:4));
S.chart.distance = @(x) norm(x(3:4));
S.nominal.g = @(theta) theta_wrap(domain, theta + [0.09*sin(theta(2)); -0.07*sin(theta(1))]);
S.step = @(theta, zeta, u) underactuated_step(S, theta, zeta, u);
end

function [thetaPlus, zetaPlus] = underactuated_step(S, theta, zeta, u)
A = [1.10, 0.18; -0.05, 1.04 + 0.05*cos(theta(1))];
B = [0.72; 0.12];
zetaPlus = A*zeta(:) + B*u + [0.08; -0.03]*u*zeta(1);
thetaPlus = theta_wrap(S.thetaDomain, S.nominal.g(theta) + [0.03; -0.02].*zeta(:));
end

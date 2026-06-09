function [label, structures] = make_multi_equilibria_system(cfg) %#ok<INUSD>
%THEORY_MAKE_MULTI_EQUILIBRIA_SYSTEM Multiple known point structures.

label = "Multi-equilibrium candidate library";
structures = {point_structure("left_eq", [-1.2; 0.0], 0.16), ...
    point_structure("right_eq", [1.2; 0.0], 0.20), ...
    saddle_point_structure("saddle_eq", [0.0; 0.0])};
end

function S = point_structure(id, center, transverseGain)
domain = theta_domain("point", 1);
S = base_structure(id, "equilibrium", domain, numel(center));
S.center = center(:);
S.trainRadius = 0.22;
S.testRadius = 0.12;
S.escapeRadius = 1.0;
S.successTol = 0.045;
S.chart.toState = @(theta, zeta) S.center + zeta(:);
S.chart.fromState = @(x) deal(0, x(:) - S.center);
S.chart.distance = @(x) norm(x(:) - S.center);
S.nominal.g = @(theta) theta;
S.step = @(theta, zeta, u) point_step(S, theta, zeta, u, transverseGain);
end

function S = saddle_point_structure(id, center)
S = point_structure(id, center, 0.10);
S.type = "saddle_equilibrium";
S.trainRadius = 0.18;
S.testRadius = 0.11;
S.step = @(theta, zeta, u) saddle_point_step(S, theta, zeta, u);
end

function [thetaPlus, zetaPlus] = point_step(~, theta, zeta, u, gain)
A = [1.02, 0.08; -0.04, 0.86] + gain * [0.05, 0; 0, -0.03];
B = [0.78; -0.32];
zetaPlus = A*zeta(:) + B*u + 0.04 * [zeta(1)^2; zeta(1)*zeta(2)];
thetaPlus = theta;
end

function [thetaPlus, zetaPlus] = saddle_point_step(~, theta, zeta, u)
A = [1.20, 0.0; 0.0, 0.72];
B = [0.85; 0.10];
zetaPlus = A*zeta(:) + B*u + 0.03 * [zeta(1)*zeta(2); -zeta(2)^2];
thetaPlus = theta;
end

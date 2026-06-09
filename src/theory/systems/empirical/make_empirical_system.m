function [label, structures] = make_empirical_system(name, cfg) %#ok<INUSD>
%MAKE_EMPIRICAL_SYSTEM Empirical cloud attractor chart systems.

label = string(name);
switch lower(string(name))
    case "empirical_cloud_attractor"
        structures = {empirical_cloud_structure("empirical_cloud_attractor")};
    otherwise
        error("Unknown empirical system: %s.", string(name));
end
end

function S = empirical_cloud_structure(id)
cloud = build_henon_cloud(420);
domain = theta_domain("empirical_cloud", 2);
domain.points = cloud.points;
S = base_structure(id, "complex_attractor_empirical", domain, 1);
S.cloud = cloud;
S.trainRadius = 0.08;
S.testRadius = 0.045;
S.escapeRadius = 0.50;
S.successTol = 0.018;
S.chartTolerance = 0.05;
S.chart.toState = @(theta, zeta) [theta(:); zeta(1)];
S.chart.fromState = @(x) empirical_cloud_from_state(S.cloud, x);
S.chart.distance = @(x) abs(x(3));
S.nominal.g = @(theta) empirical_cloud_next(S.cloud, theta);
S.step = @(theta, zeta, u) empirical_cloud_step(S, theta, zeta, u);
end

function cloud = build_henon_cloud(n)
a = 1.25; b = 0.28;
x = [0.1; 0.1];
burn = 400;
for i = 1:burn
    x = [1 - a*x(1)^2 + x(2); b*x(1)];
end
points = zeros(2, n);
nextPoints = zeros(2, n);
for i = 1:n
    points(:, i) = x;
    xp = [1 - a*x(1)^2 + x(2); b*x(1)];
    nextPoints(:, i) = xp;
    x = xp;
end
cloud = struct("points", points, "nextPoints", nextPoints, "a", a, "b", b);
end

function [theta, zeta] = empirical_cloud_from_state(cloud, x)
d = sum((cloud.points - x(1:2)).^2, 1);
[~, idx] = min(d);
theta = cloud.points(:, idx);
zeta = x(3);
end

function thetaPlus = empirical_cloud_next(cloud, theta)
d = sum((cloud.points - theta(:)).^2, 1);
[~, idx] = min(d);
thetaPlus = cloud.nextPoints(:, idx);
end

function [thetaPlus, zetaPlus] = empirical_cloud_step(S, theta, zeta, u)
thetaPlus = empirical_cloud_next(S.cloud, theta);
a = 1.02 + 0.08*sin(theta(1)) - 0.03*cos(theta(2));
b = 0.58 + 0.04*cos(theta(1) + theta(2));
zetaPlus = a*zeta(1) + b*u + 0.10*u*zeta(1) + 0.025*zeta(1)^2;
end

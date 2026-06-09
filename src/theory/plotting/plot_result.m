function plot_result(result, cfg)
%THEORY_PLOT_RESULT Save standard figures for one chart run.

prefix = string(result.sys.name) + "_" + string(result.structure.id);
if isfield(cfg, "massiveSeeds")
    prefix = prefix + "_seed" + string(cfg.seed);
end
outDir = result_figure_dir(result, cfg);
plot_original(result, cfg, fullfile(outDir, prefix + "_original.png"));
plot_phase(result, cfg, fullfile(outDir, prefix + "_phase.png"));
plot_convergence(result, cfg, fullfile(outDir, prefix + "_convergence.png"));
plot_control(result, cfg, fullfile(outDir, prefix + "_control.png"));
plot_certificate(result, cfg, fullfile(outDir, prefix + "_certificate.png"));
plot_theta_fields(result, cfg, fullfile(outDir, prefix + "_theta_fields.png"));
plot_structure_examples(result, cfg, fullfile(outDir, prefix + "_structure.png"));
end

function plot_original(result, cfg, outPath)
S = result.structure;
useFigureTitle = true;
if is_lorenz_equilibrium(S)
    plot_lorenz_wing_result(result, cfg, outPath, "original");
    return;
elseif is_engineering_periodic(S)
    plot_engineering_result(result, cfg, outPath, "original");
    return;
elseif is_chaotic_upo(S)
    fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1120 760]);
    plot_chaotic_upo_original(S, cfg);
elseif strcmpi(string(S.thetaDomain.type), "torus") || structure_state_dim(S) >= 4
    fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1080 560]);
    plot_torus_original(S, cfg, result);
    sgtitle("Original dynamics and invariant torus: " + string(S.name), "Interpreter", "none");
    useFigureTitle = false;
elseif is_point_domain(S) && structure_state_dim(S) == 2
    fig = figure("Visible", "off", "Color", "w", "Position", [100 100 980 720]);
    plot_local_map_geometry(S, cfg, false);
    hold on;
    draw_examples(S, result.openLoop.examples, cfg.colors.cloud, "-", 1.4);
    add_original_legend(S, cfg);
else
    fig = figure("Visible", "off", "Color", "w", "Position", [100 100 980 700]);
    plot_structure_geometry(S, cfg, true);
    hold on;
    draw_examples(S, result.openLoop.examples, cfg.colors.cloud, "-", 1.2);
    add_original_legend(S, cfg);
end
if useFigureTitle
    title("Original dynamics near invariant structure: " + string(S.name), "Interpreter", "none");
end
save_png_local(fig, outPath, cfg);
end

function plot_phase(result, cfg, outPath)
S = result.structure;
if is_surface_domain(S) || strcmpi(string(S.thetaDomain.type), "empirical_cloud")
    plot_chart_phase(result, cfg, outPath);
    return;
end
if is_point_domain(S) && structure_state_dim(S) == 2
    plot_point_phase(result, cfg, outPath);
    return;
end
if is_lorenz_equilibrium(S)
    plot_lorenz_wing_result(result, cfg, outPath, "phase");
    return;
end
if is_engineering_periodic(S)
    plot_engineering_result(result, cfg, outPath, "phase");
    return;
end
if strcmpi(string(S.thetaDomain.type), "torus") || structure_state_dim(S) >= 4
    plot_torus_phase(result, cfg, outPath);
    return;
end

fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1120 620]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");
nexttile;
plot_structure_geometry(S, cfg, false);
hold on;
draw_examples(S, result.openLoop.examples, cfg.colors.open, "--", 1.3);
draw_examples(S, result.closedLoop.examples, cfg.colors.closed, "-", 2.0);
add_phase_legend(S, cfg);
title("Open-loop and closed-loop phase portrait");

nexttile;
plot_transverse_examples(result, cfg);
title("Transverse chart trajectory");
sgtitle("Chart-atlas stabilization: " + string(S.name), "Interpreter", "none");
save_png_local(fig, outPath, cfg);
end

function plot_torus_phase(result, cfg, outPath)
S = result.structure;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1280 820]);
tiledlayout(2, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
plot_torus_plane(S, 1, cfg);
title("First rotation plane");

nexttile;
plot_torus_plane(S, 2, cfg);
title("Second rotation plane");

nexttile;
plot_zeta_plane_examples(result.openLoop, cfg.colors.open, "--", 1.4); hold on;
plot_zeta_plane_examples(result.closedLoop, cfg.colors.closed, "-", 2.0);
plot_success_circle(S.successTol, cfg);
axis equal; grid on;
xlabel("zeta_1"); ylabel("zeta_2");
safe_legend({"open loop", "closed loop", "success tol"}, "Location", "best");
title("Two-dimensional transverse chart");

nexttile;
plot_transverse_norms(result, cfg);
title("Median transverse error");

sgtitle("Quasiperiodic / torus chart: " + string(S.name), "Interpreter", "none");
save_png_local(fig, outPath, cfg);
end

function plot_point_phase(result, cfg, outPath)
S = result.structure;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1180 620]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
plot_local_map_geometry(S, cfg, true);
hold on;
draw_examples(S, result.openLoop.examples, cfg.colors.open, "--", 1.2);
draw_examples(S, result.closedLoop.examples, cfg.colors.closed, "-", 1.8);
add_phase_legend(S, cfg);
title("Local map phase portrait");

nexttile;
plot_transverse_time_examples(result, cfg);
title("Transverse coordinates over returns");
sgtitle("Point-chart stabilization: " + string(S.name), "Interpreter", "none");
save_png_local(fig, outPath, cfg);
end

function plot_chart_phase(result, cfg, outPath)
S = result.structure;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1180 620]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
plot_structure_geometry(S, cfg, true);
hold on;
draw_examples(S, result.openLoop.examples, cfg.colors.open, "--", 1.2);
draw_examples(S, result.closedLoop.examples, cfg.colors.closed, "-", 1.8);
add_phase_legend(S, cfg);
title("Open-loop and closed-loop phase portrait");

nexttile;
plot_transverse_time_examples(result, cfg);
title("Transverse error in chart coordinates");
sgtitle("Chart-atlas phase summary: " + string(S.name), "Interpreter", "none");
save_png_local(fig, outPath, cfg);
end

function plot_structure_examples(result, cfg, outPath)
S = result.structure;
if is_lorenz_equilibrium(S)
    plot_lorenz_wing_result(result, cfg, outPath, "structure");
    return;
end
if is_engineering_periodic(S)
    plot_engineering_result(result, cfg, outPath, "structure");
    return;
end
if is_chaotic_upo(S)
    fig = figure("Visible", "off", "Color", "w", "Position", [100 100 980 720]);
    plot_orbit_chart_geometry(S, cfg);
    title("UPO moving-frame chart: " + string(S.name), "Interpreter", "none");
    save_png_local(fig, outPath, cfg);
    return;
end
if strcmpi(string(S.thetaDomain.type), "torus") || structure_state_dim(S) >= 4
    fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1080 560]);
    plot_torus_original(S, cfg, []);
    sgtitle("Torus chart projections: " + string(S.name), "Interpreter", "none");
    save_png_local(fig, outPath, cfg);
    return;
end
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 880 580]);
plot_structure_geometry(S, cfg, false);
hold on;
plot_chart_guides(S, cfg);
title("Invariant structure and local chart geometry: " + string(S.name), "Interpreter", "none");
save_png_local(fig, outPath, cfg);
end

function plot_structure_geometry(S, cfg, withGuides)
if nargin < 3
    withGuides = false;
end
hold on; grid on;
if strcmpi(string(S.thetaDomain.type), "empirical_cloud")
    plot_empirical_cloud_structure(S, cfg);
    if withGuides
        plot_empirical_cloud_arrows(S, cfg);
    end
    return;
elseif is_surface_domain(S)
    plot_surface_structure(S, cfg);
elseif strcmpi(string(S.thetaDomain.type), "torus") || structure_state_dim(S) >= 4
    plot_torus_plane(S, 1, cfg);
else
    X = structure_plot_points(S, cfg);
    if size(X, 1) >= 3
        plot3(X(1, :), X(2, :), X(3, :), "-", "Color", cfg.colors.structure, "LineWidth", 2.4);
        xlabel("x_1"); ylabel("x_2"); zlabel("x_3");
        view(42, 26);
    else
        if size(X, 2) == 1
            plot(X(1, :), X(2, :), "o", "Color", cfg.colors.structure, ...
                "MarkerFaceColor", cfg.colors.structure, "MarkerSize", 7);
        else
            plot(X(1, :), X(2, :), "-", "Color", cfg.colors.structure, "LineWidth", 2.4);
        end
        xlabel("x_1"); ylabel("x_2");
        axis equal;
    end
end
if withGuides
    plot_chart_guides(S, cfg);
end
end

function plot_empirical_cloud_structure(S, cfg)
if isfield(S, "cloud") && isfield(S.cloud, "points")
    P = S.cloud.points;
else
    P = theta_sample(S.thetaDomain, min(cfg.thetaDensePlotSamples, 900));
end
scatter(P(1, :), P(2, :), 10, cfg.colors.structure, "filled", "MarkerFaceAlpha", 0.46);
xlabel("theta_1"); ylabel("theta_2");
axis equal;
end

function plot_empirical_cloud_arrows(S, cfg)
if ~isfield(S, "cloud") || ~isfield(S.cloud, "points") || ~isfield(S.cloud, "nextPoints")
    return;
end
P = S.cloud.points;
N = S.cloud.nextPoints;
idx = unique(round(linspace(1, size(P, 2), min(34, size(P, 2)))));
D = N(:, idx) - P(:, idx);
dn = vecnorm(D, 2, 1);
keep = dn > 1e-10 & isfinite(dn);
D(:, keep) = D(:, keep) ./ dn(keep) * 0.045;
quiver(P(1, idx(keep)), P(2, idx(keep)), D(1, keep), D(2, keep), 0, ...
    "Color", cfg.colors.accent, "LineWidth", 0.8, "MaxHeadSize", 1.1);
end

function tf = is_surface_domain(S)
tf = any(strcmpi(string(S.thetaDomain.type), ["box", "surface_param"]));
end

function plot_surface_structure(S, cfg)
if ~isfield(S.thetaDomain, "bounds") || isempty(S.thetaDomain.bounds)
    X = structure_plot_points(S, cfg);
    scatter3(X(1, :), X(2, :), X(3, :), 16, cfg.colors.structure, "filled", "MarkerFaceAlpha", 0.55);
    return;
end
nr = max(20, round(sqrt(max(cfg.thetaDensePlotSamples, 400))));
a1 = S.thetaDomain.bounds(1, 1); b1 = S.thetaDomain.bounds(1, 2);
a2 = S.thetaDomain.bounds(2, 1); b2 = S.thetaDomain.bounds(2, 2);
[T1, T2] = meshgrid(linspace(a1, b1, nr), linspace(a2, b2, nr));
X = zeros(size(T1)); Y = zeros(size(T1)); Z = zeros(size(T1));
for i = 1:numel(T1)
    x = S.chart.toState([T1(i); T2(i)], zeros(S.zetaDim, 1));
    X(i) = x(1); Y(i) = x(2); Z(i) = x(3);
end
surf(X, Y, Z, "FaceColor", cfg.colors.structure, "FaceAlpha", 0.16, ...
    "EdgeColor", cfg.colors.structure * 0.75 + [1 1 1] * 0.25, ...
    "EdgeAlpha", 0.25, "LineWidth", 0.35);
axis tight; view(38, 25);
xlabel("x_1"); ylabel("x_2"); zlabel("x_3");
end

function plot_chart_guides(S, cfg)
if S.zetaDim < 1 || structure_state_dim(S) < 2
    return;
end
Theta = representative_thetas(S.thetaDomain);
for i = 1:size(Theta, 2)
    theta = Theta(:, i);
    z0 = zeros(S.zetaDim, 1);
    z1 = z0; z2 = z0;
    z1(1) = -S.testRadius;
    z2(1) = S.testRadius;
    x1 = S.chart.toState(theta, z1);
    x2 = S.chart.toState(theta, z2);
    if numel(x1) >= 3
        plot3([x1(1) x2(1)], [x1(2) x2(2)], [x1(3) x2(3)], "-", ...
            "Color", cfg.colors.accent, "LineWidth", 0.9);
    else
        plot([x1(1) x2(1)], [x1(2) x2(2)], "-", "Color", cfg.colors.accent, "LineWidth", 0.9);
    end
end
end

function Theta = representative_thetas(domain)
switch lower(string(domain.type))
    case "point"
        Theta = zeros(max(domain.dim, 1), 1);
    case "circle"
        Theta = linspace(0, 2*pi, 9);
        Theta = Theta(1:end-1);
    case "interval"
        Theta = linspace(domain.bounds(1), domain.bounds(2), 7);
    case {"box", "surface_param"}
        t1 = linspace(domain.bounds(1, 1), domain.bounds(1, 2), 4);
        t2 = linspace(domain.bounds(2, 1), domain.bounds(2, 2), 4);
        [T1, T2] = meshgrid(t1, t2);
        Theta = [T1(:)'; T2(:)'];
    otherwise
        Theta = theta_sample(domain, 8);
end
end

function plot_torus_plane(S, planeIdx, cfg)
if isfield(S, "radii")
    r = S.radii(min(planeIdx, numel(S.radii)));
else
    X = structure_plot_points(S, cfg);
    cols = (2*planeIdx-1):(2*planeIdx);
    r = median(vecnorm(X(cols, :), 2, 1), "omitnan");
end
theta = linspace(0, 2*pi, max(240, cfg.thetaDensePlotSamples));
plot(r*cos(theta), r*sin(theta), "-", "Color", cfg.colors.structure, "LineWidth", 2.5);
hold on; grid on; axis equal;
lim = max(0.25, 1.25*r + S.testRadius);
xlim([-lim lim]); ylim([-lim lim]);
xlabel(sprintf("x_%d", 2*planeIdx - 1));
ylabel(sprintf("x_%d", 2*planeIdx));
end

function plot_torus_original(S, cfg, result)
if nargin < 3
    result = [];
end
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");
nexttile;
plot_torus_plane(S, 1, cfg);
hold on;
if ~isempty(result)
    draw_projected_examples(S, result.openLoop.examples, [1 2], cfg.colors.cloud, "-", 1.2);
    add_original_legend(S, cfg);
end
title("Projection to first rotation plane");
nexttile;
plot_torus_plane(S, 2, cfg);
hold on;
if ~isempty(result)
    draw_projected_examples(S, result.openLoop.examples, [3 4], cfg.colors.cloud, "-", 1.2);
    add_original_legend(S, cfg);
end
title("Projection to second rotation plane");
end

function plot_local_map_geometry(S, cfg, includeArrows)
if nargin < 3
    includeArrows = true;
end
if includeArrows
    plot_local_map_arrows(S, cfg);
    hold on;
end
center = S.chart.toState(theta_sample(S.thetaDomain, 1), zeros(S.zetaDim, 1));
r = max(S.testRadius, 0.08);
th = linspace(0, 2*pi, 160);
plot(center(1) + r*cos(th), center(2) + r*sin(th), ":", ...
    "Color", cfg.colors.structure, "LineWidth", 1.1); hold on;
plot(center(1), center(2), "o", "Color", cfg.colors.structure, ...
    "MarkerFaceColor", cfg.colors.structure, "MarkerSize", 7);
if S.zetaDim >= 2
    e1 = [r; 0]; e2 = [0; r];
    p1 = S.chart.toState(0, e1); p2 = S.chart.toState(0, -e1);
    q1 = S.chart.toState(0, e2); q2 = S.chart.toState(0, -e2);
    plot([p1(1) p2(1)], [p1(2) p2(2)], "-", "Color", cfg.colors.accent, "LineWidth", 1.5);
    plot([q1(1) q2(1)], [q1(2) q2(2)], "-", "Color", cfg.colors.accent, "LineWidth", 1.5);
end
axis equal; grid on;
lim = max(0.25, 1.8*S.testRadius);
xlim([center(1)-lim, center(1)+lim]);
ylim([center(2)-lim, center(2)+lim]);
xlabel("x_1"); ylabel("x_2");
end

function plot_local_map_arrows(S, cfg)
center = S.chart.toState(theta_sample(S.thetaDomain, 1), zeros(S.zetaDim, 1));
lim = max(0.25, 1.8*S.testRadius);
[X1, X2] = meshgrid(linspace(center(1)-lim, center(1)+lim, 15), ...
    linspace(center(2)-lim, center(2)+lim, 15));
U = nan(size(X1)); V = nan(size(X2));
for i = 1:numel(X1)
    x = [X1(i); X2(i)];
    try
        [theta, zeta] = S.chart.fromState(x);
        [thetaPlus, zetaPlus] = S.step(theta, zeta, zeros(structure_input_dim_local(S), 1));
        xp = S.chart.toState(thetaPlus, zetaPlus);
        d = xp(1:2) - x;
        dn = norm(d);
        if isfinite(dn) && dn > 1e-10
            U(i) = d(1) / dn;
            V(i) = d(2) / dn;
        end
    catch
    end
end
quiver(X1, X2, U, V, 0.34, "Color", [0.70 0.70 0.70], "LineWidth", 0.7);
end

function plot_chaotic_upo_original(S, cfg)
plot_chaotic_context(S, cfg);
hold on;
plot3(S.orbit.plotX(1, :), S.orbit.plotX(2, :), S.orbit.plotX(3, :), ...
    "-", "Color", cfg.colors.closed, "LineWidth", 2.2);
plot3(S.odeSystem.target.point(1), S.odeSystem.target.point(2), S.odeSystem.target.point(3), ...
    "o", "Color", cfg.colors.accent, "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 6);
grid on; view(35, 22);
xlabel("x_1"); ylabel("x_2"); zlabel("x_3");
safe_legend({"chaotic attractor trajectory", "selected UPO", "section point"}, "Location", "best");
end

function plot_chaotic_context(S, cfg)
if ~isfield(S, "odeSystem") || ~isfield(S.odeSystem, "chaosInit")
    return;
end
opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol);
try
    [~, Xtrans] = ode45(@(t, x) S.odeSystem.ode(t, x, 0), [0, 25], S.odeSystem.chaosInit(:), opts);
    xStart = Xtrans(end, :)';
    n = min(max(1800, cfg.chaoticContextPoints), 5200);
    [~, Xattr] = ode45(@(t, x) S.odeSystem.ode(t, x, 0), linspace(0, 80, n), xStart, opts);
    plot3(Xattr(:, 1), Xattr(:, 2), Xattr(:, 3), "-", ...
        "Color", cfg.colors.cloud, "LineWidth", 0.55);
catch
end
end

function plot_orbit_chart_geometry(S, cfg)
plot3(S.orbit.plotX(1, :), S.orbit.plotX(2, :), S.orbit.plotX(3, :), ...
    "-", "Color", cfg.colors.structure, "LineWidth", 2.3); hold on;
idx = unique(round(linspace(1, size(S.orbit.X, 2), 12)));
span = max(S.orbit.plotX, [], 2) - min(S.orbit.plotX, [], 2);
guideLen = max(1.5*S.testRadius, 0.015 * max(span));
for k = 1:numel(idx)
    i = idx(k);
    base = S.orbit.X(:, i);
    E = S.orbit.frames(:, :, i);
    a = base - guideLen*E(:, 1);
    b = base + guideLen*E(:, 1);
    c = base - guideLen*E(:, 2);
    d = base + guideLen*E(:, 2);
    plot3([a(1) b(1)], [a(2) b(2)], [a(3) b(3)], "-", "Color", cfg.colors.accent, "LineWidth", 0.9);
    plot3([c(1) d(1)], [c(2) d(2)], [c(3) d(3)], "-", "Color", cfg.colors.accent, "LineWidth", 0.9);
end
plot3(S.odeSystem.target.point(1), S.odeSystem.target.point(2), S.odeSystem.target.point(3), ...
    "o", "Color", cfg.colors.accent, "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 5);
grid on; view(35, 22);
xlabel("x_1"); ylabel("x_2"); zlabel("x_3");
end

function plot_transverse_time_examples(result, cfg)
S = result.structure;
if S.zetaDim == 1
    hOpen = plot_example_zeta_time(result.openLoop, cfg.colors.open, "--", 1.5, false); hold on;
    hClosed = plot_example_zeta_time(result.closedLoop, cfg.colors.closed, "-", 2.0, false);
    hTarget = yline(0, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
    ylabel("signed transverse coordinate zeta_k");
else
    hOpen = plot_example_zeta_time(result.openLoop, cfg.colors.open, "--", 1.5, true); hold on;
    hClosed = plot_example_zeta_time(result.closedLoop, cfg.colors.closed, "-", 2.0, true);
    hTarget = yline(result.structure.successTol, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
    ylabel("transverse error norm ||zeta_k||");
end
grid on;
xlabel("structure-map step k");
safe_legend([hOpen, hClosed, hTarget], {"open loop", "closed loop", "target"}, "Location", "best");
end

function h = plot_example_zeta_time(sim, color, lineStyle, lineWidth, useNorm)
h = plot(NaN, NaN, lineStyle, "Color", color, "LineWidth", lineWidth);
for e = 1:numel(sim.examples)
    z = sim.examples{e}.zeta;
    k = 0:(size(z, 2)-1);
    if useNorm
        y = vecnorm(z, 2, 1);
    else
        y = z(1, :);
    end
    plot(k, y, lineStyle, "Color", color, "LineWidth", lineWidth);
end
end

function plot_transverse_examples(result, cfg)
S = result.structure;
if S.zetaDim == 1
    hOpen = plot_example_zeta(result.openLoop, cfg.colors.open, "--", 1.6); hold on;
    hClosed = plot_example_zeta(result.closedLoop, cfg.colors.closed, "-", 2.0);
    hTarget = yline(0, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
    xlabel("structure-map step k"); ylabel("signed transverse coordinate zeta_k");
    safe_legend([hOpen, hClosed, hTarget], {"open loop", "closed loop", "target zeta=0"}, "Location", "best");
else
    hOpen = plot_zeta_plane_examples(result.openLoop, cfg.colors.open, "--", 1.4); hold on;
    hClosed = plot_zeta_plane_examples(result.closedLoop, cfg.colors.closed, "-", 2.0);
    plot_success_circle(S.successTol, cfg);
    axis equal;
    xlabel("zeta_1"); ylabel("zeta_2");
    safe_legend([hOpen, hClosed], {"open loop", "closed loop"}, "Location", "best");
end
grid on;
end

function h = plot_example_zeta(sim, color, lineStyle, lineWidth)
h = plot(NaN, NaN, lineStyle, "Color", color, "LineWidth", lineWidth);
for e = 1:numel(sim.examples)
    z = sim.examples{e}.zeta;
    if size(z, 1) >= 1
        k = 0:(size(z, 2)-1);
        plot(k, z(1, :), lineStyle, "Color", color, "LineWidth", lineWidth);
    end
end
end

function h = plot_zeta_plane_examples(sim, color, lineStyle, lineWidth)
h = plot(NaN, NaN, lineStyle, "Color", color, "LineWidth", lineWidth);
for e = 1:numel(sim.examples)
    z = sim.examples{e}.zeta;
    if size(z, 1) >= 2
        plot(z(1, :), z(2, :), lineStyle, "Color", color, "LineWidth", lineWidth);
    end
end
end

function plot_success_circle(r, cfg)
th = linspace(0, 2*pi, 180);
plot(r*cos(th), r*sin(th), ":", "Color", cfg.colors.structure, "LineWidth", 1.1);
plot(0, 0, "o", "Color", cfg.colors.structure, "MarkerFaceColor", cfg.colors.structure, "MarkerSize", 4);
end

function plot_transverse_norms(result, cfg)
k = 0:(size(result.closedLoop.norms, 1)-1);
openMed = median(result.openLoop.norms, 2, "omitnan");
closedMed = median(result.closedLoop.norms, 2, "omitnan");
semilogy(k, clip_log(openMed), "--", "Color", cfg.colors.open, "LineWidth", 1.6); hold on;
semilogy(k, clip_log(closedMed), "-", "Color", cfg.colors.closed, "LineWidth", 2.0);
yline(result.structure.successTol, ":", "Color", cfg.colors.structure, "LineWidth", 1.1);
grid on;
xlabel("structure-map step k");
ylabel("||zeta_k||");
safe_legend({"open loop", "closed loop", "success tol"}, "Location", "best");
end

function draw_examples(S, examples, color, lineStyle, lineWidth)
for e = 1:numel(examples)
    draw_example(S, examples{e}, color, lineStyle, lineWidth);
end
end

function draw_example(S, ex, color, lineStyle, lineWidth)
dim = min(structure_state_dim(S), 3);
X = example_states(S, ex, dim);
if dim >= 3
    plot3(X(1, :), X(2, :), X(3, :), lineStyle, "Color", color, "LineWidth", lineWidth);
else
    plot(X(1, :), X(2, :), lineStyle, "Color", color, "LineWidth", lineWidth);
end

function m = structure_input_dim_local(S)
if isfield(S, "inputDim")
    m = S.inputDim;
else
    m = 1;
end
end
end

function draw_projected_examples(S, examples, dims, color, lineStyle, lineWidth)
for e = 1:numel(examples)
    X = raw_example_states(S, examples{e}, max(dims));
    if size(X, 1) >= max(dims)
        plot(X(dims(1), :), X(dims(2), :), lineStyle, ...
            "Color", color, "LineWidth", lineWidth);
    end
end
end

function add_phase_legend(S, cfg)
if structure_state_dim(S) >= 3
    hStruct = plot3(NaN, NaN, NaN, "-", "Color", cfg.colors.structure, "LineWidth", 2.4);
    hOpen = plot3(NaN, NaN, NaN, "--", "Color", cfg.colors.open, "LineWidth", 1.5);
    hClosed = plot3(NaN, NaN, NaN, "-", "Color", cfg.colors.closed, "LineWidth", 2.0);
else
    hStruct = plot(NaN, NaN, "-", "Color", cfg.colors.structure, "LineWidth", 2.4);
    hOpen = plot(NaN, NaN, "--", "Color", cfg.colors.open, "LineWidth", 1.5);
    hClosed = plot(NaN, NaN, "-", "Color", cfg.colors.closed, "LineWidth", 2.0);
end
safe_legend([hStruct, hOpen, hClosed], {"structure", "open loop", "closed loop"}, "Location", "best");
end

function add_original_legend(S, cfg)
if structure_state_dim(S) >= 3
    hOriginal = plot3(NaN, NaN, NaN, "-", "Color", cfg.colors.cloud, "LineWidth", 1.3);
    hStruct = plot3(NaN, NaN, NaN, "-", "Color", cfg.colors.structure, "LineWidth", 2.4);
else
    hOriginal = plot(NaN, NaN, "-", "Color", cfg.colors.cloud, "LineWidth", 1.3);
    hStruct = plot(NaN, NaN, "-", "Color", cfg.colors.structure, "LineWidth", 2.4);
end
safe_legend([hOriginal, hStruct], {"original dynamics", "invariant structure"}, "Location", "best");
end

function n = structure_state_dim(S)
theta = theta_sample(S.thetaDomain, 1);
x = S.chart.toState(theta, zeros(S.zetaDim, 1));
n = numel(x);
end

function tf = is_point_domain(S)
tf = strcmpi(string(S.thetaDomain.type), "point");
end

function tf = is_chaotic_upo(S)
tf = isfield(S, "orbit") && isfield(S, "odeSystem") && ...
    strcmpi(string(S.type), "chaotic_upo_orbit");
end

function tf = is_lorenz_equilibrium(S)
tf = isfield(S, "lorenz");
end

function tf = is_engineering_periodic(S)
tf = isfield(S, "engineering");
end

function X = structure_plot_points(S, cfg)
if isfield(S, "orbit") && isfield(S.orbit, "plotX")
    X = S.orbit.plotX;
    return;
end

n = max(cfg.thetaDensePlotSamples, 600);
switch lower(string(S.thetaDomain.type))
    case "point"
        Theta = zeros(max(S.thetaDomain.dim, 1), 1);
    case "circle"
        th = linspace(0, 2*pi, n);
        Theta = th(1:end-1);
    case "interval"
        Theta = linspace(S.thetaDomain.bounds(1), S.thetaDomain.bounds(2), n);
    case "torus"
        Theta = theta_sample(S.thetaDomain, min(n, 900));
    case {"box", "surface_param"}
        Theta = theta_sample(S.thetaDomain, min(n, 900));
    otherwise
        Theta = theta_sample(S.thetaDomain, min(n, 600));
end

X = zeros(numel(S.chart.toState(Theta(:, 1), zeros(S.zetaDim, 1))), size(Theta, 2));
for i = 1:size(Theta, 2)
    X(:, i) = S.chart.toState(Theta(:, i), zeros(S.zetaDim, 1));
end
end

function draw_example_2d(S, ex, color)
X = example_states(S, ex, 2);
plot(X(1, :), X(2, :), "-", "Color", color, "LineWidth", 1.4);
end

function draw_example_3d(S, ex, color)
X = example_states(S, ex, 3);
plot3(X(1, :), X(2, :), X(3, :), "-", "Color", color, "LineWidth", 1.4);
end

function X = example_states(S, ex, dim)
n = size(ex.zeta, 2);
if n <= 1 || ~strcmpi(string(S.thetaDomain.type), "circle")
    X = raw_example_states(S, ex, dim);
    return;
end
sub = 12;
cols = {};
for k = 1:(n - 1)
    if ~all(isfinite(ex.zeta(:, k))) || ~all(isfinite(ex.zeta(:, k+1)))
        continue;
    end
    th0 = ex.theta(:, k);
    th1 = ex.theta(:, k+1);
    dz = ex.zeta(:, k+1) - ex.zeta(:, k);
    dth = atan2(sin(th1 - th0), cos(th1 - th0));
    for j = 0:(sub - 1)
        a = j / sub;
        theta = theta_wrap(S.thetaDomain, th0 + a*dth);
        zeta = ex.zeta(:, k) + a*dz;
        x = S.chart.toState(theta, zeta);
        if numel(x) >= dim
            cols{end+1} = x(1:dim); %#ok<AGROW>
        end
    end
end
if all(isfinite(ex.zeta(:, end)))
    x = S.chart.toState(ex.theta(:, end), ex.zeta(:, end));
    if numel(x) >= dim
        cols{end+1} = x(1:dim); %#ok<AGROW>
    end
end
if isempty(cols)
    X = raw_example_states(S, ex, dim);
else
    X = [cols{:}];
end
end

function X = raw_example_states(S, ex, dim)
n = size(ex.zeta, 2);
X = nan(dim, n);
for k = 1:n
    if all(isfinite(ex.zeta(:, k)))
        x = S.chart.toState(ex.theta(:, k), ex.zeta(:, k));
        if numel(x) >= dim
            X(:, k) = x(1:dim);
        end
    end
end
end

function y = clip_log(x)
y = max(x, 1e-10);
end

function save_png_local(fig, outPath, cfg)
ensure_dir(fileparts(char(outPath)));
try
    exportgraphics(fig, char(outPath), "Resolution", cfg.theoryPlotDpi);
catch
    print(fig, char(outPath), "-dpng", ["-r" num2str(cfg.theoryPlotDpi)]);
end
close(fig);
end

function safe_legend(varargin)
try
    legend(varargin{:});
catch
end
end

function outDir = result_figure_dir(result, cfg)
typeName = sanitize_path_part(result.structure.type);
systemName = sanitize_path_part(result.sys.name);
outDir = fullfile(cfg.figureDir, char(typeName), char(systemName));
ensure_dir(outDir);
end

function part = sanitize_path_part(value)
part = regexprep(string(value), "[^A-Za-z0-9_\-]+", "_");
if strlength(part) == 0
    part = "uncategorized";
end
end

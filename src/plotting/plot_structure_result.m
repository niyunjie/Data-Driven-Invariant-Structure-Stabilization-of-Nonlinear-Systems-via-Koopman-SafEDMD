function plot_structure_result(result, cfg)
%PLOT_STRUCTURE_RESULT Save cycle-style figures for one structure system.

sys = result.system;
figDir = fullfile(cfg.figureDir, sys.category);
ensure_dir(figDir);
prefix = fullfile(figDir, sys.name);

plot_original(result, cfg, string(prefix) + "_original.png");
plot_phase(result, cfg, string(prefix) + "_phase.png");
plot_convergence(result, cfg, string(prefix) + "_convergence.png");
plot_control(result, cfg, string(prefix) + "_control.png");
plot_radius_sweep(result, cfg, string(prefix) + "_radius_sweep.png");
plot_dictionary(result, cfg, string(prefix) + "_dictionary.png");
plot_certificate(result, cfg, string(prefix) + "_certificate.png");
end

function plot_original(result, cfg, outPath)
sys = result.system;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 980 720]);
if strcmpi(sys.category, "chaotic_upo") && isfield(sys, "chaosInit")
    plot_chaotic_context(sys, cfg);
elseif strcmpi(string(sys.category), "quasiperiodic_tori")
    plot_torus_original(sys, cfg);
    save_png(fig, outPath, cfg);
    return;
elseif strcmpi(string(sys.category), "slow_manifolds")
    plot_slow_manifold_original(sys, cfg);
    save_png(fig, outPath, cfg);
    return;
else
    X = structure_curve(sys, cfg);
    plot_structure_geometry(sys, X, cfg, true);
    hold on;
    if ~is_surface_structure(sys) && ~strcmpi(string(sys.category), "discrete_invariant_sets")
        plot_context_trajs(sys, cfg);
    end
    plot_structure_trace(sys, X, cfg, 2.8);
end
title("Nominal invariant structure: " + string(sys.label));
apply_plot_window(sys);
save_png(fig, outPath, cfg);
end

function plot_phase(result, cfg, outPath)
sys = result.system;
if is_surface_structure(sys)
    plot_surface_phase(result, cfg, outPath);
    return;
elseif strcmpi(string(sys.category), "equilibria")
    plot_equilibrium_phase(result, cfg, outPath);
    return;
elseif strcmpi(string(sys.category), "quasiperiodic_tori")
    plot_torus_phase(result, cfg, outPath);
    return;
elseif strcmpi(string(sys.category), "slow_manifolds")
    plot_slow_manifold_phase(result, cfg, outPath);
    return;
elseif strcmpi(string(sys.name), "stable_manifold_line")
    plot_line_chart_phase(result, cfg, outPath);
    return;
elseif strcmpi(string(sys.name), "saddle_boundary")
    plot_boundary_chart_phase(result, cfg, outPath);
    return;
elseif strcmpi(string(sys.name), "center_manifold_cubic")
    plot_center_manifold_chart_phase(result, cfg, outPath);
    return;
elseif strcmpi(string(sys.category), "discrete_invariant_sets")
    plot_discrete_curve_phase(result, cfg, outPath);
    return;
elseif strcmpi(string(sys.name), "underactuated_surface_challenge")
    plot_underactuated_surface_phase(result, cfg, outPath);
    return;
end
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 980 720]);
X = structure_curve(sys, cfg);
plot_structure_geometry(sys, X, cfg, false);
hold on;
plot_example_trajs(sys, result.openLoop, cfg.colors.open, "--", 1.35);
plot_example_trajs(sys, result.closedLoop, cfg.colors.closed, "-", 2.15);
title("Open-loop and closed-loop trajectories: " + string(sys.label));
if sys.n == 3
    hStruct = plot3(NaN, NaN, NaN, "-", "Color", cfg.colors.structure, "LineWidth", 2.1);
    hOpen = plot3(NaN, NaN, NaN, "--", "Color", cfg.colors.open, "LineWidth", 1.8);
    hClosed = plot3(NaN, NaN, NaN, "-", "Color", cfg.colors.closed, "LineWidth", 2.6);
else
    hStruct = plot(NaN, NaN, "-", "Color", cfg.colors.structure, "LineWidth", 2.1);
    hOpen = plot(NaN, NaN, "--", "Color", cfg.colors.open, "LineWidth", 1.8);
    hClosed = plot(NaN, NaN, "-", "Color", cfg.colors.closed, "LineWidth", 2.6);
end
legend([hStruct, hOpen, hClosed], ["structure", "open loop", "closed loop"], "Location", "northeast");
apply_plot_window(sys);
save_png(fig, outPath, cfg);
end

function plot_equilibrium_phase(result, cfg, outPath)
sys = result.system;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1120 560]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
plot_equilibrium_vector_field(sys, cfg);
hold on;
plot_equilibrium_examples(sys, result.openLoop, cfg.colors.open, "--", 1.35, 2);
plot_equilibrium_examples(sys, result.closedLoop, cfg.colors.closed, "-", 2.0, 2);
plot(0, 0, "o", "Color", cfg.colors.structure, ...
    "MarkerFaceColor", cfg.colors.structure, "MarkerSize", 7);
plot_local_radius(sys, cfg);
axis equal; grid on;
lim = max(0.24, 1.35 * sys.testRadius);
xlim([-lim lim]); ylim([-lim lim]);
xlabel("x_1"); ylabel("x_2");
title("Local equilibrium phase portrait");
hTarget = plot(NaN, NaN, "o", "Color", cfg.colors.structure, ...
    "MarkerFaceColor", cfg.colors.structure, "MarkerSize", 7);
hOpen = plot(NaN, NaN, "--", "Color", cfg.colors.open, "LineWidth", 1.8);
hClosed = plot(NaN, NaN, "-", "Color", cfg.colors.closed, "LineWidth", 2.4);
legend([hTarget, hOpen, hClosed], ["equilibrium", "open loop", "closed loop"], ...
    "Location", "best");

nexttile;
k = 0:sys.nSteps;
openMed = robust_median(result.openLoop.norms, 2);
closedMed = robust_median(result.closedLoop.norms, 2);
closedP25 = robust_percentile(result.closedLoop.norms, 25, 2);
closedP75 = robust_percentile(result.closedLoop.norms, 75, 2);
hBand = fill([k, fliplr(k)], [closedP25', fliplr(closedP75')], ...
    cfg.colors.closed, "FaceAlpha", 0.13, "EdgeColor", "none");
hold on;
hOpen = plot(k, openMed, "--", "Color", cfg.colors.open, "LineWidth", 1.8);
hClosed = plot(k, closedMed, "-", "Color", cfg.colors.closed, "LineWidth", 2.2);
hTarget = yline(sys.successTol, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
grid on;
xlabel("structure-map step k");
ylabel("median state error ||zeta_k|| = ||x_k||");
legend([hOpen, hBand, hClosed, hTarget], ...
    ["open loop median", "closed loop IQR", "closed loop median", "success tol"], ...
    "Location", "best");
title("Equilibrium error summary");

save_png(fig, outPath, cfg);
end

function plot_torus_phase(result, cfg, outPath)
sys = result.system;
X = structure_curve(sys, cfg);
r1 = median(vecnorm(X(:, 1:2), 2, 2));
r2 = median(vecnorm(X(:, 3:4), 2, 2));

fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1280 860]);
tiledlayout(2, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
plot_torus_rotation_plane(r1, sys.testRadius, cfg, "first rotation plane (x_1,x_2)");
xlabel("x_1"); ylabel("x_2");

nexttile;
plot_torus_rotation_plane(r2, sys.testRadius, cfg, "second rotation plane (x_3,x_4)");
xlabel("x_3"); ylabel("x_4");

nexttile;
hOpen = plot_zeta_plane_examples(result.openLoop, cfg.colors.open, "--", 1.7, 4);
hold on;
hClosed = plot_zeta_plane_examples(result.closedLoop, cfg.colors.closed, "-", 2.0, 4);
theta = linspace(0, 2*pi, 160);
plot(sys.successTol * cos(theta), sys.successTol * sin(theta), ":", ...
    "Color", cfg.colors.structure, "LineWidth", 1.1);
plot(0, 0, "o", "Color", cfg.colors.structure, ...
    "MarkerFaceColor", cfg.colors.structure, "MarkerSize", 5);
axis equal; grid on;
lim = max(sys.testRadius * 1.15, sys.successTol * 3);
xlim([-lim lim]); ylim([-lim lim]);
xlabel("zeta_1 = ||(x_1,x_2)|| - r_1");
ylabel("zeta_2 = ||(x_3,x_4)|| - r_2");
legend([hOpen, hClosed], ["open loop", "closed loop"], "Location", "best");
title("Two-radius transverse chart");

nexttile;
plot_torus_winding(X);

save_png(fig, outPath, cfg);
end

function plot_torus_original(sys, cfg)
X = structure_curve(sys, cfg);
r1 = median(vecnorm(X(:, 1:2), 2, 2));
r2 = median(vecnorm(X(:, 3:4), 2, 2));
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
plot_torus_nominal_plane(r1, cfg.colors.structure, "nominal circle in (x_1,x_2)");
xlabel("x_1"); ylabel("x_2");

nexttile;
plot_torus_nominal_plane(r2, cfg.colors.structure, "nominal circle in (x_3,x_4)");
xlabel("x_3"); ylabel("x_4");
sgtitle("Nominal invariant structure: " + string(sys.label));
end

function plot_torus_nominal_plane(radius, color, titleText)
theta = linspace(0, 2*pi, 240);
plot(radius * cos(theta), radius * sin(theta), "-", "Color", color, "LineWidth", 2.6);
axis equal; grid on;
lim = radius * 1.35;
xlim([-lim lim]); ylim([-lim lim]);
title(titleText);
end

function plot_discrete_curve_phase(result, cfg, outPath)
sys = result.system;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1120 560]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
X = structure_curve(sys, cfg);
plot(X(:, 1), X(:, 2), "-", "Color", cfg.colors.structure, "LineWidth", 2.8);
hold on;
plot([1 1 + sys.testRadius], [0 0], "-", "Color", cfg.colors.accent, "LineWidth", 2.0);
plot(1, 0, "o", "Color", cfg.colors.accent, "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 5);
text(1.02, 0.08, "local radial chart", "Color", cfg.colors.accent);
axis equal; grid on;
xlabel("x_1"); ylabel("x_2");
title("Discrete invariant curve geometry");

nexttile;
hOpen = plot_example_zeta(result.openLoop, cfg.colors.open, "--", 1.8, sys);
hold on;
hClosed = plot_example_zeta(result.closedLoop, cfg.colors.closed, "-", 2.2, sys);
hTarget = yline(0, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
grid on;
xlabel("map iterate k");
ylabel("signed radial coordinate zeta_k = ||x_k|| - 1");
legend([hOpen, hClosed, hTarget], ["open loop", "closed loop", "target zeta=0"], "Location", "best");
title("Discrete transverse chart trajectory");

save_png(fig, outPath, cfg);
end

function plot_center_manifold_chart_phase(result, cfg, outPath)
sys = result.system;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1120 560]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
X = structure_curve(sys, cfg);
plot(X(:, 1), X(:, 2), "-", "Color", cfg.colors.structure, "LineWidth", 2.8);
hold on;
plot([0 0], [-sys.testRadius sys.testRadius], "-", "Color", cfg.colors.accent, "LineWidth", 2.0);
plot(0, 0, "o", "Color", cfg.colors.accent, "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 5);
text(0.03, sys.testRadius * 0.7, "local transverse chart", "Color", cfg.colors.accent);
axis equal; grid on;
xlabel("x_1"); ylabel("x_2");
title("Center-manifold geometry");
apply_plot_window(sys);

nexttile;
hOpen = plot_example_zeta(result.openLoop, cfg.colors.open, "--", 1.8, sys);
hold on;
hClosed = plot_example_zeta(result.closedLoop, cfg.colors.closed, "-", 2.2, sys);
hTarget = yline(0, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
grid on;
xlabel("structure-map step k");
ylabel("signed transverse coordinate zeta_k = x_2 - x_1^3");
legend([hOpen, hClosed, hTarget], ["open loop", "closed loop", "target zeta=0"], "Location", "best");
title("Transverse chart trajectory");

save_png(fig, outPath, cfg);
end

function plot_boundary_chart_phase(result, cfg, outPath)
sys = result.system;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1120 560]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
X = structure_curve(sys, cfg);
plot(X(:, 1), X(:, 2), "-", "Color", cfg.colors.structure, "LineWidth", 2.8);
hold on;
plot([-sys.testRadius sys.testRadius], [0 0], "-", "Color", cfg.colors.accent, "LineWidth", 2.0);
plot(0, 0, "o", "Color", cfg.colors.accent, "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 5);
text(sys.testRadius * 0.18, 0.08, "local transverse chart", "Color", cfg.colors.accent);
axis equal; grid on;
xlabel("x_1"); ylabel("x_2");
title("Basin-boundary geometry");

nexttile;
hOpen = plot_example_zeta(result.openLoop, cfg.colors.open, "--", 1.8, sys);
hold on;
hClosed = plot_example_zeta(result.closedLoop, cfg.colors.closed, "-", 2.2, sys);
hTarget = yline(0, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
grid on;
xlabel("structure-map step k");
ylabel("signed transverse coordinate zeta_k = x_1");
legend([hOpen, hClosed, hTarget], ["open loop", "closed loop", "target zeta=0"], "Location", "best");
title("Transverse chart trajectory");

save_png(fig, outPath, cfg);
end

function plot_line_chart_phase(result, cfg, outPath)
sys = result.system;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1120 560]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
X = structure_curve(sys, cfg);
plot(X(:, 1), X(:, 2), "-", "Color", cfg.colors.structure, "LineWidth", 2.8);
hold on;
plot([0 0], [-sys.testRadius sys.testRadius], "-", "Color", cfg.colors.accent, "LineWidth", 2.0);
plot(0, 0, "o", "Color", cfg.colors.accent, "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 5);
text(0.04, sys.testRadius * 0.7, "local normal chart", "Color", cfg.colors.accent);
axis equal; grid on;
xlabel("x_1"); ylabel("x_2");
title("Local chart geometry");

nexttile;
hOpen = plot_example_zeta(result.openLoop, cfg.colors.open, "--", 1.8, sys);
hold on;
hClosed = plot_example_zeta(result.closedLoop, cfg.colors.closed, "-", 2.2, sys);
hTarget = yline(0, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
grid on;
xlabel("structure-map step k");
ylabel("signed transverse coordinate zeta_k = x_2");
legend([hOpen, hClosed, hTarget], ["open loop", "closed loop", "target zeta=0"], "Location", "best");
title("Transverse chart trajectory");

save_png(fig, outPath, cfg);
end

function plot_slow_manifold_phase(result, cfg, outPath)
sys = result.system;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1180 600]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
if sys.n == 3
    plot_slow_surface_geometry(sys, cfg);
else
    plot_slow_curve_geometry(sys, cfg);
end

nexttile;
hOpen = plot_example_zeta(result.openLoop, cfg.colors.open, "--", 1.8, sys);
hold on;
hClosed = plot_example_zeta(result.closedLoop, cfg.colors.closed, "-", 2.2, sys);
hTarget = yline(0, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
grid on;
xlabel("structure-map step k");
ylabel(slow_manifold_zeta_label(sys));
legend([hOpen, hClosed, hTarget], ["open loop", "closed loop", "target zeta=0"], ...
    "Location", "best");
title("Normal chart trajectory");

save_png(fig, outPath, cfg);
end

function plot_slow_manifold_original(sys, cfg)
if sys.n == 3
    plot_slow_surface_geometry(sys, cfg);
else
    plot_slow_curve_original(sys, cfg);
end
title("Nominal invariant structure: " + string(sys.label));
end

function plot_slow_curve_original(sys, cfg)
X = structure_curve(sys, cfg);
plot(X(:, 1), X(:, 2), "-", "Color", cfg.colors.structure, "LineWidth", 2.9);
hold on;
plot_slow_normal_guides(sys, cfg);
axis equal; grid on;
xlabel("x_1"); ylabel("x_2");
apply_plot_window(sys);
end

function plot_slow_normal_guides(sys, cfg)
if isfield(sys, "plotWindow") && numel(sys.plotWindow) == 4
    xsAll = linspace(sys.plotWindow(1), sys.plotWindow(2), 7);
    xs = xsAll(2:end-1);
else
    xs = linspace(-0.25, 0.25, 5);
end
guideLen = min(0.10, 0.55 * sys.testRadius);
guideColor = [0.72 0.77 0.83];
for i = 1:numel(xs)
    x = xs(i);
    h = -sys.chart.fromState([x; 0]);
    plot([x x], [h - guideLen h + guideLen], "-", ...
        "Color", guideColor, "LineWidth", 0.7);
    quiver(x, h + guideLen, 0, -0.38 * guideLen, 0, ...
        "Color", guideColor, "LineWidth", 0.7, "MaxHeadSize", 1.1);
    quiver(x, h - guideLen, 0, 0.38 * guideLen, 0, ...
        "Color", guideColor, "LineWidth", 0.7, "MaxHeadSize", 1.1);
end
base = sys.chart.toState(0);
zMinus = sys.chart.toState(-sys.testRadius);
zPlus = sys.chart.toState(sys.testRadius);
plot([zMinus(1) zPlus(1)], [zMinus(2) zPlus(2)], "-", ...
    "Color", cfg.colors.accent, "LineWidth", 1.8);
plot(base(1), base(2), "o", "Color", cfg.colors.accent, ...
    "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 5);
text(base(1) + 0.02, base(2) + 0.55 * sys.testRadius, ...
    "local normal chart", "Color", cfg.colors.accent);
end

function plot_slow_curve_geometry(sys, cfg)
X = structure_curve(sys, cfg);
plot(X(:, 1), X(:, 2), "-", "Color", cfg.colors.structure, "LineWidth", 2.8);
hold on;
base = sys.chart.toState(0);
zMinus = sys.chart.toState(-sys.testRadius);
zPlus = sys.chart.toState(sys.testRadius);
plot([zMinus(1) zPlus(1)], [zMinus(2) zPlus(2)], "-", ...
    "Color", cfg.colors.accent, "LineWidth", 2.0);
plot(base(1), base(2), "o", "Color", cfg.colors.accent, ...
    "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 5);
text(base(1) + 0.02, base(2) + 0.55 * sys.testRadius, ...
    "local normal chart", "Color", cfg.colors.accent);
axis equal; grid on;
xlabel("x_1"); ylabel("x_2");
title("Slow-manifold geometry");
apply_plot_window(sys);
end

function plot_slow_surface_geometry(sys, cfg)
lim = 1.15;
[X1, X2] = meshgrid(linspace(-lim, lim, 24), linspace(-lim, lim, 24));
Z = zeros(size(X1));
for i = 1:numel(X1)
    Z(i) = -sys.chart.fromState([X1(i); X2(i); 0]);
end
surf(X1, X2, Z, "FaceColor", cfg.colors.structure, "FaceAlpha", 0.14, ...
    "EdgeColor", cfg.colors.structure * 0.78 + [1 1 1] * 0.22, ...
    "EdgeAlpha", 0.22, "LineWidth", 0.35);
hold on;
base = sys.chart.toState(0);
zMinus = sys.chart.toState(-sys.testRadius);
zPlus = sys.chart.toState(sys.testRadius);
plot3([zMinus(1) zPlus(1)], [zMinus(2) zPlus(2)], [zMinus(3) zPlus(3)], "-", ...
    "Color", cfg.colors.accent, "LineWidth", 2.0);
plot3(base(1), base(2), base(3), "o", "Color", cfg.colors.accent, ...
    "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 5);
text(base(1) + 0.05, base(2), base(3) + 0.12, "local normal chart", ...
    "Color", cfg.colors.accent);
grid on; axis tight; view(35, 24);
xlabel("x_1"); ylabel("x_2"); zlabel("x_3");
title("Slow-manifold surface geometry");
end

function label = slow_manifold_zeta_label(sys)
switch string(sys.name)
    case "slow_manifold_parabola"
        label = "signed normal coordinate zeta_k = x_2 - x_1^2";
    case "slow_manifold_sine"
        label = "signed normal coordinate zeta_k = x_2 - sin(x_1)";
    case "fold_slow_manifold_challenge"
        label = "signed normal coordinate zeta_k = x_2 - x_1^2 + 0.45 x_1^4";
    case "slow_manifold_3d"
        label = "signed normal coordinate zeta_k = x_3 - h(x_1,x_2)";
    otherwise
        label = "signed normal coordinate zeta_k";
end
end

function plot_underactuated_surface_phase(result, cfg, outPath)
sys = result.system;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1280 600]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
X = structure_curve(sys, cfg);
plot(X(:, 1), X(:, 2), "-", "Color", cfg.colors.structure, "LineWidth", 2.6);
hold on;
plot(0, 0, "o", "Color", cfg.colors.accent, "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 5);
text(0.08, 0.03, "local chart base: x_3=x_4=0", "Color", cfg.colors.accent);
grid on; axis equal;
xlabel("internal coordinate x_1");
ylabel("internal coordinate x_2");
title("Invariant surface projection");

nexttile;
hOpen = plot_example_zeta_norm(result.openLoop, cfg.colors.open, "--", 1.8);
hold on;
hClosed = plot_example_zeta_norm(result.closedLoop, cfg.colors.closed, "-", 2.2);
hTarget = yline(0, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
grid on;
xlabel("structure-map step k");
ylabel("transverse error norm ||zeta_k||, zeta=[x_3,x_4]");
legend([hOpen, hClosed, hTarget], ["open loop", "closed loop", "target zeta=0"], "Location", "best");
title("Two-normal transverse error");

save_png(fig, outPath, cfg);
end

function plot_surface_phase(result, cfg, outPath)
sys = result.system;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1180 620]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
X = structure_curve(sys, cfg);
plot_structure_geometry(sys, X, cfg, false);
hold on;
plot_surface_anchor(sys, cfg);
title("Local chart geometry");

nexttile;
hOpen = plot_example_zeta(result.openLoop, cfg.colors.open, "--", 1.8, sys);
hold on;
hClosed = plot_example_zeta(result.closedLoop, cfg.colors.closed, "-", 2.2, sys);
hTarget = yline(0, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
grid on;
xlabel("structure-map step k");
if sys.q == 1
    ylabel("signed transverse coordinate zeta_k");
else
    ylabel("transverse coordinates zeta_k");
end
legend([hOpen, hClosed, hTarget], ["open loop", "closed loop", "target zeta=0"], "Location", "best");
title("Transverse chart trajectory");

save_png(fig, outPath, cfg);
end

function plot_surface_anchor(sys, cfg)
switch string(sys.name)
    case "invariant_sphere"
        plot3([1 1.18], [0 0], [0 0], "-", "Color", cfg.colors.accent, "LineWidth", 2.0);
        plot3(1, 0, 0, "o", "Color", cfg.colors.accent, "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 5);
        text(1.19, 0, 0, "local radial chart", "Color", cfg.colors.accent);
    case "invariant_plane_3d"
        plot3([0.75 0.75], [0 0], [0 0.18], "-", "Color", cfg.colors.accent, "LineWidth", 2.0);
        plot3(0.75, 0, 0, "o", "Color", cfg.colors.accent, "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 5);
        text(0.76, 0, 0.2, "local normal chart", "Color", cfg.colors.accent);
    case "invariant_cylinder_surface"
        plot3([1 1.18], [0 0], [0 0], "-", "Color", cfg.colors.accent, "LineWidth", 2.0);
        plot3(1, 0, 0, "o", "Color", cfg.colors.accent, "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 5);
        text(1.19, 0, 0, "local radial chart", "Color", cfg.colors.accent);
end
end

function hFirst = plot_example_zeta_norm(sim, color, style, lw)
hFirst = gobjects(1);
examples = {};
if isstruct(sim) && isfield(sim, "examples") && ~isempty(sim.examples)
    examples = sim.examples;
elseif isstruct(sim) && isfield(sim, "example") && ~isempty(sim.example)
    examples = {sim.example};
end
maxExamples = min(numel(examples), 4);
for e = 1:maxExamples
    Z = examples{e}.zeta;
    k = 0:(size(Z, 2) - 1);
    y = vecnorm(Z, 2, 1);
    h = plot(k, y, style, "Color", color, "LineWidth", lw);
    if ~isgraphics(hFirst)
        hFirst = h;
    end
end
if ~isgraphics(hFirst)
    hFirst = plot(NaN, NaN, style, "Color", color, "LineWidth", lw);
end
end

function hFirst = plot_example_zeta(sim, color, style, lw, sys)
hFirst = gobjects(1);
examples = {};
if isstruct(sim) && isfield(sim, "examples") && ~isempty(sim.examples)
    examples = sim.examples;
elseif isstruct(sim) && isfield(sim, "example") && ~isempty(sim.example)
    examples = {sim.example};
end
maxExamples = min(numel(examples), 4);
for e = 1:maxExamples
    Z = examples{e}.zeta;
    k = 0:(size(Z, 2) - 1);
    if sys.q == 1
        y = Z(1, :);
        h = plot(k, y, style, "Color", color, "LineWidth", lw);
        if ~isgraphics(hFirst)
            hFirst = h;
        end
    else
        for j = 1:sys.q
            h = plot(k, Z(j, :), style, "Color", color, "LineWidth", max(1.0, lw - 0.25));
            if ~isgraphics(hFirst)
                hFirst = h;
            end
        end
    end
end
if ~isgraphics(hFirst)
    hFirst = plot(NaN, NaN, style, "Color", color, "LineWidth", lw);
end
end

function plot_convergence(result, cfg, outPath)
sys = result.system;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 980 690]);
k = 0:sys.nSteps;
openMed = robust_median(result.openLoop.norms, 2);
closedMed = robust_median(result.closedLoop.norms, 2);
closedP25 = robust_percentile(result.closedLoop.norms, 25, 2);
closedP75 = robust_percentile(result.closedLoop.norms, 75, 2);

semilogy(k, clip_log(openMed), "--", "Color", cfg.colors.open, "LineWidth", 1.8); hold on;
fill([k, fliplr(k)], [clip_log(closedP25)', fliplr(clip_log(closedP75)')], ...
    cfg.colors.closed, "FaceAlpha", 0.13, "EdgeColor", "none");
semilogy(k, clip_log(closedMed), "-", "Color", cfg.colors.closed, "LineWidth", 2.3);
grid on;
xlabel("structure-map step k");
ylabel("median ||zeta_k||");
legend(["open loop", "closed loop IQR", "closed loop"], "Location", "best");
title("Transverse convergence: " + string(sys.label));
save_png(fig, outPath, cfg);
end

function plot_control(result, cfg, outPath)
sys = result.system;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 900 520]);
k = 1:sys.nSteps;
U = result.closedLoop.controls;
med = robust_median(abs(U), 2);
p25 = robust_percentile(abs(U), 25, 2);
p75 = robust_percentile(abs(U), 75, 2);
fill([k, fliplr(k)], [p25', fliplr(p75')], cfg.colors.closed, ...
    "FaceAlpha", 0.13, "EdgeColor", "none"); hold on;
plot(k, med, "-", "Color", cfg.colors.closed, "LineWidth", 2.2);
yline(cfg.vClip, ":", "Color", cfg.colors.open, "LineWidth", 1.2);
grid on;
xlabel("structure-map step k");
ylabel("normalized control |v_k|");
legend(["IQR", "median", "clip"], "Location", "best");
title("Structure feedback effort: " + string(sys.label));
save_png(fig, outPath, cfg);
end

function plot_radius_sweep(result, cfg, outPath)
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 980 600]);
s = result.radiusSweep;
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");
nexttile;
plot(s.radii, s.openSuccess, "o--", "Color", cfg.colors.open, "LineWidth", 1.7); hold on;
plot(s.radii, s.closedSuccess, "s-", "Color", cfg.colors.closed, "LineWidth", 2.1);
ylim([-0.03 1.05]); grid on;
xlabel("initial transverse radius");
ylabel("success rate");
legend(["open loop", "closed loop"], "Location", "best");
title("Local attraction success");
nexttile;
semilogy(s.radii, clip_log(s.openFinal), "o--", "Color", cfg.colors.open, "LineWidth", 1.7); hold on;
semilogy(s.radii, clip_log(s.closedFinal), "s-", "Color", cfg.colors.closed, "LineWidth", 2.1);
grid on;
xlabel("initial transverse radius");
ylabel("median final ||zeta||");
title("Final transverse error");
save_png(fig, outPath, cfg);
end

function plot_dictionary(result, cfg, outPath)
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 980 640]);
n = numel(result.candidateResults);
labels = strings(1, n);
rmse = nan(1, n);
succ = nan(1, n);
rho = nan(1, n);
schur = nan(1, n);
for i = 1:n
    c = result.candidateResults{i};
    labels(i) = string(c.candidate.label);
    rmse(i) = c.validation.zetaRmse;
    succ(i) = c.selection.successRate;
    rho(i) = c.theory.rhoAK;
    schur(i) = double(c.theory.isSchur);
end
tiledlayout(2, 1, "Padding", "compact", "TileSpacing", "compact");
nexttile;
bar(rmse, "FaceColor", cfg.colors.structure);
set(gca, "XTick", 1:n, "XTickLabel", labels);
xtickangle(25); grid on;
ylabel("validation RMSE");
nexttile;
yyaxis left;
bar(succ, 0.55, "FaceColor", cfg.colors.closed);
ylabel("screen success"); ylim([0 1.05]);
yyaxis right;
plot(1:n, rho, "o-", "Color", cfg.colors.open, "LineWidth", 1.4); hold on;
plot(1:n, schur, "k*", "MarkerSize", 7);
ylabel("rho(A_K)");
set(gca, "XTick", 1:n, "XTickLabel", labels);
xtickangle(25); grid on;
title("Dictionary and certificate screening");
save_png(fig, outPath, cfg);
end

function plot_certificate(result, cfg, outPath)
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1030 610]);
c = result.certificate;
t = result.selected.theory;
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");
nexttile;
scatter(c.bound, c.rNorm, 18, "filled", "MarkerFaceColor", cfg.colors.structure, "MarkerFaceAlpha", 0.5);
hold on;
lim = max([c.bound(:); c.rNorm(:); 1e-10]);
plot([0 lim], [0 lim], "k-", "LineWidth", 1.2);
axis equal; xlim([0 lim]); ylim([0 lim]); grid on;
xlabel("certificate bound");
ylabel("observed ||r||");
title(sprintf("Residual coverage %.3f", c.coverage));
nexttile;
bar([t.rhoAK, t.cbarK, t.epsRho, t.smallGainMargin, result.onStructureControlMax], ...
    "FaceColor", [0.30 0.40 0.54]);
grid on;
set(gca, "XTickLabel", ["rho(A_K)", "c_K", "epsilon", "margin", "u on M"]);
xtickangle(20);
title(sprintf("Schur: %d, common P: %d", t.isSchur, t.commonP));
save_png(fig, outPath, cfg);
end

function X = structure_curve(sys, cfg)
if ~isempty(sys.structureTrajectory)
    X = sys.structureTrajectory(cfg);
else
    X = sys.chart.toState(zeros(sys.q, 1))';
end
end

function plot_structure_geometry(sys, X, cfg, includeContext)
if sys.n == 2
    if includeContext
        plot_vector_field(sys, X, cfg);
        hold on;
    end
    plot_structure_trace(sys, X, cfg, 2.5);
    axis equal; grid on; xlabel("x_1"); ylabel("x_2");
elseif sys.n == 3
    plottedSurface = plot_structure_surface(sys, cfg);
    hold on;
    if ~plottedSurface
        plot_structure_trace(sys, X, cfg, 2.1);
    else
        plot_structure_trace(sys, X, cfg, 1.8);
    end
    hold on; grid on; xlabel("x_1"); ylabel("x_2"); zlabel("x_3"); view(35, 22);
elseif sys.n == 4
    tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");
    nexttile; plot(X(:, 1), X(:, 2), "-", "Color", cfg.colors.structure, "LineWidth", 1.7);
    axis equal; grid on; xlabel("x_1"); ylabel("x_2");
    nexttile; plot(X(:, 3), X(:, 4), "-", "Color", cfg.colors.structure, "LineWidth", 1.7);
    axis equal; grid on; xlabel("x_3"); ylabel("x_4");
end
end

function tf = is_surface_structure(sys)
tf = any(strcmpi(string(sys.structureSubtype), ...
    ["invariant_sphere", "invariant_plane", "invariant_cylinder"]));
end

function plotted = plot_structure_surface(sys, cfg)
plotted = false;
name = string(sys.name);
surfaceColor = cfg.colors.structure;
edgeColor = surfaceColor * 0.78 + [1 1 1] * 0.22;
switch name
    case "invariant_sphere"
        [X, Y, Z] = sphere(24);
        surf(X, Y, Z, "FaceColor", surfaceColor, "FaceAlpha", 0.12, ...
            "EdgeColor", "none");
        axis equal;
        plotted = true;
    case "invariant_plane_3d"
        lim = 1.1;
        [X, Y] = meshgrid(linspace(-lim, lim, 18), linspace(-lim, lim, 18));
        Z = zeros(size(X));
        surf(X, Y, Z, "FaceColor", surfaceColor, "FaceAlpha", 0.13, ...
            "EdgeColor", edgeColor, "EdgeAlpha", 0.24, "LineWidth", 0.35);
        axis equal;
        plotted = true;
    case "invariant_cylinder_surface"
        [Theta, Z] = meshgrid(linspace(0, 2*pi, 32), linspace(-1, 1, 14));
        X = cos(Theta);
        Y = sin(Theta);
        surf(X, Y, Z, "FaceColor", surfaceColor, "FaceAlpha", 0.12, ...
            "EdgeColor", "none");
        axis equal;
        plotted = true;
end
end

function plot_structure_trace(sys, X, cfg, lw)
if isempty(X)
    return;
end
if is_degenerate_curve(X)
    if sys.n == 2
        plot(X(1, 1), X(1, 2), "o", "Color", cfg.colors.structure, ...
            "MarkerFaceColor", cfg.colors.structure, "MarkerSize", 7, "LineWidth", lw);
    elseif sys.n == 3
        plot3(X(1, 1), X(1, 2), X(1, 3), "o", "Color", cfg.colors.structure, ...
            "MarkerFaceColor", cfg.colors.structure, "MarkerSize", 7, "LineWidth", lw);
    end
else
    if sys.n == 2
        plot(X(:, 1), X(:, 2), "-", "Color", cfg.colors.structure, "LineWidth", lw);
    elseif sys.n == 3
        plot3(X(:, 1), X(:, 2), X(:, 3), "-", "Color", cfg.colors.structure, "LineWidth", lw);
    elseif sys.n == 4
        plot(X(:, 1), X(:, 2), "-", "Color", cfg.colors.structure, "LineWidth", lw);
    end
end
end

function tf = is_degenerate_curve(X)
if size(X, 1) <= 1
    tf = true;
    return;
end
tf = max(vecnorm(X - X(1, :), 2, 2)) < 1e-10;
end

function plot_example_trajs(sys, sim, color, style, lw)
examples = {};
if isstruct(sim) && isfield(sim, "examples") && ~isempty(sim.examples)
    examples = sim.examples;
elseif isstruct(sim) && isfield(sim, "example") && ~isempty(sim.example)
    examples = {sim.example};
end
for e = 1:numel(examples)
    pieces = examples{e}.trajPieces;
    for i = 1:numel(pieces)
        X = pieces{i}.X;
        if sys.n == 2
            plot(X(:, 1), X(:, 2), style, "Color", color, "LineWidth", lw);
        elseif sys.n == 3
            plot3(X(:, 1), X(:, 2), X(:, 3), style, "Color", color, "LineWidth", lw);
        elseif sys.n == 4
            subplot(1, 2, 1); hold on; plot(X(:, 1), X(:, 2), style, "Color", color, "LineWidth", lw);
            subplot(1, 2, 2); hold on; plot(X(:, 3), X(:, 4), style, "Color", color, "LineWidth", lw);
        end
    end
end
end

function plot_equilibrium_examples(sys, sim, color, style, lw, maxExamples)
examples = {};
if isstruct(sim) && isfield(sim, "examples") && ~isempty(sim.examples)
    examples = sim.examples;
elseif isstruct(sim) && isfield(sim, "example") && ~isempty(sim.example)
    examples = {sim.example};
end
for e = 1:min(numel(examples), maxExamples)
    pieces = examples{e}.trajPieces;
    for i = 1:numel(pieces)
        X = pieces{i}.X;
        if sys.n == 2
            plot(X(:, 1), X(:, 2), style, "Color", color, "LineWidth", lw);
        end
    end
end
end

function plot_torus_rotation_plane(radius, testRadius, cfg, titleText)
theta = linspace(0, 2*pi, 240);
inner = max(radius - testRadius, 0);
outer = radius + testRadius;
plot(radius * cos(theta), radius * sin(theta), "-", ...
    "Color", cfg.colors.structure, "LineWidth", 2.4);
hold on;
plot(inner * cos(theta), inner * sin(theta), ":", ...
    "Color", cfg.colors.accent, "LineWidth", 1.0);
plot(outer * cos(theta), outer * sin(theta), ":", ...
    "Color", cfg.colors.accent, "LineWidth", 1.0);
plot([radius outer], [0 0], "-", "Color", cfg.colors.accent, "LineWidth", 2.0);
plot(radius, 0, "o", "Color", cfg.colors.accent, ...
    "MarkerFaceColor", cfg.colors.accent, "MarkerSize", 5);
text(radius + 0.08 * testRadius, 0.12 * radius, "radial chart", ...
    "Color", cfg.colors.accent);
axis equal; grid on;
lim = outer * 1.18;
xlim([-lim lim]); ylim([-lim lim]);
title(titleText);
end

function plot_torus_winding(X)
theta1 = atan2(X(:, 2), X(:, 1));
theta2 = atan2(X(:, 4), X(:, 3));
theta1 = mod(theta1, 2*pi);
theta2 = mod(theta2, 2*pi);
scatter(theta1, theta2, 8, (1:numel(theta1))', "filled", "MarkerFaceAlpha", 0.65);
colormap(gca, parula);
grid on;
xlim([0 2*pi]); ylim([0 2*pi]);
set(gca, "XTick", [0 pi 2*pi], "XTickLabel", ["0", "pi", "2pi"]);
set(gca, "YTick", [0 pi 2*pi], "YTickLabel", ["0", "pi", "2pi"]);
xlabel("angle theta_1 in (x_1,x_2)");
ylabel("angle theta_2 in (x_3,x_4)");
title("Nominal quasiperiodic winding on T^2");
end

function hFirst = plot_zeta_plane_examples(sim, color, style, lw, maxExamples)
hFirst = gobjects(1);
examples = {};
if isstruct(sim) && isfield(sim, "examples") && ~isempty(sim.examples)
    examples = sim.examples;
elseif isstruct(sim) && isfield(sim, "example") && ~isempty(sim.example)
    examples = {sim.example};
end
for e = 1:min(numel(examples), maxExamples)
    Z = examples{e}.zeta;
    if size(Z, 1) < 2
        continue;
    end
    h = plot(Z(1, :), Z(2, :), style, "Color", color, "LineWidth", lw);
    hold on;
    plot(Z(1, 1), Z(2, 1), "o", "Color", color, ...
        "MarkerFaceColor", "w", "MarkerSize", 4, "LineWidth", 1.0);
    plot(Z(1, end), Z(2, end), "o", "Color", color, ...
        "MarkerFaceColor", color, "MarkerSize", 4, "LineWidth", 1.0);
    if ~isgraphics(hFirst)
        hFirst = h;
    end
end
if ~isgraphics(hFirst)
    hFirst = plot(NaN, NaN, style, "Color", color, "LineWidth", lw);
end
end

function plot_torus_error_summary(result, sys, cfg)
k = 0:sys.nSteps;
openMed = robust_median(result.openLoop.norms, 2);
closedMed = robust_median(result.closedLoop.norms, 2);
closedP25 = robust_percentile(result.closedLoop.norms, 25, 2);
closedP75 = robust_percentile(result.closedLoop.norms, 75, 2);
hBand = fill([k, fliplr(k)], [closedP25', fliplr(closedP75')], ...
    cfg.colors.closed, "FaceAlpha", 0.13, "EdgeColor", "none");
hold on;
hOpen = plot(k, openMed, "--", "Color", cfg.colors.open, "LineWidth", 1.8);
hClosed = plot(k, closedMed, "-", "Color", cfg.colors.closed, "LineWidth", 2.2);
hTarget = yline(sys.successTol, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
grid on;
xlabel("structure-map step k");
ylabel("median two-radius error ||zeta_k||");
legend([hOpen, hBand, hClosed, hTarget], ...
    ["open loop median", "closed loop IQR", "closed loop median", "success tol"], ...
    "Location", "best");
title("Transverse error summary");
end

function plot_equilibrium_vector_field(sys, cfg)
if ~isfield(sys, "ode") || isempty(sys.ode)
    return;
end
lim = max(0.24, 1.35 * sys.testRadius);
[X1, X2] = meshgrid(linspace(-lim, lim, 13), linspace(-lim, lim, 13));
U = zeros(size(X1));
V = zeros(size(X2));
for i = 1:numel(X1)
    dx = sys.ode(0, [X1(i); X2(i)], 0);
    nrm = max(norm(dx), 1e-10);
    U(i) = dx(1) / nrm;
    V(i) = dx(2) / nrm;
end
quiver(X1, X2, U, V, 0.28, "Color", [0.74 0.76 0.79], "LineWidth", 0.7);
end

function plot_local_radius(sys, cfg)
theta = linspace(0, 2*pi, 160);
r = sys.testRadius;
plot(r * cos(theta), r * sin(theta), ":", "Color", cfg.colors.accent, "LineWidth", 1.2);
text(0.55 * r, 0.72 * r, "test radius", "Color", cfg.colors.accent);
end

function plot_context_trajs(sys, cfg)
if sys.n > 3 || sys.q <= 0
    return;
end
count = max(0, cfg.openContextTrajCount);
for j = 1:count
    zeta = sample_ball(sys.q, min(sys.trainRadius, sys.escapeRadius * 0.65), 1);
    pieces = {};
    for k = 1:min(sys.nSteps, 6)
        [zetaNext, ok, traj] = structure_step(sys, zeta, 0, cfg, true);
        if ~ok || isempty(traj)
            break;
        end
        pieces{end+1} = traj; %#ok<AGROW>
        zeta = zetaNext;
        if norm(zeta) > sys.escapeRadius
            break;
        end
    end
    for i = 1:numel(pieces)
        X = pieces{i}.X;
        if sys.n == 2
            plot(X(:, 1), X(:, 2), "-", "Color", cfg.colors.cloud * 0.88, "LineWidth", 0.85);
        elseif sys.n == 3
            plot3(X(:, 1), X(:, 2), X(:, 3), "-", "Color", cfg.colors.cloud * 0.88, "LineWidth", 0.75);
        end
    end
end
end

function plot_chaotic_context(sys, cfg)
opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol);
[~, Xtrans] = ode45(@(t, x) sys.ode(t, x, 0), [0, 25], sys.chaosInit(:), opts);
xStart = Xtrans(end, :)';
tContext = linspace(0, 80, cfg.chaoticContextPoints);
[~, Xattr] = ode45(@(t, x) sys.ode(t, x, 0), tContext, xStart, opts);
X = structure_curve(sys, cfg);
plot3(Xattr(:, 1), Xattr(:, 2), Xattr(:, 3), "-", "Color", cfg.colors.cloud, "LineWidth", 0.55); hold on;
plot_structure_trace(sys, X, cfg, 2.4);
if isfield(sys, "p")
    plot3(sys.p(1), sys.p(2), sys.p(3), "o", "Color", cfg.colors.open, ...
        "MarkerFaceColor", cfg.colors.open, "MarkerSize", 5);
end
grid on; xlabel("x_1"); ylabel("x_2"); zlabel("x_3"); view(35, 22);
legend(["open attractor trajectory", "discovered structure", "section point"], "Location", "best");
end

function plot_vector_field(sys, X, ~)
if ~isfield(sys, "ode") || isempty(sys.ode)
    return;
end
span = max(abs(X(:))) + 0.65;
span = max(span, 1.5);
[X1, X2] = meshgrid(linspace(-span, span, 17), linspace(-span, span, 17));
U = zeros(size(X1)); V = zeros(size(X2));
for i = 1:numel(X1)
    dx = sys.ode(0, [X1(i); X2(i)], 0);
    nrm = max(norm(dx), 1e-10);
    U(i) = dx(1) / nrm; V(i) = dx(2) / nrm;
end
quiver(X1, X2, U, V, 0.35, "Color", [0.72 0.74 0.77]);
end

function apply_plot_window(sys)
if isfield(sys, "plotWindow") && numel(sys.plotWindow) == 4 && sys.n == 2
    xlim(sys.plotWindow(1:2));
    ylim(sys.plotWindow(3:4));
end
end

function y = clip_log(x)
y = x;
y(~isfinite(y)) = NaN;
y = max(y, 1e-12);
end

function save_png(fig, outPath, cfg)
outPath = char(string(outPath));
[folder, ~, ~] = fileparts(outPath);
ensure_dir(folder);
try
    exportgraphics(fig, outPath, 'Resolution', cfg.plotDpi);
catch
    print(fig, outPath, '-dpng', ['-r' num2str(cfg.plotDpi)]);
end
close(fig);
end

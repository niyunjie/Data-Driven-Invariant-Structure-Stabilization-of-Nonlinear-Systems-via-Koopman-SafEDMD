function plot_lorenz_wing_result(result, cfg, outPath, plotKind)
%PLOT_LORENZ_WING_RESULT Figures for Lorenz wing-local UPO charts.

S = result.structure;
switch lower(string(plotKind))
    case "original"
        fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1120 760]);
        plot_lorenz_context(S, cfg);
        plot_lorenz_structures(S, cfg, true);
        title("Original Lorenz dynamics and " + lorenz_structure_label(S) + " structures", ...
            "Interpreter", "none");
    case "phase"
        fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1280 700]);
        tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");
        nexttile;
        plot_lorenz_context(S, cfg);
        plot_lorenz_structures(S, cfg, true);
        hold on;
        draw_lorenz_examples(S, result.openLoop.examples, cfg.colors.open, "--", 1.1);
        draw_lorenz_examples(S, result.closedLoop.examples, cfg.colors.closed, "-", 1.9);
        add_phase_legend(S, cfg);
        title("Open-loop and closed-loop trajectories in one wing chart");
        nexttile;
        plot_lorenz_zeta_time(result, cfg);
        title("Transverse error to the Lorenz " + lorenz_structure_label(S) + " chart");
        sgtitle("Lorenz wing-local chart control: " + string(S.name) + ...
            " [" + lorenz_source_label(S) + "]", "Interpreter", "none");
    case "structure"
        fig = figure("Visible", "off", "Color", "w", "Position", [100 100 980 720]);
        plot_lorenz_context(S, cfg);
        plot_lorenz_structures(S, cfg, true);
        title("Lorenz equilibria and two " + lorenz_structure_label(S) + " structures", ...
            "Interpreter", "none");
    otherwise
        error("Unknown Lorenz plot kind: %s.", plotKind);
end
save_png_lorenz(fig, outPath, cfg);
end

function plot_lorenz_context(S, cfg)
X = lorenz_context_points(S, cfg);
plot3(X(1, :), X(2, :), X(3, :), "-", "Color", cfg.colors.cloud, "LineWidth", 0.55);
hold on; grid on; axis tight; view(38, 24);
xlabel("x_1"); ylabel("x_2"); zlabel("x_3");
end

function plot_lorenz_structures(S, cfg, includeGuides)
E = S.lorenz.equilibria;
plot3(E(1, :), E(2, :), E(3, :), "o", "Color", cfg.colors.structure, ...
    "MarkerFaceColor", cfg.colors.structure, "MarkerSize", 7);

orbits = S.lorenz.allOrbits;
for i = 1:numel(orbits)
    X = orbits{i}.plotX;
    if isequal(size(X), size(S.orbit.plotX)) && norm(X(:, 1) - S.orbit.plotX(:, 1)) < 1e-8
        lw = 2.8;
        ls = "-";
    else
        lw = 1.8;
        ls = "-";
    end
    plot3(X(1, :), X(2, :), X(3, :), ls, ...
        "Color", cfg.colors.structure, "LineWidth", lw);
end

if includeGuides
    plot_local_chart_guides(S, cfg);
end
end

function plot_local_chart_guides(S, cfg)
thetaVals = linspace(0, 2*pi, 10);
thetaVals = thetaVals(1:end-1);
guideLen = 0.55 * S.testRadius;
for k = 1:numel(thetaVals)
    [base, E] = local_orbit_interp(S.orbit, thetaVals(k));
    p1 = base - guideLen * E(:, 1);
    p2 = base + guideLen * E(:, 1);
    q1 = base - guideLen * E(:, 2);
    q2 = base + guideLen * E(:, 2);
    plot3([p1(1) p2(1)], [p1(2) p2(2)], [p1(3) p2(3)], "-", ...
        "Color", cfg.colors.accent, "LineWidth", 0.9);
    plot3([q1(1) q2(1)], [q1(2) q2(2)], [q1(3) q2(3)], "-", ...
        "Color", cfg.colors.accent, "LineWidth", 0.9);
end
end

function add_phase_legend(S, cfg)
hContext = plot3(NaN, NaN, NaN, "-", "Color", cfg.colors.cloud, "LineWidth", 0.55);
hEq = plot3(NaN, NaN, NaN, "o", "Color", cfg.colors.structure, ...
    "MarkerFaceColor", cfg.colors.structure, "MarkerSize", 7);
hCycle = plot3(NaN, NaN, NaN, "-", "Color", cfg.colors.structure, "LineWidth", 2.6);
hOpen = plot3(NaN, NaN, NaN, "--", "Color", cfg.colors.open, "LineWidth", 1.1);
hClosed = plot3(NaN, NaN, NaN, "-", "Color", cfg.colors.closed, "LineWidth", 1.9);
safe_legend_lorenz([hContext, hEq, hCycle, hOpen, hClosed], ...
    {"original Lorenz trajectory", "wing geometry anchors", "target structures", ...
    lorenz_open_loop_label(S), "closed-loop controlled"}, "Location", "best");
end

function plot_lorenz_zeta_time(result, cfg)
S = result.structure;
hOpen = plot_lorenz_zeta_examples(result.openLoop, cfg.colors.open, "--", 1.5); hold on;
hClosed = plot_lorenz_zeta_examples(result.closedLoop, cfg.colors.closed, "-", 2.0);
hTarget = yline(S.successTol, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
grid on;
xlabel("structure-map step k");
ylabel("transverse error norm ||zeta_k||");
safe_legend_lorenz([hOpen, hClosed, hTarget], ...
    {lorenz_open_loop_label(S), "closed-loop controlled", "success tol"}, "Location", "best");
end

function label = lorenz_source_label(S)
if isfield(S, "targetSource")
    label = string(S.targetSource);
else
    label = "unknown_source";
end
end

function label = lorenz_structure_label(S)
if isfield(S, "lorenzVariant") && strcmpi(string(S.lorenzVariant), "u0_extension")
    label = "u0-nominal wing target-line";
else
    label = "wing target-line without u0";
end
end

function label = lorenz_open_loop_label(S)
if isfield(S, "lorenzVariant") && strcmpi(string(S.lorenzVariant), "u0_extension")
    label = "open-loop Lorenz + u0";
else
    label = "open-loop original flow";
end
end

function [base, E] = local_orbit_interp(orbit, theta)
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

function h = plot_lorenz_zeta_examples(sim, color, lineStyle, lineWidth)
h = plot(NaN, NaN, lineStyle, "Color", color, "LineWidth", lineWidth);
for e = 1:numel(sim.examples)
    z = sim.examples{e}.zeta;
    k = 0:(size(z, 2)-1);
    y = vecnorm(z, 2, 1);
    plot(k, y, lineStyle, "Color", color, "LineWidth", lineWidth);
end
end

function draw_lorenz_examples(S, examples, color, lineStyle, lineWidth)
for e = 1:numel(examples)
    X = example_states(S, examples{e});
    plot3(X(1, :), X(2, :), X(3, :), lineStyle, "Color", color, ...
        "LineWidth", lineWidth);
end
end

function X = example_states(S, ex)
n = size(ex.zeta, 2);
X = nan(3, n);
for k = 1:n
    if all(isfinite(ex.zeta(:, k))) && all(isfinite(ex.theta(:, k)))
        X(:, k) = S.chart.toState(ex.theta(:, k), ex.zeta(:, k));
    end
end
end

function X = lorenz_context_points(S, cfg)
n = min(max(1800, cfg.thetaDensePlotSamples * 8), 4200);
burn = 900;
dt = 0.01;
x = [1; 1; 20];
p = S.lorenz.params;
for i = 1:burn
    x = rk4_lorenz_plot_step(x, p, dt);
end
X = zeros(3, n);
for i = 1:n
    x = rk4_lorenz_plot_step(x, p, dt);
    X(:, i) = x;
end
end

function x = rk4_lorenz_plot_step(x, p, h)
k1 = lorenz_plot_rhs(x, p);
k2 = lorenz_plot_rhs(x + 0.5*h*k1, p);
k3 = lorenz_plot_rhs(x + 0.5*h*k2, p);
k4 = lorenz_plot_rhs(x + h*k3, p);
x = x + (h/6) * (k1 + 2*k2 + 2*k3 + k4);
end

function dx = lorenz_plot_rhs(x, p)
dx = [p.sigma * (x(2) - x(1)); ...
      x(1) * (p.rho - x(3)) - x(2); ...
      x(1) * x(2) - p.beta * x(3)];
end

function save_png_lorenz(fig, outPath, cfg)
ensure_dir(fileparts(char(outPath)));
try
    exportgraphics(fig, char(outPath), "Resolution", cfg.theoryPlotDpi);
catch
    print(fig, char(outPath), "-dpng", ["-r" num2str(cfg.theoryPlotDpi)]);
end
close(fig);
end

function safe_legend_lorenz(varargin)
try
    legend(varargin{:});
catch
end
end

function plot_engineering_result(result, cfg, outPath, kind)
%PLOT_ENGINEERING_RESULT Engineering periodic-response chart figures.

S = result.structure;
kind = lower(string(kind));
switch kind
    case "original"
        plot_engineering_original(result, cfg, outPath);
    case "phase"
        plot_engineering_phase(result, cfg, outPath);
    case "structure"
        plot_engineering_structure(S, cfg, outPath);
    otherwise
        error("Unknown engineering plot kind: %s.", kind);
end
end

function plot_engineering_original(result, cfg, outPath)
S = result.structure;
pairs = engineering_pairs(S);
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1220 720]);
tiledlayout(1, numel(pairs), "Padding", "compact", "TileSpacing", "compact");
for i = 1:numel(pairs)
    nexttile;
    draw_target_pair(S, pairs{i}, cfg);
    hold on;
    draw_examples_pair(S, result.openLoop.examples, pairs{i}, cfg.colors.cloud, "-", 1.2);
    grid on;
    axis padded;
    label_pair(S, pairs{i});
    title(pairs{i}.title);
    add_original_legend(cfg);
end
sgtitle("Original dynamics near engineering invariant response: " + string(S.name), "Interpreter", "none");
save_png_local(fig, outPath, cfg);
end

function plot_engineering_phase(result, cfg, outPath)
S = result.structure;
pairs = engineering_pairs(S);
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1280 820]);
tiledlayout(2, 2, "Padding", "compact", "TileSpacing", "compact");

for i = 1:min(3, numel(pairs))
    nexttile;
    draw_target_pair(S, pairs{i}, cfg);
    hold on;
    draw_examples_pair(S, result.openLoop.examples, pairs{i}, cfg.colors.open, "--", 1.25);
    draw_examples_pair(S, result.closedLoop.examples, pairs{i}, cfg.colors.closed, "-", 1.8);
    grid on;
    axis padded;
    label_pair(S, pairs{i});
    title(pairs{i}.title);
    add_phase_legend(cfg);
end

nexttile;
plot_transverse_norms(result, cfg);
title("Transverse error norm");
sgtitle("Open-loop and closed-loop engineering chart: " + string(S.name), "Interpreter", "none");
save_png_local(fig, outPath, cfg);
end

function plot_engineering_structure(S, cfg, outPath)
pairs = engineering_pairs(S);
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1220 720]);
tiledlayout(1, numel(pairs), "Padding", "compact", "TileSpacing", "compact");
for i = 1:numel(pairs)
    nexttile;
    draw_target_pair(S, pairs{i}, cfg);
    hold on;
    draw_chart_guides_pair(S, pairs{i}, cfg);
    grid on;
    axis padded;
    label_pair(S, pairs{i});
    title(pairs{i}.title);
    hStruct = plot(NaN, NaN, "-", "Color", cfg.colors.structure, "LineWidth", 2.4);
    hGuide = plot(NaN, NaN, "-", "Color", cfg.colors.accent, "LineWidth", 0.9);
    safe_legend([hStruct, hGuide], {"invariant structure", "local transverse guide"}, "Location", "best");
end
sgtitle("Engineering invariant structure chart: " + string(S.name), "Interpreter", "none");
save_png_local(fig, outPath, cfg);
end

function pairs = engineering_pairs(S)
labels = string(S.engineering.stateLabels);
if S.zetaDim == 2
    pairs = {pair_desc(1, 2, "physical phase portrait"), ...
        pair_desc(numel(labels), 1, "forcing phase response")};
else
    pairs = {pair_desc(1, 2, "structure oscillator"), ...
        pair_desc(3, 4, "sloshing oscillator"), ...
        pair_desc(1, 3, "structure-liquid coupling")};
end
end

function p = pair_desc(x, y, titleText)
p = struct("x", x, "y", y, "title", string(titleText));
end

function draw_target_pair(S, pair, cfg)
if pair_uses_phase(S, pair)
    X = S.engineering.target.X;
else
    X = S.engineering.target.plotX;
end
plot(X(pair.x, :), X(pair.y, :), "-", "Color", cfg.colors.structure, "LineWidth", 2.5);
end

function draw_examples_pair(S, examples, pair, color, lineStyle, lineWidth)
for e = 1:numel(examples)
    X = engineering_example_states(S, examples{e});
    if size(X, 1) >= max(pair.x, pair.y)
        if pair_uses_phase(S, pair)
            X = break_phase_wraps(X, S, pair);
        end
        plot(X(pair.x, :), X(pair.y, :), lineStyle, "Color", color, "LineWidth", lineWidth);
    end
end
end

function tf = pair_uses_phase(S, pair)
phaseIdx = numel(S.engineering.stateLabels);
tf = pair.x == phaseIdx || pair.y == phaseIdx;
end

function X = break_phase_wraps(X, S, pair)
phaseIdx = numel(S.engineering.stateLabels);
phase = X(phaseIdx, :);
jump = [false, abs(diff(phase)) > pi];
if ~any(jump)
    return;
end
cols = {};
last = 1;
for i = find(jump)
    if i > last
        cols{end+1} = X(:, last:(i - 1)); %#ok<AGROW>
        cols{end+1} = nan(size(X, 1), 1); %#ok<AGROW>
    end
    last = i;
end
cols{end+1} = X(:, last:end);
X = [cols{:}];
if pair.x == phaseIdx
    X(pair.x, :) = mod(X(pair.x, :), 2*pi);
end
if pair.y == phaseIdx
    X(pair.y, :) = mod(X(pair.y, :), 2*pi);
end
end

function draw_chart_guides_pair(S, pair, cfg)
nGuide = 14;
theta = linspace(0, 2*pi, nGuide + 1);
theta = theta(1:end-1);
guideLen = max(0.8*S.testRadius, 0.02);
for i = 1:numel(theta)
    for d = 1:min(S.zetaDim, 2)
        z0 = zeros(S.zetaDim, 1);
        z1 = z0; z2 = z0;
        z1(d) = -guideLen;
        z2(d) = guideLen;
        x1 = S.chart.toState(theta(i), z1);
        x2 = S.chart.toState(theta(i), z2);
        plot([x1(pair.x), x2(pair.x)], [x1(pair.y), x2(pair.y)], "-", ...
            "Color", cfg.colors.accent, "LineWidth", 0.8);
    end
end
end

function X = engineering_example_states(S, ex)
n = size(ex.zeta, 2);
sub = 10;
cols = {};
for k = 1:n
    if ~all(isfinite(ex.zeta(:, k))) || ~all(isfinite(ex.theta(:, k)))
        continue;
    end
    if k < n && all(isfinite(ex.zeta(:, k + 1))) && all(isfinite(ex.theta(:, k + 1)))
        th0 = ex.theta(:, k);
        th1 = ex.theta(:, k + 1);
        z0 = ex.zeta(:, k);
        z1 = ex.zeta(:, k + 1);
        dth = atan2(sin(th1 - th0), cos(th1 - th0));
        for j = 0:(sub - 1)
            a = j / sub;
            cols{end+1} = S.chart.toState(th0 + a*dth, z0 + a*(z1 - z0)); %#ok<AGROW>
        end
    else
        cols{end+1} = S.chart.toState(ex.theta(:, k), ex.zeta(:, k)); %#ok<AGROW>
    end
end
if isempty(cols)
    X = nan(S.zetaDim + 1, 0);
else
    X = [cols{:}];
end
end

function label_pair(S, pair)
labels = string(S.engineering.stateLabels);
xlabel(labels(pair.x), "Interpreter", "none");
ylabel(labels(pair.y), "Interpreter", "none");
end

function plot_transverse_norms(result, cfg)
k = 0:(size(result.closedLoop.norms, 1)-1);
openMed = median(result.openLoop.norms, 2, "omitnan");
closedMed = median(result.closedLoop.norms, 2, "omitnan");
semilogy(k, max(openMed, 1e-10), "--", "Color", cfg.colors.open, "LineWidth", 1.6); hold on;
semilogy(k, max(closedMed, 1e-10), "-", "Color", cfg.colors.closed, "LineWidth", 2.0);
yline(result.structure.successTol, ":", "Color", cfg.colors.structure, "LineWidth", 1.1);
grid on;
xlabel("structure-map step k");
ylabel("||zeta_k||");
safe_legend({"open loop", "closed loop", "success tol"}, "Location", "best");
end

function add_original_legend(cfg)
hOriginal = plot(NaN, NaN, "-", "Color", cfg.colors.cloud, "LineWidth", 1.3);
hStruct = plot(NaN, NaN, "-", "Color", cfg.colors.structure, "LineWidth", 2.4);
safe_legend([hOriginal, hStruct], {"original dynamics", "invariant structure"}, "Location", "best");
end

function add_phase_legend(cfg)
hStruct = plot(NaN, NaN, "-", "Color", cfg.colors.structure, "LineWidth", 2.4);
hOpen = plot(NaN, NaN, "--", "Color", cfg.colors.open, "LineWidth", 1.5);
hClosed = plot(NaN, NaN, "-", "Color", cfg.colors.closed, "LineWidth", 2.0);
safe_legend([hStruct, hOpen, hClosed], {"structure", "open loop", "closed loop"}, "Location", "best");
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

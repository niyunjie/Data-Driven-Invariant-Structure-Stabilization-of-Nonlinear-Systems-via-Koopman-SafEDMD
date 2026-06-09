function plot_suite_summary(summaryTable, cfg)
%THEORY_PLOT_SUITE_SUMMARY Aggregate chart-atlas suite figures.

plot_summary_success(summaryTable, cfg);
plot_summary_outcome_classes(summaryTable, cfg);
plot_summary_seed_stability(summaryTable, cfg);
plot_summary_difficult_charts(summaryTable, cfg);
plot_summary_certificate_margin(summaryTable, cfg);
plot_dashboard(summaryTable, cfg);
end

function plot_summary_success(summaryTable, cfg)
agg = aggregate_by_structure(summaryTable);
[~, order] = sort(clean_label_string(agg.structureType) + " / " + ...
    clean_label_string(agg.system) + " / " + clean_label_string(agg.structureId));
agg = agg(order, :);

n = height(agg);
figH = min(1260, max(680, 32*n + 220));
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1280 figH]);
y = 1:n;
bh = barh(y, [agg.openSuccessMean, agg.closedSuccessMean], "grouped"); hold on;
if numel(bh) >= 2
    bh(1).FaceColor = cfg.colors.open;
    bh(2).FaceColor = cfg.colors.closed;
end
set(gca, "YTick", y, "YTickLabel", cellstr(structure_axis_labels(agg)), ...
    "TickLabelInterpreter", "none", "YDir", "reverse");
xlim([0 1.03]);
grid on;
xlabel("success rate");
hOpen = plot(NaN, NaN, "s", "Color", cfg.colors.open, "MarkerFaceColor", cfg.colors.open);
hClosed = plot(NaN, NaN, "s", "Color", cfg.colors.closed, "MarkerFaceColor", cfg.colors.closed);
safe_legend_local([hOpen, hClosed], {"open loop", "closed loop"}, ...
    "Location", "southoutside", "Orientation", "horizontal");
title("Invariant-structure stabilization success by chart target");
save_png(fig, fullfile(cfg.figureDir, "summary_success.png"), cfg);
close(fig);
end

function plot_summary_outcome_classes(summaryTable, cfg)
[classes, classOrder] = outcome_classes(summaryTable);
counts = zeros(numel(classOrder), 1);
for i = 1:numel(classOrder)
    counts(i) = sum(classes == classOrder(i));
end

fig = figure("Visible", "off", "Color", "w", "Position", [100 100 980 520]);
barh(counts, "FaceColor", cfg.colors.structure);
set(gca, "YTick", 1:numel(classOrder), "YTickLabel", cellstr(classOrder), ...
    "TickLabelInterpreter", "none", "YDir", "reverse");
grid on;
xlabel("chart-run count");
title("Outcome classes across chart targets");
save_png(fig, fullfile(cfg.figureDir, "summary_outcome_classes.png"), cfg);
close(fig);
end

function plot_summary_seed_stability(summaryTable, cfg)
agg = aggregate_by_structure_seed(summaryTable);
rows = unique(agg.label, "stable");
if ismember("seed", string(agg.Properties.VariableNames))
    cols = unique(agg.seed, "stable");
else
    cols = 1;
end

M = nan(numel(rows), numel(cols));
for i = 1:numel(rows)
    for j = 1:numel(cols)
        if ismember("seed", string(agg.Properties.VariableNames))
            idx = agg.label == rows(i) & agg.seed == cols(j);
        else
            idx = agg.label == rows(i);
        end
        M(i, j) = mean(agg.closedSuccessMean(idx), "omitnan");
    end
end

figH = min(1200, max(560, 30*numel(rows) + 160));
figW = max(900, 80*numel(cols) + 560);
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 figW figH]);
imagesc(M);
colormap(gca, parula(256));
clim([0 1]);
colorbar;
if ismember("seed", string(agg.Properties.VariableNames))
    xLabels = cellstr(string(cols));
    xlabel("seed");
else
    xLabels = {"run"};
end
set(gca, "XTick", 1:numel(cols), "XTickLabel", xLabels, ...
    "YTick", 1:numel(rows), "YTickLabel", cellstr(rows), ...
    "TickLabelInterpreter", "none");
title("Closed-loop success by invariant structure and seed");
save_png(fig, fullfile(cfg.figureDir, "summary_seed_stability.png"), cfg);
close(fig);
end

function plot_summary_difficult_charts(summaryTable, cfg)
agg = aggregate_by_structure(summaryTable);
[~, order] = sort(agg.closedSuccessMean, "ascend", "MissingPlacement", "last");
agg = agg(order, :);
n = min(22, height(agg));
agg = agg(1:n, :);

figH = max(620, 34*n + 220);
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1220 figH]);
y = 1:n;
bh = barh(y, [agg.openSuccessMean, agg.closedSuccessMean], "grouped"); hold on;
if numel(bh) >= 2
    bh(1).FaceColor = cfg.colors.open;
    bh(2).FaceColor = cfg.colors.closed;
end
set(gca, "YTick", y, "YTickLabel", cellstr(structure_axis_labels(agg)), ...
    "TickLabelInterpreter", "none", "YDir", "reverse");
xlim([0 1.03]);
grid on;
xlabel("success rate");
safe_legend_local({"open loop", "closed loop"}, ...
    "Location", "southoutside", "Orientation", "horizontal");
title("Most difficult invariant-structure chart targets");
save_png(fig, fullfile(cfg.figureDir, "summary_difficult_charts.png"), cfg);
close(fig);
end

function plot_summary_certificate_margin(summaryTable, cfg)
agg = aggregate_by_structure(summaryTable);
[~, order] = sort(agg.marginMean, "descend", "MissingPlacement", "last");
agg = agg(order, :);

n = height(agg);
figH = min(1200, max(620, 32*n + 170));
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1280 figH]);
y = 1:n;
hold on;
for i = 1:n
    line(signed_log_margin([agg.marginMin(i), agg.marginMax(i)]), [y(i), y(i)], ...
        "Color", [0.40 0.40 0.40], "LineWidth", 1.4);
end
for i = 1:n
    if agg.marginMean(i) >= 0
        faceColor = cfg.colors.structure;
    else
        faceColor = [0.78 0.20 0.16];
    end
    scatter(signed_log_margin(agg.marginMean(i)), y(i), 46, "filled", ...
        "MarkerFaceColor", faceColor, "MarkerEdgeColor", "k", "LineWidth", 0.4);
end
xline(0, "k-", "LineWidth", 1.2);
set(gca, "YTick", y, "YTickLabel", cellstr(structure_axis_labels(agg)), ...
    "TickLabelInterpreter", "none", "YDir", "reverse");
apply_signed_log_ticks(gca, [agg.marginMin; agg.marginMax; agg.marginMean]);
grid on;
xlabel("sampled certificate margin, signed log scale");
title("Certificate margin by chart target");
save_png(fig, fullfile(cfg.figureDir, "summary_certificate_margin.png"), cfg);
close(fig);
end

function plot_dashboard(summaryTable, cfg)
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1820 960]);
tiledlayout(2, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
plot_outcome_class_panel(summaryTable, cfg);

nexttile;
plot_difficult_panel(summaryTable, cfg);

nexttile;
plot_system_seed_panel(summaryTable);

nexttile;
plot_certificate_status_panel(summaryTable, cfg);

save_png(fig, fullfile(cfg.figureDir, "summary_dashboard.png"), cfg);
close(fig);
end

function plot_outcome_class_panel(summaryTable, cfg)
[classes, classOrder] = outcome_classes(summaryTable);
counts = zeros(numel(classOrder), 1);
for i = 1:numel(classOrder)
    counts(i) = sum(classes == classOrder(i));
end
barh(counts, "FaceColor", cfg.colors.structure);
set(gca, "YTick", 1:numel(classOrder), "YTickLabel", cellstr(classOrder), ...
    "TickLabelInterpreter", "none", "YDir", "reverse");
grid on;
xlabel("chart-run count");
title("Outcome classes");
end

function plot_difficult_panel(summaryTable, cfg)
agg = aggregate_by_structure(summaryTable);
[~, order] = sort(agg.closedSuccessMean, "ascend", "MissingPlacement", "last");
agg = agg(order, :);
n = min(12, height(agg));
agg = agg(1:n, :);
barh(agg.closedSuccessMean, "FaceColor", cfg.colors.closed); hold on;
plot(agg.openSuccessMean, 1:n, "o", "Color", cfg.colors.open, ...
    "MarkerFaceColor", cfg.colors.open, "MarkerSize", 4);
set(gca, "YTick", 1:n, "YTickLabel", cellstr(compact_axis_labels(agg)), ...
    "TickLabelInterpreter", "none", "YDir", "reverse", "FontSize", 8);
xlim([0 1.03]);
grid on;
xlabel("success rate");
safe_legend_local({"closed loop", "open loop"}, "Location", "southeast");
title("Lowest closed-loop chart targets");
end

function plot_system_seed_panel(summaryTable)
if ~ismember("seed", string(summaryTable.Properties.VariableNames))
    axis off;
    text(0.5, 0.5, "Single seed run", "HorizontalAlignment", "center");
    title("Closed-loop success by seed");
    return;
end

systems = unique(string(summaryTable.system), "stable");
seeds = unique(summaryTable.seed, "stable");
M = nan(numel(systems), numel(seeds));
for i = 1:numel(systems)
    for j = 1:numel(seeds)
        idx = string(summaryTable.system) == systems(i) & summaryTable.seed == seeds(j);
        M(i, j) = mean(summaryTable.closedSuccessRate(idx), "omitnan");
    end
end
imagesc(M);
colormap(gca, parula(256));
clim([0 1]);
colorbar;
set(gca, "XTick", 1:numel(seeds), "XTickLabel", cellstr(string(seeds)), ...
    "YTick", 1:numel(systems), "YTickLabel", cellstr(clean_label_string(systems)), ...
    "TickLabelInterpreter", "none");
xlabel("seed");
title("Closed-loop success: system x seed");
end

function plot_certificate_status_panel(summaryTable, cfg)
if ~ismember("certificateStatus", string(summaryTable.Properties.VariableNames))
    axis off;
    text(0.5, 0.5, "No certificate status", "HorizontalAlignment", "center");
    return;
end
status = string(summaryTable.certificateStatus);
cats = unique(status, "stable");
counts = zeros(numel(cats), 1);
for i = 1:numel(cats)
    counts(i) = sum(status == cats(i));
end
barh(counts, "FaceColor", cfg.colors.structure);
set(gca, "YTick", 1:numel(cats), "YTickLabel", cellstr(clean_label_string(cats)), ...
    "TickLabelInterpreter", "none", "YDir", "reverse");
grid on;
xlabel("run count");
title("Certificate status counts");
end

function agg = aggregate_by_structure(summaryTable)
if ismember("structureId", string(summaryTable.Properties.VariableNames))
    structures = string(summaryTable.structureId);
else
    structures = string(summaryTable.structure);
end
if ismember("system", string(summaryTable.Properties.VariableNames))
    systems = string(summaryTable.system);
else
    systems = strings(height(summaryTable), 1);
end
if ismember("structureType", string(summaryTable.Properties.VariableNames))
    types = string(summaryTable.structureType);
else
    types = strings(height(summaryTable), 1);
end
[G, keySystem, keyStructure, keyType] = findgroups(systems, structures, types);

[margin, hasMargin] = margin_values(summaryTable);
if ~hasMargin
    margin = nan(height(summaryTable), 1);
end

agg = table(keySystem, keyStructure, keyType, ...
    splitapply(@omitnan_mean, summaryTable.openSuccessRate, G), ...
    splitapply(@omitnan_mean, summaryTable.closedSuccessRate, G), ...
    splitapply(@omitnan_mean, margin, G), ...
    splitapply(@omitnan_min, margin, G), ...
    splitapply(@omitnan_max, margin, G), ...
    'VariableNames', {'system', 'structureId', 'structureType', ...
    'openSuccessMean', 'closedSuccessMean', 'marginMean', 'marginMin', 'marginMax'});
end

function agg = aggregate_by_structure_seed(summaryTable)
if ismember("structureId", string(summaryTable.Properties.VariableNames))
    structures = string(summaryTable.structureId);
else
    structures = string(summaryTable.structure);
end
if ismember("system", string(summaryTable.Properties.VariableNames))
    systems = string(summaryTable.system);
else
    systems = strings(height(summaryTable), 1);
end
if ismember("structureType", string(summaryTable.Properties.VariableNames))
    types = string(summaryTable.structureType);
else
    types = strings(height(summaryTable), 1);
end
labels = clean_label_string(systems) + " / " + clean_label_string(structures) + ...
    " [" + clean_label_string(types) + "]";

if ismember("seed", string(summaryTable.Properties.VariableNames))
    [G, keyLabel, keySeed] = findgroups(labels, summaryTable.seed);
    agg = table(keyLabel, keySeed, ...
        splitapply(@omitnan_mean, summaryTable.closedSuccessRate, G), ...
        'VariableNames', {'label', 'seed', 'closedSuccessMean'});
else
    [G, keyLabel] = findgroups(labels);
    agg = table(keyLabel, splitapply(@omitnan_mean, summaryTable.closedSuccessRate, G), ...
        'VariableNames', {'label', 'closedSuccessMean'});
end
end

function [classes, classOrder] = outcome_classes(summaryTable)
classOrder = ["certified success", "empirical success", "partial success", ...
    "improved but failed", "failed"];
closedSuccess = summaryTable.closedSuccessRate;
openSuccess = summaryTable.openSuccessRate;
[margin, hasMargin] = margin_values(summaryTable);
if ~hasMargin
    margin = nan(height(summaryTable), 1);
end

classes = strings(height(summaryTable), 1);
for i = 1:height(summaryTable)
    if closedSuccess(i) >= 0.95 && margin(i) >= 0
        classes(i) = "certified success";
    elseif closedSuccess(i) >= 0.95
        classes(i) = "empirical success";
    elseif closedSuccess(i) >= 0.70
        classes(i) = "partial success";
    elseif closedSuccess(i) > openSuccess(i) + 0.10
        classes(i) = "improved but failed";
    else
        classes(i) = "failed";
    end
end
end

function labels = structure_axis_labels(agg)
labels = clean_label_string(agg.system) + " / " + clean_label_string(agg.structureId) + ...
    " [" + clean_label_string(agg.structureType) + "]";
end

function labels = compact_axis_labels(agg)
labels = clean_label_string(agg.system) + "/" + clean_label_string(agg.structureId);
for i = 1:numel(labels)
    if strlength(labels(i)) > 42
        labels(i) = extractBefore(labels(i), 40) + "...";
    end
end
end

function labels = clean_label_string(labels)
labels = strrep(string(labels), "_", " ");
end

function [margin, hasMargin] = margin_values(summaryTable)
vars = string(summaryTable.Properties.VariableNames);
if ismember("sampleBestMargin", vars)
    margin = summaryTable.sampleBestMargin;
    hasMargin = true;
elseif ismember("bestMargin", vars)
    margin = summaryTable.bestMargin;
    hasMargin = true;
else
    margin = nan(height(summaryTable), 1);
    hasMargin = false;
end
end

function v = omitnan_mean(x)
v = mean(x, "omitnan");
end

function v = omitnan_min(x)
if all(isnan(x))
    v = NaN;
else
    v = min(x, [], "omitnan");
end
end

function v = omitnan_max(x)
if all(isnan(x))
    v = NaN;
else
    v = max(x, [], "omitnan");
end
end

function y = signed_log_margin(x)
y = sign(x) .* log10(1 + abs(x));
end

function apply_signed_log_ticks(ax, rawValues)
rawValues = rawValues(isfinite(rawValues));
if isempty(rawValues)
    return;
end
lo = floor(min(signed_log_margin(rawValues)));
hi = ceil(max(signed_log_margin(rawValues)));
ticks = lo:hi;
if numel(ticks) > 9
    ticks = unique(round(linspace(lo, hi, 9)));
end
labels = strings(size(ticks));
for i = 1:numel(ticks)
    if ticks(i) == 0
        labels(i) = "0";
    elseif ticks(i) > 0
        labels(i) = sprintf("1e%d", ticks(i));
    else
        labels(i) = sprintf("-1e%d", abs(ticks(i)));
    end
end
set(ax, "XTick", ticks, "XTickLabel", cellstr(labels));
end

function save_png(fig, outPath, cfg)
ensure_dir(fileparts(char(outPath)));
try
    exportgraphics(fig, char(outPath), "Resolution", cfg.theoryPlotDpi);
catch
    print(fig, char(outPath), "-dpng", ["-r" num2str(cfg.theoryPlotDpi)]);
end
end

function safe_legend_local(varargin)
try
    legend(varargin{:});
catch
end
end

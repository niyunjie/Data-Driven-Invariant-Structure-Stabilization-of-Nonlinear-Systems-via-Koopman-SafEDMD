function rankingTable = write_rankings(summaryTable, cfg)
%THEORY_WRITE_RANKINGS Rank independent candidate charts per system.

if isempty(summaryTable) || ~all(ismember(["system", "structureId"], string(summaryTable.Properties.VariableNames)))
    rankingTable = table();
    return;
end

n = height(summaryTable);
score = zeros(n, 1);
statusScore = zeros(n, 1);
for i = 1:n
    statusScore(i) = certificate_status_score(string(summaryTable.certificateStatus(i)));
    margin = get_numeric(summaryTable, "sampleBestMargin", i, get_numeric(summaryTable, "bestMargin", i, -Inf));
    radius = get_numeric(summaryTable, "sampleCertifiedRadius", i, get_numeric(summaryTable, "certifiedRadius", i, 0));
    success = get_numeric(summaryTable, "closedSuccessRate", i, 0);
    energy = get_numeric(summaryTable, "controlEnergyMedian", i, 0);
    score(i) = 100*statusScore(i) + 20*success + 8*radius + 0.05*margin - 0.02*log1p(max(energy, 0));
end

rankingTable = summaryTable;
rankingTable.certificateTier = statusScore;
rankingTable.rankingScore = score;
rankingTable = sortrows(rankingTable, ["system", "rankingScore"], ["ascend", "descend"]);

systems = unique(string(rankingTable.system), "stable");
rankWithin = zeros(height(rankingTable), 1);
for s = 1:numel(systems)
    idx = find(string(rankingTable.system) == systems(s));
    rankWithin(idx) = (1:numel(idx))';
end
rankingTable.rankWithinSystem = rankWithin;

ensure_dir(cfg.tableDir);
ensure_dir(cfg.figureDir);
writetable(rankingTable, fullfile(cfg.tableDir, "multi_chart_ranking.csv"));
plot_ranking(rankingTable, cfg);
end

function value = get_numeric(tbl, name, row, fallback)
if ismember(name, string(tbl.Properties.VariableNames))
    value = tbl.(name)(row);
    if iscell(value); value = value{1}; end
    if ~isnumeric(value) || ~isfinite(value)
        value = fallback;
    end
else
    value = fallback;
end
end

function score = certificate_status_score(status)
switch lower(status)
    case {"pass", "sample_grid_pass"}
        score = 4;
    case "sample_pass_grid_warn"
        score = 3;
    case "margin_fail"
        score = 2;
    case "schur_fail"
        score = 1;
    otherwise
        score = 0;
end
end

function plot_ranking(tbl, cfg)
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1150 640]);
top = tbl(tbl.rankWithinSystem == 1, :);
bar(top.rankingScore, "FaceColor", cfg.colors.structure);
grid on;
ylabel("ranking score");
labels = string(top.system) + "/" + string(top.structureId);
set(gca, "XTick", 1:height(top), "XTickLabel", labels);
xtickangle(35);
title("Best independent chart per system");
try
    exportgraphics(fig, char(fullfile(cfg.figureDir, "multi_chart_ranking.png")), "Resolution", cfg.theoryPlotDpi);
catch
    print(fig, char(fullfile(cfg.figureDir, "multi_chart_ranking.png")), "-dpng", ["-r" num2str(cfg.theoryPlotDpi)]);
end
close(fig);
end

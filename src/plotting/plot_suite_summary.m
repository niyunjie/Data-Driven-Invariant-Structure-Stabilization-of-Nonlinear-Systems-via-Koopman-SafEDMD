function plot_suite_summary(summary, cfg)
%PLOT_SUITE_SUMMARY Cross-system summary plots.

ensure_dir(cfg.figureDir);

fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1280 570]);
x = 1:height(summary);
bar(x - 0.18, summary.openSuccess, 0.35, "FaceColor", cfg.colors.open); hold on;
bar(x + 0.18, summary.closedSuccess, 0.35, "FaceColor", cfg.colors.closed);
set(gca, "XTick", x, "XTickLabel", summary.system, "TickLabelInterpreter", "none");
xtickangle(35); ylim([-0.03 1.05]); grid on;
ylabel("success rate");
legend(["open loop", "closed loop"], "Location", "best");
title("Invariant-structure stabilization success");
try
    exportgraphics(fig, char(fullfile(cfg.figureDir, "summary_success.png")), 'Resolution', cfg.plotDpi);
catch
    print(fig, char(fullfile(cfg.figureDir, "summary_success.png")), '-dpng', ['-r' num2str(cfg.plotDpi)]);
end
close(fig);

fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1280 570]);
bar(summary.smallGainMargin, "FaceColor", cfg.colors.structure); hold on;
yline(0, "k-", "LineWidth", 1.2);
set(gca, "XTick", x, "XTickLabel", summary.system, "TickLabelInterpreter", "none");
xtickangle(35); grid on;
ylabel("small-gain margin");
title("Theory certificate margin");
try
    exportgraphics(fig, char(fullfile(cfg.figureDir, "summary_certificate_margin.png")), 'Resolution', cfg.plotDpi);
catch
    print(fig, char(fullfile(cfg.figureDir, "summary_certificate_margin.png")), '-dpng', ['-r' num2str(cfg.plotDpi)]);
end
close(fig);
end

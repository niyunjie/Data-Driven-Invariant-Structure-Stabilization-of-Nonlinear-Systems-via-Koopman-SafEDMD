function plot_control(result, cfg, outPath)
inputs = result.closedLoop.inputs;
k = 1:size(inputs, 1);
absMed = median(abs(inputs), 2, "omitnan");
absP75 = prctile(abs(inputs), 75, 2);
energy = sum(inputs.^2, 1, "omitnan");

fig = figure("Visible", "off", "Color", "w", "Position", [100 100 980 520]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");
nexttile;
fill([k, fliplr(k)], [zeros(size(absP75')) fliplr(absP75')], cfg.colors.closed, ...
    "FaceAlpha", 0.10, "EdgeColor", "none"); hold on;
plot(k, absMed, "-", "Color", cfg.colors.closed, "LineWidth", 2.0);
yline(result.controller.inputClip, ":", "Color", cfg.colors.accent, "LineWidth", 1.4);
grid on;
xlabel("structure-map step k");
ylabel("|u_k|");
safe_legend({"closed IQR scale", "median |u|", "input clip"}, "Location", "best");
title("Closed-loop input magnitude");

nexttile;
histogram(energy, max(8, round(sqrt(numel(energy)))), "FaceColor", cfg.colors.structure, ...
    "EdgeColor", "none", "FaceAlpha", 0.78);
grid on;
xlabel("sum_k u_k^2");
ylabel("trial count");
title("Control energy distribution");
sgtitle("Controller usage: " + string(result.structure.name), "Interpreter", "none");
save_png_local(fig, outPath, cfg);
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

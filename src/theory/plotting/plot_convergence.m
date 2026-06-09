function plot_convergence(result, cfg, outPath)
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 820 520]);
k = 0:(size(result.closedLoop.norms, 1)-1);
openMed = median(result.openLoop.norms, 2, "omitnan");
closedMed = median(result.closedLoop.norms, 2, "omitnan");
openP25 = prctile(result.openLoop.norms, 25, 2);
openP75 = prctile(result.openLoop.norms, 75, 2);
closedP25 = prctile(result.closedLoop.norms, 25, 2);
closedP75 = prctile(result.closedLoop.norms, 75, 2);
fill([k, fliplr(k)], [clip_log(openP25)', fliplr(clip_log(openP75)')], ...
    cfg.colors.open, "FaceAlpha", 0.12, "EdgeColor", "none"); hold on;
fill([k, fliplr(k)], [clip_log(closedP25)', fliplr(clip_log(closedP75)')], ...
    [0 0 0], "FaceAlpha", 0.10, "EdgeColor", "none");
semilogy(k, clip_log(openMed), "--", "Color", cfg.colors.open, "LineWidth", 1.8);
semilogy(k, clip_log(closedMed), "-", "Color", cfg.colors.closed, "LineWidth", 2.2);
yline(result.structure.successTol, ":", "Color", cfg.colors.structure, "LineWidth", 1.2);
grid on;
xlabel("structure-map step k");
ylabel("transverse error norm ||zeta_k||");
title("Chart-atlas transverse convergence: " + string(result.structure.name), "Interpreter", "none");
safe_legend({"open spread", "closed spread", "open median", "closed median", "target"}, "Location", "best");
save_png_local(fig, outPath, cfg);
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

function plot_certificate(result, cfg, outPath)
cert = result.certificate;
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 900 520]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");
nexttile;
plot(cert.marginRadii, cert.marginValues, "LineWidth", 2.0, "Color", cfg.colors.structure); hold on;
plot(cert.marginRadii, cert.sampleMarginValues, "--", "LineWidth", 1.5, "Color", cfg.colors.open);
yline(0, "k:");
xline(cert.bestRadius, "--", "Color", cfg.colors.accent, "LineWidth", 1.3);
grid on;
xlabel("rho");
ylabel("margin(rho)");
title("Structure-dependent certificate");
safe_legend({"grid-corrected", "sampled", "zero", "certified radius"}, "Location", "best");
nexttile;
vals = [cert.qMin, cert.qGridCorrection, cert.delta, cert.beta, cert.deltaTheta, cert.Lp, cert.localSpectralRadiusMax];
bar(vals, "FaceColor", cfg.colors.structure);
set(gca, "XTickLabel", ["q_min", "q_corr", "delta", "beta", "deltaTheta", "L_P", "rhoAK"]);
xtickangle(25);
grid on;
title("Certificate constants");
sgtitle("Certificate: " + string(result.structure.name) + " (" + string(cert.status) + ")", "Interpreter", "none");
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

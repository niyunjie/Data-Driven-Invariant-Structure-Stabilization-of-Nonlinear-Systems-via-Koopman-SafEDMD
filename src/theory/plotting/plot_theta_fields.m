function plot_theta_fields(result, cfg, outPath)
Theta = result.thetaGrid;
n = size(Theta, 2);
rho = zeros(1, n);
kNorm = zeros(1, n);
pMin = zeros(1, n);
pMax = zeros(1, n);
for i = 1:n
    theta = Theta(:, i);
    A = field_eval(result.model.A, theta);
    B = field_eval(result.model.B, theta);
    K = field_eval(result.controller.K, theta);
    P = field_eval(result.certificate.P, theta);
    rho(i) = spectral_radius(A + B*K);
    kNorm(i) = norm(K, 2);
    e = eig(0.5*(P+P'));
    pMin(i) = min(e);
    pMax(i) = max(e);
end
fig = figure("Visible", "off", "Color", "w", "Position", [100 100 940 620]);
tiledlayout(2, 2, "Padding", "compact", "TileSpacing", "compact");
nexttile; plot_field_samples(Theta, rho, result.structure.thetaDomain, cfg); title("rho(A_K(theta))");
nexttile; plot_field_samples(Theta, kNorm, result.structure.thetaDomain, cfg); title("||K(theta)||");
nexttile; plot_field_samples(Theta, pMin, result.structure.thetaDomain, cfg); title("lambda_min P(theta)");
nexttile; plot_field_samples(Theta, pMax, result.structure.thetaDomain, cfg); title("lambda_max P(theta)");
sgtitle("Theta-dependent controller and Lyapunov field: " + string(result.structure.name), "Interpreter", "none");
save_png_local(fig, outPath, cfg);
end


function plot_field_samples(Theta, values, domain, cfg)
if size(Theta, 1) == 1
    plot(Theta(1, :), values, "o-", "LineWidth", 1.5, "Color", cfg.colors.structure);
    xlabel("theta");
elseif size(Theta, 1) == 2
    scatter(Theta(1, :), Theta(2, :), 35, values, "filled");
    colorbar;
    xlabel("theta_1"); ylabel("theta_2");
else
    plot(values, "o-", "LineWidth", 1.5, "Color", cfg.colors.structure);
    xlabel("sample");
end
grid on;
if any(strcmpi(string(domain.type), ["circle", "torus"]))
    xlim([0, 2*pi]);
end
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

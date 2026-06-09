function result = run_chart_experiment(sys, S, cfg)
%RUN_THEORY_STRUCTURE_EXPERIMENT End-to-end run for one known chart.

thetaGrid = theta_grid(S.thetaDomain, cfg);
dict = build_dictionary(S.zetaDim, cfg);
diagChart = chart_diagnostics(S, thetaGrid, cfg);
data = sample_dataset(S, thetaGrid, dict, cfg);
model = fit_transverse_model(S, dict, thetaGrid, data, cfg);
controller = design_controller(S, dict, model, cfg);
certificate = check_certificate(S, dict, model, controller, cfg);
openLoop = simulate_ensemble(S, dict, controller, cfg, false);
closedLoop = simulate_ensemble(S, dict, controller, cfg, true);

result = struct();
result.sys = sys;
result.structure = S;
result.thetaGrid = thetaGrid;
result.dict = dict;
result.chartDiagnostics = diagChart;
result.data = data;
result.model = model;
result.controller = controller;
result.certificate = certificate;
result.openLoop = openLoop;
result.closedLoop = closedLoop;
result.summary = summarize_result(result);

if ~cfg.skipPlots
    plot_result(result, cfg);
end
end

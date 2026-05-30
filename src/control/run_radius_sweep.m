function sweep = run_radius_sweep(sys, dict, K, cfg)
%RUN_RADIUS_SWEEP Empirical attraction basin by transverse radius.

radii = sys.testRadius * cfg.radiusScales;
openSuccess = zeros(size(radii));
closedSuccess = zeros(size(radii));
openFinal = zeros(size(radii));
closedFinal = zeros(size(radii));

for i = 1:numel(radii)
    openEval = evaluate_structure_controller(sys, dict, zeros(size(K)), cfg, cfg.nRadiusTrials, radii(i));
    closedEval = evaluate_structure_controller(sys, dict, K, cfg, cfg.nRadiusTrials, radii(i));
    openSuccess(i) = openEval.successRate;
    closedSuccess(i) = closedEval.successRate;
    openFinal(i) = openEval.medianFinal;
    closedFinal(i) = closedEval.medianFinal;
end

sweep = struct();
sweep.radii = radii;
sweep.openSuccess = openSuccess;
sweep.closedSuccess = closedSuccess;
sweep.openFinal = openFinal;
sweep.closedFinal = closedFinal;
end

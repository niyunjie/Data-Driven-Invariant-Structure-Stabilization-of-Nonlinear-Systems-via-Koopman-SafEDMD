function diag = chart_diagnostics(S, thetaGrid, cfg)
%THEORY_CHART_DIAGNOSTICS Basic checks for known chart assumptions.

n = min(size(thetaGrid, 2), max(6, cfg.thetaFitSamples));
idx = round(linspace(1, size(thetaGrid, 2), n));
roundTrip = zeros(1, n);
invariance = zeros(1, n);
for k = 1:n
    theta = thetaGrid(:, idx(k));
    zeta = sample_ball(S.zetaDim, 0.3 * S.trainRadius, 1);
    x = S.chart.toState(theta, zeta);
    [theta2, zeta2] = S.chart.fromState(x);
    x2 = S.chart.toState(theta2, zeta2);
    roundTrip(k) = norm(x2 - x);

    [thetaPlus, zetaPlus] = S.step(theta, zeros(S.zetaDim, 1), zeros(structure_input_dim(S), 1));
    invariance(k) = norm(zetaPlus) + theta_distance(S.thetaDomain, ...
        S.nominal.g(theta), thetaPlus);
end

function m = structure_input_dim(S)
if isfield(S, "inputDim")
    m = S.inputDim;
else
    m = 1;
end
end

diag = struct();
diag.roundTripMax = max(roundTrip);
diag.roundTripMedian = median(roundTrip);
diag.nominalInvarianceMax = max(invariance);
diag.nominalInvarianceMedian = median(invariance);
diag.status = "pass";
tol = 1e-5;
if isfield(S, "chartTolerance")
    tol = S.chartTolerance;
end
if diag.roundTripMax > tol || diag.nominalInvarianceMax > tol
    diag.status = "chart_warn";
end
end

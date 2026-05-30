function eval = evaluate_structure_controller(sys, dict, K, cfg, nTrials, radius)
%EVALUATE_STRUCTURE_CONTROLLER Fast success screen.

norms = nan(sys.nSteps + 1, nTrials);
controls = nan(sys.nSteps, nTrials);
success = false(1, nTrials);

for j = 1:nTrials
    zeta = sample_ball(sys.q, radius, 1);
    norms(1, j) = norm(zeta);
    for k = 1:sys.nSteps
        zetaMeasured = measured_zeta(zeta, cfg, sys);
        z = lift_data(dict, zetaMeasured);
        v = max(min(K * z, cfg.vClip), -cfg.vClip);
        [zetaNext, ok] = structure_step(sys, zeta, v, cfg, false);
        controls(k, j) = v;
        if ~ok || norm(zetaNext) > sys.escapeRadius
            norms(k+1:end, j) = Inf;
            break;
        end
        zeta = zetaNext;
        norms(k+1, j) = norm(zeta);
    end
    success(j) = isfinite(norms(end, j)) && norms(end, j) <= sys.successTol;
end

eval = struct();
eval.successRate = mean(success);
eval.medianFinal = robust_median(norms(end, :), 2);
eval.norms = norms;
eval.controls = controls;
end

function zetaMeasured = measured_zeta(zeta, cfg, sys)
zetaMeasured = zeta;
if isfield(cfg, "feedbackNoiseStd") && cfg.feedbackNoiseStd > 0
    zetaMeasured = zetaMeasured + cfg.feedbackNoiseStd * max(sys.testRadius, 1e-12) * randn(size(zeta));
end
end

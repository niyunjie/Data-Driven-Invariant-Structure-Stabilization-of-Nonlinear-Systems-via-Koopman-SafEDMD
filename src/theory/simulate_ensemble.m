function sim = simulate_ensemble(S, dict, controller, cfg, closedLoop)
%THEORY_SIMULATE_ENSEMBLE True closed/open-loop chart simulations.

nTrials = cfg.thetaSimulationTrials;
nSteps = cfg.thetaSimulationSteps;
norms = nan(nSteps + 1, nTrials);
inputs = nan(nSteps, nTrials);
escaped = false(1, nTrials);
examples = {};

for j = 1:nTrials
    theta = theta_sample(S.thetaDomain, 1);
    radius = S.testRadius;
    if isfield(cfg, "theoryInitialRadius") && ~isempty(cfg.theoryInitialRadius)
        radius = cfg.theoryInitialRadius;
    end
    zeta = sample_ball(S.zetaDim, radius, 1);
    norms(1, j) = norm(zeta);
    zetaHist = nan(S.zetaDim, nSteps + 1);
    thetaHist = nan(size(theta, 1), nSteps + 1);
    zetaHist(:, 1) = zeta;
    thetaHist(:, 1) = theta;
    for k = 1:nSteps
        if closedLoop
            if isfield(cfg, "theoryFeedbackNoiseStd") && cfg.theoryFeedbackNoiseStd > 0
                zetaMeasured = zeta + cfg.theoryFeedbackNoiseStd * max(S.testRadius, 1e-12) * randn(size(zeta));
            else
                zetaMeasured = zeta;
            end
            z = lift_data(dict, zetaMeasured);
            K = field_eval(controller.K, theta);
            u = K * z;
            u = max(min(u, controller.inputClip), -controller.inputClip);
        else
            u = zeros(structure_input_dim(S), 1);
        end
        if closedLoop || ~isfield(S, "openLoopStep")
            [theta, zeta] = S.step(theta, zeta, u);
        else
            [theta, zeta] = S.openLoopStep(theta, zeta);
        end
        if isfield(cfg, "theoryProcessDisturbanceStd") && cfg.theoryProcessDisturbanceStd > 0
            zeta = zeta + cfg.theoryProcessDisturbanceStd * max(S.testRadius, 1e-12) * randn(size(zeta));
        end
        inputs(k, j) = norm(u);
        norms(k + 1, j) = norm(zeta);
        zetaHist(:, k + 1) = zeta;
        thetaHist(:, k + 1) = theta;
        if norm(zeta) > S.escapeRadius || any(~isfinite(zeta))
            escaped(j) = true;
            break;
        end
    end
    if numel(examples) < cfg.plotExampleCount
        examples{end+1} = struct("theta", thetaHist, "zeta", zetaHist); %#ok<AGROW>
    end
end

function m = structure_input_dim(S)
if isfield(S, "inputDim")
    m = S.inputDim;
else
    m = 1;
end
end

finalNorm = norms(end, :);
initialNorm = norms(1, :);
success = finalNorm < S.successTol & ~escaped;
sim = struct();
sim.norms = norms;
sim.inputs = inputs;
sim.escaped = escaped;
sim.successRate = mean(success, "omitnan");
sim.escapeRate = mean(escaped, "omitnan");
sim.finalMedian = median(finalNorm, "omitnan");
sim.initialMedian = median(initialNorm, "omitnan");
sim.decayRatioMedian = sim.finalMedian / max(sim.initialMedian, 1e-12);
sim.controlEnergyMedian = median(sum(inputs.^2, 1, "omitnan"), "omitnan");
sim.examples = examples;
end

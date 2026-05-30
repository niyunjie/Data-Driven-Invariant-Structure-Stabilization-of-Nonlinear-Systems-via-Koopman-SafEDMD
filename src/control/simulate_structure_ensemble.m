function sim = simulate_structure_ensemble(sys, dict, K, cfg, nTrials, radius, closedLoop)
%SIMULATE_STRUCTURE_ENSEMBLE Multi-initial-condition open/closed simulation.

norms = nan(sys.nSteps + 1, nTrials);
controls = nan(sys.nSteps, nTrials);
success = false(1, nTrials);
example = [];
examples = {};
maxExamples = min(max(1, cfg.plotExampleCount), nTrials);

for j = 1:nTrials
    zeta = sample_ball(sys.q, radius, 1);
    zetaHist = nan(sys.q, sys.nSteps + 1);
    zetaHist(:, 1) = zeta;
    norms(1, j) = norm(zeta);
    trajPieces = {};
    for k = 1:sys.nSteps
        if closedLoop
            zetaMeasured = measured_zeta(zeta, cfg, sys);
            z = lift_data(dict, zetaMeasured);
            v = max(min(K * z, cfg.vClip), -cfg.vClip);
        else
            v = 0;
        end
        keepTraj = (j <= min(8, nTrials));
        [zetaNext, ok, traj] = structure_step(sys, zeta, v, cfg, keepTraj);
        controls(k, j) = v;
        if keepTraj && ok && ~isempty(traj)
            trajPieces{end+1} = traj; %#ok<AGROW>
        end
        if ~ok || norm(zetaNext) > sys.escapeRadius
            norms(k+1:end, j) = Inf;
            break;
        end
        zeta = zetaNext;
        zetaHist(:, k+1) = zeta;
        norms(k+1, j) = norm(zeta);
    end
    success(j) = isfinite(norms(end, j)) && norms(end, j) <= sys.successTol;
    if ~isempty(trajPieces)
        thisExample = struct("zeta", zetaHist, "trajPieces", {trajPieces});
        if isempty(example)
            example = thisExample;
        end
        if numel(examples) < maxExamples
            examples{end+1} = thisExample; %#ok<AGROW>
        end
    end
end

sim = struct();
sim.norms = norms;
sim.controls = controls;
sim.success = success;
sim.successRate = mean(success);
sim.example = example;
sim.examples = examples;
end

function zetaMeasured = measured_zeta(zeta, cfg, sys)
zetaMeasured = zeta;
if isfield(cfg, "feedbackNoiseStd") && cfg.feedbackNoiseStd > 0
    zetaMeasured = zetaMeasured + cfg.feedbackNoiseStd * max(sys.testRadius, 1e-12) * randn(size(zeta));
end
end

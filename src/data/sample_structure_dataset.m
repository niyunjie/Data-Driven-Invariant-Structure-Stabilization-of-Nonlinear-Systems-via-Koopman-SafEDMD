function data = sample_structure_dataset(sys, cfg)
%SAMPLE_STRUCTURE_DATASET Collect transverse one-step data near A.

trainZeta = [];
trainEta = [];
trainV = [];

for c = 1:numel(cfg.trainControls)
    v = cfg.trainControls(c);
    [Z, E, V] = collect_structure_steps(sys, cfg, sys.nTrainPerControl, ...
        sys.trainRadius, @(n) v * ones(1, n), cfg.seed + 31*c);
    trainZeta = [trainZeta, Z]; %#ok<AGROW>
    trainEta = [trainEta, E]; %#ok<AGROW>
    trainV = [trainV, V]; %#ok<AGROW>
end

[valZeta, valEta, valV] = collect_structure_steps(sys, cfg, sys.nVal, ...
    sys.trainRadius, @(n) (2 * rand(1, n) - 1) * cfg.validationControlMax, cfg.seed + 113);

data = struct();
data.trainZeta = trainZeta;
data.trainEta = trainEta;
data.trainV = trainV;
data.valZeta = valZeta;
data.valEta = valEta;
data.valV = valV;

if isfield(cfg, "trainingNoiseStd") && cfg.trainingNoiseStd > 0
    sigma = cfg.trainingNoiseStd * max(sys.trainRadius, 1e-12);
    data.trainZeta = data.trainZeta + sigma * randn(size(data.trainZeta));
    data.trainEta = data.trainEta + sigma * randn(size(data.trainEta));
end
end

function [Zeta, Eta, V] = collect_structure_steps(sys, cfg, nWanted, radius, vSampler, seed)
rng(seed);
Zeta = zeros(sys.q, nWanted);
Eta = zeros(sys.q, nWanted);
V = zeros(1, nWanted);
count = 0;
attempts = 0;
maxAttempts = max(80, cfg.maxSampleAttemptsFactor * nWanted);

while count < nWanted && attempts < maxAttempts
    attempts = attempts + 1;
    zeta = sample_ball(sys.q, radius, 1);
    v = vSampler(1);
    [eta, ok] = structure_step(sys, zeta, v, cfg, false);
    if ok && all(isfinite(eta)) && norm(eta) < sys.escapeRadius
        count = count + 1;
        Zeta(:, count) = zeta;
        Eta(:, count) = eta;
        V(:, count) = v;
    end
end

if count < nWanted
    Zeta = Zeta(:, 1:count);
    Eta = Eta(:, 1:count);
    V = V(:, 1:count);
    warning("Only collected %d/%d samples for %s.", count, nWanted, sys.name);
end
end

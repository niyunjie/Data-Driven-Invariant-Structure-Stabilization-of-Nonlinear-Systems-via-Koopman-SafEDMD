function controller = design_controller(S, dict, model, cfg)
%THEORY_DESIGN_CONTROLLER Local LQR initialization plus interpolation.

nTheta = size(model.thetaGrid, 2);
Kvals = cell(nTheta, 1);
Q = cfg.theoryQFeature * eye(dict.N);
Q(1:S.zetaDim, 1:S.zetaDim) = cfg.theoryQZeta * eye(S.zetaDim);
m = structure_input_dim(S);
R = cfg.theoryR * eye(m);

for i = 1:nTheta
    theta = model.thetaGrid(:, i);
    A = field_eval(model.A, theta);
    B = field_eval(model.B, theta);
    [K, ok] = local_lqr(A, B, Q, R, cfg);
    if ~ok || spectral_radius(A + B*K) > 0.995
        K = fallback_gain(A, B, S, dict);
    end
    Kvals{i} = K;
end

if isfield(cfg, "theoryOptimizeController") && cfg.theoryOptimizeController
    Kvals = optimize_gain_field(S, model, Kvals, Q, cfg);
end
Kvals = smooth_gain_field(S.thetaDomain, model.thetaGrid, Kvals, cfg);

controller = struct();
controller.K = make_field(S.thetaDomain, model.thetaGrid, Kvals, cfg.theoryInterpScale);
controller.Q = Q;
controller.R = R;
controller.inputClip = cfg.theoryInputClip * max(input_scale_vec(S));
controller.localSpectralRadius = local_radii(model, controller);
end

function Kvals = optimize_gain_field(S, model, Kbase, Q, cfg)
%OPTIMIZE_GAIN_FIELD Sampled margin-aware scaling of local K(theta).

nTheta = size(model.thetaGrid, 2);
scales = cfg.theoryGainScales;
bestK = Kbase;
bestScore = score_gain_field(S, model, bestK, Q, cfg);

% First pass: global scale preserves continuity and often improves margin.
for s = scales
    trial = cell(size(Kbase));
    for i = 1:nTheta
        trial{i} = s * Kbase{i};
    end
    score = score_gain_field(S, model, trial, Q, cfg);
    if score > bestScore
        bestScore = score;
        bestK = trial;
    end
end

if isfield(cfg, "theoryLocalGainOptimizeMaxGrid") && nTheta > cfg.theoryLocalGainOptimizeMaxGrid
    Kvals = smooth_gain_field(S.thetaDomain, model.thetaGrid, bestK, cfg);
    return;
end

% Second pass: local smooth scale search, then smooth the scale field.
localScales = ones(nTheta, 1);
for i = 1:nTheta
    bestLocal = localScales(i);
    bestLocalScore = bestScore;
    for s = scales
        trial = bestK;
        trial{i} = s * Kbase{i};
        trial = smooth_gain_field(S.thetaDomain, model.thetaGrid, trial, cfg);
        score = score_gain_field(S, model, trial, Q, cfg);
        if score > bestLocalScore
            bestLocalScore = score;
            bestLocal = s;
            bestScore = score;
        end
    end
    localScales(i) = bestLocal;
end
for i = 1:nTheta
    bestK{i} = localScales(i) * Kbase{i};
end
Kvals = smooth_gain_field(S.thetaDomain, model.thetaGrid, bestK, cfg);
end

function score = score_gain_field(S, model, Kvals, Q, cfg)
nTheta = size(model.thetaGrid, 2);
rhoMax = 0;
lyapMin = Inf;
knormMax = 0;
Pvals = cell(nTheta, 1);
for i = 1:nTheta
    theta = model.thetaGrid(:, i);
    A = field_eval(model.A, theta);
    B = field_eval(model.B, theta);
    AK = A + B*Kvals{i};
    rhoMax = max(rhoMax, spectral_radius(AK));
    knormMax = max(knormMax, norm(Kvals{i}, 2));
    if rhoMax >= 1.25 || ~isfinite(rhoMax)
        score = -1e8 - 1e5*rhoMax;
        return;
    end
    Pvals{i} = Q;
end

nextIdx = nearest_nominal_indices(S, model.thetaGrid);
if isfield(cfg, "theoryGainScoreMaxIter")
    maxIter = min(cfg.theoryLyapMaxIter, cfg.theoryGainScoreMaxIter);
else
    maxIter = min(cfg.theoryLyapMaxIter, 650);
end
for iter = 1:maxIter
    Pnew = Pvals;
    maxRel = 0;
    for i = 1:nTheta
        theta = model.thetaGrid(:, i);
        A = field_eval(model.A, theta);
        B = field_eval(model.B, theta);
        AK = A + B*Kvals{i};
        Pn = Q + AK' * Pvals{nextIdx(i)} * AK;
        Pn = 0.5 * (Pn + Pn');
        if any(~isfinite(Pn(:))) || norm(Pn, "fro") > 1e10
            score = -1e7 - 1e4*rhoMax;
            return;
        end
        maxRel = max(maxRel, norm(Pn - Pvals{i}, "fro") / max(norm(Pvals{i}, "fro"), 1e-12));
        Pnew{i} = Pn;
    end
    Pvals = Pnew;
    if maxRel < max(cfg.theoryLyapTol, 1e-7)
        break;
    end
end

for i = 1:nTheta
    theta = model.thetaGrid(:, i);
    A = field_eval(model.A, theta);
    B = field_eval(model.B, theta);
    AK = A + B*Kvals{i};
    L = AK' * Pvals{nextIdx(i)} * AK - Pvals{i};
    Qtheta = -0.5 * (L + L');
    lyapMin = min(lyapMin, min(eig(Qtheta)));
end
score = 100*lyapMin - 15*rhoMax - 0.03*knormMax;
end

function nextIdx = nearest_nominal_indices(S, thetaGrid)
n = size(thetaGrid, 2);
nextIdx = zeros(n, 1);
for i = 1:n
    thetaPlus = S.nominal.g(thetaGrid(:, i));
    d = theta_distance(S.thetaDomain, thetaPlus, thetaGrid);
    [~, nextIdx(i)] = min(d(1, :));
end
end

function Kvals = smooth_gain_field(domain, thetaGrid, Kvals, cfg)
if ~isfield(cfg, "theoryGainSmoothPasses") || cfg.theoryGainSmoothPasses <= 0 || numel(Kvals) <= 2
    return;
end
for pass = 1:cfg.theoryGainSmoothPasses
    Knew = Kvals;
    for i = 1:numel(Kvals)
        d = theta_distance(domain, thetaGrid(:, i), thetaGrid);
        positive = d(d > 1e-12);
        if isempty(positive)
            continue;
        end
        scale = max(median(positive), 1e-6);
        w = exp(-(d(:).^2) / (2*scale^2));
        w = w / sum(w);
        K = zeros(size(Kvals{i}));
        for j = 1:numel(Kvals)
            K = K + w(j)*Kvals{j};
        end
        Knew{i} = K;
    end
    Kvals = Knew;
end
end

function rho = local_radii(model, controller)
n = size(model.thetaGrid, 2);
rho = zeros(n, 1);
for i = 1:n
    theta = model.thetaGrid(:, i);
    A = field_eval(model.A, theta);
    B = field_eval(model.B, theta);
    K = field_eval(controller.K, theta);
    rho(i) = spectral_radius(A + B*K);
end
end

function [K, ok] = local_lqr(A, B, Q, R, cfg)
P = Q;
K = zeros(size(B'));
ok = true;
for k = 1:cfg.theoryRiccatiMaxIter
    S = R + B' * P * B;
    if rcond(S) < 1e-12
        ok = false;
        return;
    end
    Knew = -(S \ (B' * P * A));
    Pnew = Q + A' * P * A - A' * P * B * (S \ (B' * P * A));
    Pnew = 0.5 * (Pnew + Pnew');
    if norm(Pnew - P, "fro") / max(norm(P, "fro"), 1e-12) < cfg.theoryRiccatiTol
        K = Knew;
        return;
    end
    P = Pnew;
    K = Knew;
    if any(~isfinite(P(:))) || norm(P, "fro") > 1e14
        ok = false;
        return;
    end
end
end

function K = fallback_gain(A, B, S, dict)
m = size(B, 2);
K = zeros(m, dict.N);
Bq = B(1:S.zetaDim, :);
Aq = A(1:S.zetaDim, 1:S.zetaDim);
if norm(Bq) < 1e-10
    K(1, 1:S.zetaDim) = -0.1;
else
    target = 0.35 * eye(S.zetaDim);
    K(:, 1:S.zetaDim) = -pinv(Bq) * (Aq - target);
end
end

function m = structure_input_dim(S)
if isfield(S, "inputDim")
    m = S.inputDim;
else
    m = 1;
end
end

function scale = input_scale_vec(S)
m = structure_input_dim(S);
scale = S.inputScale;
if isscalar(scale)
    scale = scale * ones(m, 1);
else
    scale = scale(:);
end
end

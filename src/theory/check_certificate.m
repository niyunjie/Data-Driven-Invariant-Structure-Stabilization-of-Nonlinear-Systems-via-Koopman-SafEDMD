function cert = check_certificate(S, dict, model, controller, cfg)
%THEORY_CHECK_CERTIFICATE Sampled chart P(theta) certificate.

thetaGrid = model.thetaGrid;
nTheta = size(thetaGrid, 2);
Q = controller.Q;
Pvals = solve_sampled_p(thetaGrid, S, model, controller, Q, cfg);
Pfield = make_field(S.thetaDomain, thetaGrid, Pvals, cfg.theoryInterpScale);

ThetaCert = theta_sample(S.thetaDomain, cfg.thetaCertificateSamples);
if nTheta > 1
    ThetaCert = [ThetaCert, thetaGrid]; %#ok<AGROW>
end

qMin = Inf;
qVals = zeros(1, size(ThetaCert, 2));
pMin = Inf;
pMax = 0;
Mbar = 0;
AKbar = 0;
lyapWorstEig = -Inf;
for k = 1:size(ThetaCert, 2)
    theta = ThetaCert(:, k);
    thetaPlus = S.nominal.g(theta);
    A = field_eval(model.A, theta);
    B = field_eval(model.B, theta);
    K = field_eval(controller.K, theta);
    AK = A + B*K;
    P = field_eval(Pfield, theta);
    Pp = field_eval(Pfield, thetaPlus);
    L = AK' * Pp * AK - P;
    Qtheta = -0.5 * (L + L');
    qHere = min(eig(Qtheta));
    qVals(k) = qHere;
    qMin = min(qMin, qHere);
    pMin = min(pMin, min(eig(0.5*(P+P'))));
    pMax = max(pMax, max(eig(0.5*(P+P'))));
    Mbar = max(Mbar, norm(Pp * AK, 2));
    AKbar = max(AKbar, norm(AK, 2));
    lyapWorstEig = max(lyapWorstEig, max(eig(0.5*(L+L'))));
end

[delta, beta, deltaTheta, residualRatio, thetaRatio] = estimate_bounds(S, dict, model, controller, cfg);
Lp = estimate_p_lipschitz(S.thetaDomain, Pfield, ThetaCert, cfg);
Lq = estimate_scalar_lipschitz(S.thetaDomain, ThetaCert, qVals, cfg);
fillDistance = estimate_fill_distance(S.thetaDomain, thetaGrid, ThetaCert);
qMinSample = qMin;
qCorrection = 0;
if isfield(cfg, "theoryCertificateGridCorrection") && cfg.theoryCertificateGridCorrection
    qCorrection = cfg.theoryGridCorrectionScale * Lq * fillDistance;
    qMin = qMin - qCorrection;
end
[sampleBestRadius, sampleBestMargin, sampleMargins] = scan_margin(cfg.theoryMarginRadii, qMinSample, pMax, Mbar, ...
    AKbar, Lp, delta, beta, deltaTheta);
[bestRadius, bestMargin, margins] = scan_margin(cfg.theoryMarginRadii, qMin, pMax, Mbar, ...
    AKbar, Lp, delta, beta, deltaTheta);

cert = struct();
cert.P = Pfield;
cert.Q = Q;
cert.pMin = pMin;
cert.pMax = pMax;
cert.qMin = qMin;
cert.qMinSample = qMinSample;
cert.qLipschitz = Lq;
cert.thetaFillDistance = fillDistance;
cert.qGridCorrection = qCorrection;
cert.Mbar = Mbar;
cert.AKbar = AKbar;
cert.Lp = Lp;
cert.delta = delta;
cert.beta = beta;
cert.deltaTheta = deltaTheta;
cert.residualRatio = residualRatio;
cert.thetaDriftRatio = thetaRatio;
cert.lyapWorstEig = lyapWorstEig;
cert.bestRadius = bestRadius;
cert.bestMargin = bestMargin;
cert.sampleBestRadius = sampleBestRadius;
cert.sampleBestMargin = sampleBestMargin;
cert.marginRadii = cfg.theoryMarginRadii;
cert.marginValues = margins;
cert.sampleMarginValues = sampleMargins;
cert.localSpectralRadiusMax = max(controller.localSpectralRadius);
cert.status = "pass";
if qMinSample <= 0
    cert.status = "schur_fail";
elseif sampleBestMargin <= 0
    cert.status = "margin_fail";
end
if cert.status == "pass" && qCorrection > 0 && bestMargin > 0
    cert.status = "sample_grid_pass";
elseif cert.status == "pass" && qCorrection > 0 && bestMargin <= 0
    cert.status = "sample_pass_grid_warn";
end
end

function Pvals = solve_sampled_p(thetaGrid, S, model, controller, Q, cfg)
n = size(thetaGrid, 2);
Pvals = cell(n, 1);
for i = 1:n
    Pvals{i} = Q;
end
nextIdx = zeros(n, 1);
for i = 1:n
    thetaPlus = S.nominal.g(thetaGrid(:, i));
    d = theta_distance(S.thetaDomain, thetaPlus, thetaGrid);
    [~, nextIdx(i)] = min(d(1, :));
end
for iter = 1:cfg.theoryLyapMaxIter
    maxRel = 0;
    Pnew = Pvals;
    for i = 1:n
        theta = thetaGrid(:, i);
        A = field_eval(model.A, theta);
        B = field_eval(model.B, theta);
        K = field_eval(controller.K, theta);
        AK = A + B*K;
        Pn = Q + AK' * Pvals{nextIdx(i)} * AK;
        Pn = 0.5 * (Pn + Pn');
        maxRel = max(maxRel, norm(Pn - Pvals{i}, "fro") / max(norm(Pvals{i}, "fro"), 1e-12));
        Pnew{i} = Pn;
    end
    Pvals = Pnew;
    if maxRel < cfg.theoryLyapTol
        return;
    end
end
end

function [delta, beta, deltaTheta, residualRatio, thetaRatio] = estimate_bounds(S, dict, model, controller, cfg)
n = cfg.thetaResidualSamples;
residualRatio = zeros(1, n);
thetaRatio = zeros(1, n);
betaLocal = zeros(1, n);
for k = 1:n
    theta = theta_sample(S.thetaDomain, 1);
    zeta = sample_ball(S.zetaDim, S.trainRadius, 1);
    z = lift_data(dict, zeta);
    K = field_eval(controller.K, theta);
    u = clip_input(K*z, controller.inputClip);
    [thetaNext, zetaNext] = S.step(theta, zeta, u);
    zPred = predict_lift(model, theta, z, u);
    residualRatio(k) = norm(lift_data(dict, zetaNext) - zPred) / max(norm(z), cfg.theoryMinDenom);
    thetaNom = S.nominal.g(theta);
    thetaRatio(k) = theta_distance(S.thetaDomain, thetaNom, thetaNext) / ...
        max(norm(zeta) + norm(u), cfg.theoryMinDenom);
    BT = field_eval(model.Btilde, theta);
    betaLocal(k) = norm(BT, 2) * norm(K, 2);
end
residualRatio = max(residualRatio(isfinite(residualRatio)));
if isempty(residualRatio); residualRatio = Inf; end
thetaRatio = max(thetaRatio(isfinite(thetaRatio)));
if isempty(thetaRatio); thetaRatio = Inf; end
delta = residualRatio;
beta = max(betaLocal(isfinite(betaLocal)));
if isempty(beta); beta = Inf; end
deltaTheta = thetaRatio;
end

function u = clip_input(u, clip)
u = max(min(u, clip), -clip);
end

function Lp = estimate_p_lipschitz(domain, Pfield, Theta, cfg)
n = size(Theta, 2);
Lp = cfg.theoryLpFloor;
for i = 1:min(n, 120)
    for j = i+1:min(n, 120)
        d = theta_distance(domain, Theta(:, i), Theta(:, j));
        if d > 1e-9
            Pi = field_eval(Pfield, Theta(:, i));
            Pj = field_eval(Pfield, Theta(:, j));
            Lp = max(Lp, norm(Pi - Pj, 2) / d);
        end
    end
end
end

function L = estimate_scalar_lipschitz(domain, Theta, values, cfg)
n = min(size(Theta, 2), 160);
L = cfg.theoryLpFloor;
for i = 1:n
    for j = i+1:n
        d = theta_distance(domain, Theta(:, i), Theta(:, j));
        if d > 1e-9
            L = max(L, abs(values(i) - values(j)) / d);
        end
    end
end
end

function h = estimate_fill_distance(domain, thetaGrid, ThetaProbe)
if size(thetaGrid, 2) <= 1
    h = 0;
    return;
end
D = theta_distance(domain, ThetaProbe, thetaGrid);
h = max(min(D, [], 2));
end

function [bestRadius, bestMargin, margins] = scan_margin(radii, qMin, pMax, Mbar, AKbar, Lp, delta, beta, deltaTheta)
margins = zeros(size(radii));
for i = 1:numel(radii)
    rho = radii(i);
    gamma = delta + beta*rho;
    margins(i) = qMin - 2*Mbar*gamma - pMax*gamma^2 - ...
        Lp*deltaTheta*rho*(AKbar + gamma)^2;
end
ok = find(margins > 0);
if isempty(ok)
    bestRadius = 0;
    bestMargin = max(margins);
else
    bestRadius = radii(ok(end));
    bestMargin = max(margins);
end
end

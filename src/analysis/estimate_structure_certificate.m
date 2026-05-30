function cert = estimate_structure_certificate(sys, dict, model, K, cfg)
%ESTIMATE_STRUCTURE_CERTIFICATE Empirical proportional residual certificate.

n = cfg.nTheorySamples;
zNorm = nan(1, n);
uNorm = nan(1, n);
rNorm = nan(1, n);
bound = nan(1, n);

for i = 1:n
    zeta = sample_ball(sys.q, sys.testRadius, 1);
    z = lift_data(dict, zeta);
    v = max(min(K * z, cfg.vClip), -cfg.vClip);
    [eta, ok] = structure_step(sys, zeta, v, cfg, false);
    if ok
        zTrue = lift_data(dict, eta);
        zPred = predict_lift(model, z, v);
        residual = zTrue(1:sys.q) - zPred(1:sys.q);
        zNorm(i) = norm(zeta);
        uNorm(i) = abs(v);
        rNorm(i) = norm(residual);
    end
end

mask = isfinite(rNorm);
coef = fit_positive_bound(zNorm(mask), uNorm(mask), rNorm(mask));
bound(mask) = coef(1) * zNorm(mask) + coef(2) * uNorm(mask);

cert = struct();
cert.cZeta = coef(1);
cert.cU = coef(2);
cert.zNorm = zNorm;
cert.uNorm = uNorm;
cert.rNorm = rNorm;
cert.bound = bound;
cert.coverage = mean(rNorm(mask) <= bound(mask) + 1e-12);
end

function c = fit_positive_bound(z, u, y)
if isempty(y)
    c = [Inf; Inf];
    return;
end
epsVal = 1e-12;
c1Min = 0;
zOnly = u <= epsVal & z > epsVal;
if any(zOnly)
    c1Min = max(y(zOnly) ./ z(zOnly));
end
c1Max = max(y ./ max(z, epsVal));
grid = unique([c1Min, linspace(c1Min, max(c1Min, c1Max), 400)]);
best = [c1Max; 0];
bestScore = Inf;
for c1 = grid
    residual = y - c1 * z;
    need = residual > 0;
    if any(need & u <= epsVal)
        continue;
    end
    c2 = 0;
    if any(need)
        c2 = max(residual(need) ./ max(u(need), epsVal));
    end
    score = c1 + c2;
    if score < bestScore
        bestScore = score;
        best = [c1; c2];
    end
end
scale = max(y ./ max(best(1) * z + best(2) * u, epsVal));
c = max(scale, 1) * max(best, 0);
end

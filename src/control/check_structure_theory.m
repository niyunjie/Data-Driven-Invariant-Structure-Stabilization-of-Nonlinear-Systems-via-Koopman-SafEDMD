function theory = check_structure_theory(sys, dict, model, K, cfg, estimateResidual)
%CHECK_STRUCTURE_THEORY Schur/Lyapunov/small-gain diagnostics.

if nargin < 6
    estimateResidual = true;
end
AK = model.A + model.B0 * K;
rhoAK = spectral_radius(AK);
isSchur = isfinite(rhoAK) && rhoAK < 1 - 1e-6;
Q = sys.lqrQFeature * eye(dict.N);
Q(1:sys.q, 1:sys.q) = sys.lqrQState * eye(sys.q);

P = nan(dict.N);
commonP = false;
smallGainMargin = -Inf;
rhoZ = estimate_lift_radius(dict, sys.testRadius, 300);

if estimateResidual
    cbarK = estimate_closed_loop_residual(sys, dict, model, K, cfg);
else
    cbarK = 0.05;
end
epsRho = Inf;

if isSchur
    [Ptry, ok] = solve_discrete_lyap_iter(AK, Q, cfg);
    if ok
        P = Ptry;
        commonP = true;
        bilinear = norm(model.Btilde, 2) * norm(K, 2) * rhoZ;
        epsRho = bilinear + cbarK;
        smallGainMargin = min(eig(Q)) - ...
            (2 * norm(AK' * P, 2) * epsRho + norm(P, 2) * epsRho^2);
    end
end

theory = struct();
theory.AK = AK;
theory.rhoAK = rhoAK;
theory.isSchur = isSchur;
theory.Q = Q;
theory.P = P;
theory.commonP = commonP;
theory.smallGainMargin = smallGainMargin;
theory.rhoZ = rhoZ;
theory.cbarK = cbarK;
theory.epsRho = epsRho;
end

function rho = estimate_lift_radius(dict, radius, n)
Zeta = sample_ball(dict.q, radius, n);
Z = lift_data(dict, Zeta);
rho = max(vecnorm(Z, 2, 1));
end

function cbar = estimate_closed_loop_residual(sys, dict, model, K, cfg)
ratios = nan(1, cfg.nTheorySamples);
for i = 1:cfg.nTheorySamples
    zeta = sample_ball(sys.q, sys.testRadius, 1);
    z = lift_data(dict, zeta);
    v = max(min(K * z, cfg.vClip), -cfg.vClip);
    [eta, ok] = structure_step(sys, zeta, v, cfg, false);
    if ok
        zTrue = lift_data(dict, eta);
        zPred = predict_lift(model, z, v);
        ratios(i) = norm(zTrue - zPred) / max(norm(z), cfg.minTheoryDenom);
    end
end
finite = ratios(isfinite(ratios));
if isempty(finite)
    cbar = Inf;
else
    cbar = max(finite);
end
end

function [P, ok] = solve_discrete_lyap_iter(A, Q, cfg)
P = Q;
ok = true;
for k = 1:cfg.lyapMaxIter
    Pnew = Q + A' * P * A;
    Pnew = 0.5 * (Pnew + Pnew');
    if norm(Pnew - P, "fro") / max(norm(P, "fro"), 1e-12) < cfg.lyapTol
        P = Pnew;
        return;
    end
    P = Pnew;
    if any(~isfinite(P(:))) || norm(P, "fro") > 1e14
        ok = false;
        return;
    end
end
ok = false;
end

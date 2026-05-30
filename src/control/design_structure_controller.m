function controller = design_structure_controller(model, dict, sys, cfg)
%DESIGN_STRUCTURE_CONTROLLER LQR-style lifted feedback v = K z.

N = dict.N;
Q = sys.lqrQFeature * eye(N);
Q(1:sys.q, 1:sys.q) = sys.lqrQState * eye(sys.q);
R = sys.lqrR;

[Kplace, placeOk] = siso_pole_placement(model.A, model.B0);
[Klqr, lqrOk] = discrete_lqr_iter(model.A, model.B0, Q, R, cfg);

if placeOk && (~lqrOk || spectral_radius(model.A + model.B0 * Kplace) <= spectral_radius(model.A + model.B0 * Klqr))
    K = Kplace;
elseif lqrOk
    K = Klqr;
else
    K = coordinate_fallback_gain(model, sys);
end

controller = struct();
controller.Kbase = K;
controller.Q = Q;
controller.R = R;
end

function [K, ok] = siso_pole_placement(A, B)
N = size(A, 1);
K = zeros(1, N);
ok = false;
if size(B, 2) ~= 1 || N > 9
    return;
end
C = zeros(N, N);
C(:, 1) = B;
for i = 2:N
    C(:, i) = A * C(:, i-1);
end
if rank(C, 1e-8) < N || cond(C) > 1e9
    return;
end
poles = linspace(0.18, 0.58, N);
coeffs = poly(poles);
phiA = zeros(N);
for i = 1:(N + 1)
    power = N + 1 - i;
    if power == 0
        phiA = phiA + coeffs(i) * eye(N);
    else
        phiA = phiA + coeffs(i) * (A ^ power);
    end
end
eN = zeros(1, N);
eN(end) = 1;
K = -eN * (C \ phiA);
ok = all(isfinite(K)) && spectral_radius(A + B * K) < 0.99;
end

function K = coordinate_fallback_gain(model, sys)
K = zeros(1, model.N);
Aq = model.A(1:sys.q, 1:sys.q);
Bq = model.B0(1:sys.q, :);
if sys.q == 1
    b = Bq(1);
    if abs(b) < 1e-8
        K(1) = -0.5;
    else
        K(1) = (0.35 - Aq(1, 1)) / b;
    end
else
    K(1:sys.q) = -0.35 * Bq';
end
end

function [K, ok] = discrete_lqr_iter(A, B, Q, R, cfg)
P = Q;
ok = true;
K = zeros(size(B'));
for k = 1:cfg.riccatiMaxIter
    S = R + B' * P * B;
    if rcond(S) < 1e-12
        ok = false;
        return;
    end
    Knew = -(S \ (B' * P * A));
    Pnew = Q + A' * P * A - A' * P * B * (S \ (B' * P * A));
    Pnew = 0.5 * (Pnew + Pnew');
    if norm(Pnew - P, "fro") / max(norm(P, "fro"), 1e-12) < cfg.riccatiTol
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

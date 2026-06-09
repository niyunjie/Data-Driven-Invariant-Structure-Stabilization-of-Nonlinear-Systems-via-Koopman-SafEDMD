function model = fit_transverse_model(S, dict, thetaGrid, data, cfg)
%THEORY_FIT_TRANSVERSE_MODEL Fit sampled A(theta),B(theta),Btilde(theta).

nTheta = size(thetaGrid, 2);
Avals = cell(nTheta, 1);
Bvals = cell(nTheta, 1);
BTvals = cell(nTheta, 1);
rmse = zeros(nTheta, 1);
N = dict.N;

for i = 1:nTheta
    theta = thetaGrid(:, i);
    d = theta_distance(S.thetaDomain, theta, data.theta);
    if nTheta == 1
        idxLocal = true(1, size(data.theta, 2));
    else
        [~, order] = sort(d(1, :), "ascend");
        keep = min(numel(order), max(60, numel(cfg.theoryTrainControls) * cfg.zetaTrainPerThetaControl * 2));
        idxLocal = false(1, size(data.theta, 2));
        idxLocal(order(1:keep)) = true;
    end

    Zx = data.Z(:, idxLocal);
    Zy = data.ZNext(:, idxLocal);
    U = data.u(:, idxLocal);
    m = size(U, 1);
    idx0 = vecnorm(U, 2, 1) < 1e-12;
    if nnz(idx0) >= N
        A = ridge_solve(Zy(:, idx0), Zx(:, idx0), cfg.theoryRidge);
    else
        A = ridge_solve(Zy, Zx, cfg.theoryRidge);
    end

    idx = ~idx0;
    if nnz(idx) < 4
        C = zeros(N, m + N*m);
    else
        Uloc = U(:, idx);
        Zloc = Zx(:, idx);
        Xreg = [Uloc; kron_columns(Uloc, Zloc)];
        Err = Zy(:, idx) - A * Zx(:, idx);
        C = ridge_solve(Err, Xreg, cfg.theoryRidge);
    end
    B = C(:, 1:m);
    BT = C(:, (m + 1):end);
    pred = A * Zx + B * U + BT * kron_columns(U, Zx);
    rmse(i) = sqrt(mean(sum((Zy - pred).^2, 1), "omitnan"));

    Avals{i} = A;
    Bvals{i} = B;
    BTvals{i} = BT;
end

model = struct();
model.domain = S.thetaDomain;
model.thetaGrid = thetaGrid;
model.A = make_field(S.thetaDomain, thetaGrid, Avals, cfg.theoryInterpScale);
model.B = make_field(S.thetaDomain, thetaGrid, Bvals, cfg.theoryInterpScale);
model.Btilde = make_field(S.thetaDomain, thetaGrid, BTvals, cfg.theoryInterpScale);
model.localRmse = rmse;
model.fitRmse = mean(rmse, "omitnan");
model.validation = validate_model(S, dict, model, data);
model.N = N;
model.q = dict.q;
end

function validation = validate_model(S, dict, model, data)
n = size(data.valZ, 2);
errZ = zeros(1, n);
errZeta = zeros(1, n);
thetaDrift = zeros(1, n);
for k = 1:n
    theta = data.valTheta(:, k);
    z = data.valZ(:, k);
    u = data.valU(:, k);
    zPred = predict_lift(model, theta, z, u);
    zetaPred = zPred(1:dict.q);
    errZ(k) = norm(data.valZNext(:, k) - zPred);
    errZeta(k) = norm(data.valZetaNext(:, k) - zetaPred);
    thetaNom = S.nominal.g(theta);
    thetaDrift(k) = theta_distance(S.thetaDomain, thetaNom, data.valThetaNext(:, k));
end
validation = struct();
validation.liftRmse = sqrt(mean(errZ.^2, "omitnan"));
validation.zetaRmse = sqrt(mean(errZeta.^2, "omitnan"));
validation.thetaDriftMax = max(thetaDrift);
validation.thetaDriftMedian = median(thetaDrift);
end

function KUZ = kron_columns(U, Z)
m = size(U, 1);
N = size(Z, 1);
n = size(Z, 2);
KUZ = zeros(N*m, n);
for k = 1:n
    KUZ(:, k) = kron(U(:, k), Z(:, k));
end
end

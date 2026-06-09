function data = sample_dataset(S, thetaGrid, dict, cfg)
%THEORY_SAMPLE_DATASET Sample theta,zeta,u -> theta+,zeta+.

m = input_dim(S);
controls = training_controls(S, cfg);
nTheta = size(thetaGrid, 2);
nPer = cfg.zetaTrainPerThetaControl;
nTotal = nTheta * size(controls, 2) * nPer;

Theta = zeros(size(thetaGrid, 1), nTotal);
Zeta = zeros(S.zetaDim, nTotal);
U = zeros(m, nTotal);
ThetaNext = zeros(size(thetaGrid, 1), nTotal);
ZetaNext = zeros(S.zetaDim, nTotal);

count = 0;
for i = 1:nTheta
    theta = thetaGrid(:, i);
    for c = 1:size(controls, 2)
        u = controls(:, c);
        for j = 1:nPer
            count = count + 1;
            zeta = sample_ball(S.zetaDim, S.trainRadius, 1);
            [tp, zp] = S.step(theta, zeta, u);
            if cfg.theoryTrainingNoiseStd > 0
                zetaMeasured = zeta + cfg.theoryTrainingNoiseStd * S.trainRadius * randn(size(zeta));
                zpMeasured = zp + cfg.theoryTrainingNoiseStd * S.trainRadius * randn(size(zp));
            else
                zetaMeasured = zeta;
                zpMeasured = zp;
            end
            Theta(:, count) = theta;
            Zeta(:, count) = zetaMeasured;
            U(:, count) = u(:);
            ThetaNext(:, count) = tp;
            ZetaNext(:, count) = zpMeasured;
        end
    end
end

nVal = nTheta * cfg.zetaValPerTheta;
ValTheta = zeros(size(thetaGrid, 1), nVal);
ValZeta = zeros(S.zetaDim, nVal);
ValU = zeros(m, nVal);
ValThetaNext = zeros(size(thetaGrid, 1), nVal);
ValZetaNext = zeros(S.zetaDim, nVal);
for k = 1:nVal
    theta = thetaGrid(:, randi(nTheta));
    zeta = sample_ball(S.zetaDim, S.trainRadius, 1);
    u = input_scale_vec(S) .* cfg.theoryValidationControlMax .* (2*rand(m, 1) - 1);
    [tp, zp] = S.step(theta, zeta, u);
    if cfg.theoryTrainingNoiseStd > 0
        zetaMeasured = zeta + cfg.theoryTrainingNoiseStd * S.trainRadius * randn(size(zeta));
        zpMeasured = zp + cfg.theoryTrainingNoiseStd * S.trainRadius * randn(size(zp));
    else
        zetaMeasured = zeta;
        zpMeasured = zp;
    end
    ValTheta(:, k) = theta;
    ValZeta(:, k) = zetaMeasured;
    ValU(:, k) = u(:);
    ValThetaNext(:, k) = tp;
    ValZetaNext(:, k) = zpMeasured;
end

data = struct();
data.theta = Theta;
data.zeta = Zeta;
data.u = U;
data.thetaNext = ThetaNext;
data.zetaNext = ZetaNext;
data.Z = lift_data(dict, Zeta);
data.ZNext = lift_data(dict, ZetaNext);
data.valTheta = ValTheta;
data.valZeta = ValZeta;
data.valU = ValU;
data.valThetaNext = ValThetaNext;
data.valZetaNext = ValZetaNext;
data.valZ = lift_data(dict, ValZeta);
data.valZNext = lift_data(dict, ValZetaNext);
end

function m = input_dim(S)
if isfield(S, "inputDim")
    m = S.inputDim;
else
    m = 1;
end
end

function controls = training_controls(S, cfg)
m = input_dim(S);
scale = input_scale_vec(S);
if m == 1
    controls = cfg.theoryTrainControls(:)' .* scale;
    return;
end
levels = [-1, 0, 1];
grids = cell(1, m);
[grids{:}] = ndgrid(levels);
n = numel(grids{1});
raw = zeros(m, n);
for i = 1:m
    raw(i, :) = grids{i}(:)';
end
controls = raw .* scale;
end

function scale = input_scale_vec(S)
m = input_dim(S);
scale = S.inputScale;
if isscalar(scale)
    scale = scale * ones(m, 1);
else
    scale = scale(:);
end
end

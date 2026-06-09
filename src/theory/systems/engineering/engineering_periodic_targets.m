function targets = engineering_periodic_targets(spec, branches, cfg)
%ENGINEERING_PERIODIC_TARGETS Extract phase-indexed steady response curves.

if isfield(cfg, "engineeringSettlePeriods")
    settlePeriods = cfg.engineeringSettlePeriods;
else
    settlePeriods = 240;
end
n = max(180, cfg.orbitChartSamples);
opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol);
targets = repmat(empty_target(), 1, numel(branches));

for i = 1:numel(branches)
    x0 = branches(i).initial(:);
    x0(end) = 0;
    settleTime = settlePeriods * spec.period;
    [~, Xsettle] = ode45(@(~, x) spec.rhs(x, 0), [0, settleTime], x0, opts);
    xStart = Xsettle(end, :)';
    xStart(end) = 0;

    tGrid = linspace(0, spec.period, n + 1);
    [~, Xperiod] = ode45(@(~, x) spec.rhs(x, 0), tGrid, xStart, opts);
    X = Xperiod';
    closure = norm(X(1:end-1, end) - X(1:end-1, 1));
    X = X(:, 1:end-1);
    X(end, :) = mod(X(end, :), 2*pi);
    thetaGrid = X(end, :);
    thetaGrid = enforce_uniform_phase(thetaGrid, n);
    X(end, :) = thetaGrid;

    target = empty_target();
    target.id = string(branches(i).id);
    target.name = string(branches(i).name);
    target.source = "steady forced response from full continuous flow";
    target.thetaGrid = thetaGrid;
    target.X = X;
    target.plotX = [X, X(:, 1)];
    target.period = spec.period;
    target.dt = cfg.orbitStepFraction * spec.period;
    target.omega = spec.Omega * target.dt;
    target.residual = closure;
    target.signature = response_signature(X);
    target.initial = x0;
    targets(i) = target;
end
end

function target = empty_target()
target = struct("id", "", "name", "", "source", "", ...
    "thetaGrid", [], "X", [], "plotX", [], "period", NaN, ...
    "dt", NaN, "omega", NaN, "residual", NaN, ...
    "signature", struct(), "initial", []);
end

function thetaGrid = enforce_uniform_phase(thetaGrid, n)
if numel(thetaGrid) ~= n || any(~isfinite(thetaGrid))
    thetaGrid = linspace(0, 2*pi, n + 1);
    thetaGrid = thetaGrid(1:end-1);
else
    thetaGrid = mod(thetaGrid(:)', 2*pi);
    thetaGrid = thetaGrid - thetaGrid(1);
    thetaGrid = mod(thetaGrid, 2*pi);
end
end

function sig = response_signature(X)
phys = X(1:end-1, :);
amp = max(phys, [], 2) - min(phys, [], 2);
sig = struct();
sig.amplitude = amp;
sig.rms = sqrt(mean(phys.^2, 2));
sig.maxAbs = max(abs(phys), [], 2);
end

function targetLines = lorenz_wing_target_lines(p, equilibria, cfg)
%LORENZ_WING_TARGET_LINES Search wing-local Lorenz trajectory-line targets.

[X, dt] = cached_lorenz_attractor(p, cfg);
wingNames = ["positive", "negative"];
centers = {equilibria(:, 2), equilibria(:, 3)};
candidates = cell(1, numel(wingNames));
for w = 1:numel(wingNames)
    candidates{w} = find_full_system_wing_candidates(wingNames(w), X, dt, centers{w});
end

targetLines = struct();
targetLines.X = X;
targetLines.dt = dt;
targetLines.wingNames = wingNames;
targetLines.candidates = candidates;
targetLines.makeOrbit = @(seed, wing, useU0) build_trajectory_line_orbit(seed, wing, p, useU0, cfg);
end

function [X, dt] = cached_lorenz_attractor(p, cfg)
cacheOk = isfield(cfg, "useUpoCache") && cfg.useUpoCache && isfield(cfg, "cacheDir");
cachePath = "";
cacheVersion = 1;
if cacheOk
    ensure_dir(cfg.cacheDir);
    cachePath = fullfile(cfg.cacheDir, "lorenz_full_attractor_sample_v1.mat");
    if exist(cachePath, "file") == 2
        C = load(cachePath, "X", "dt", "cacheInfo");
        if isfield(C, "X") && isfield(C, "dt") && isfield(C, "cacheInfo") && ...
                isequaln(C.cacheInfo.params, p) && C.cacheInfo.version == cacheVersion
            X = C.X;
            dt = C.dt;
            return;
        end
    end
end

[X, dt] = sample_full_lorenz_attractor(p);
if cacheOk
    cacheInfo = struct("params", p, "version", cacheVersion); %#ok<NASGU>
    try
        save(cachePath, "X", "dt", "cacheInfo");
    catch
    end
end
end

function [X, dt] = sample_full_lorenz_attractor(p)
dyn = lorenz_dynamics();
dt = 0.01;
tBurn = 45;
tTotal = 1500;
x = [1; 1; 20];
for k = 1:round(tBurn/dt)
    x = dyn.rk4(x, p, dt);
end
n = round(tTotal/dt);
X = zeros(3, n);
for k = 1:n
    x = dyn.rk4(x, p, dt);
    X(:, k) = x;
end
end

function candidates = find_full_system_wing_candidates(wing, X, dt, center)
if strcmpi(string(wing), "positive")
    signWanted = 1;
else
    signWanted = -1;
end
n = size(X, 2);
minGap = round(0.60 / dt);
maxGap = round(7.5 / dt);
step = 3;
maxCandidates = 120;
candidates = repmat(empty_candidate(wing), maxCandidates, 1);

wingMask = signWanted * X(1, :) > 1.0;
for i = 1:step:(n - maxGap)
    if ~wingMask(i)
        continue;
    end
    js = (i + minGap):step:min(i + maxGap, n);
    js = js(wingMask(js));
    for jj = 1:numel(js)
        j = js(jj);
        segment = X(:, i:j);
        if any(signWanted * segment(1, :) < -0.15)
            continue;
        end
        locality = mean(signWanted * segment(1, :) > 0);
        radial = median(vecnorm(segment - center(:), 2, 1));
        if locality < 0.985 || radial < 0.25
            continue;
        end
        closeDist = norm(X(:, j) - X(:, i));
        period = (j - i) * dt;
        score = 2.5*locality - closeDist - 0.03*abs(period - 1.6) - 0.002*radial;
        candidates = insert_candidate(candidates, score, X(:, i), period, closeDist, ...
            wing, i, j, locality, radial, segment);
    end
end
valid = isfinite([candidates.score]);
candidates = candidates(valid);
if isempty(candidates)
    error("No full-system Lorenz wing candidates found for %s wing.", wing);
end
end

function c = empty_candidate(wing)
c = struct("score", -Inf, "x0", zeros(3, 1), "period", 1, ...
    "closeReturnDistance", Inf, "wing", string(wing), ...
    "idxStart", 1, "idxEnd", 2, "wingLocality", 0, ...
    "medianRadius", 0, "segment", zeros(3, 2));
end

function candidates = insert_candidate(candidates, score, x0, period, d, wing, idxStart, idxEnd, locality, radial, segment)
[worstScore, worstIdx] = min([candidates.score]);
if score <= worstScore
    return;
end
for k = 1:numel(candidates)
    if isfinite(candidates(k).score) && norm(candidates(k).x0 - x0) < 0.45 ...
            && abs(candidates(k).period - period) < 0.10
        if score > candidates(k).score
            candidates(k) = make_candidate(score, x0, period, d, wing, idxStart, idxEnd, locality, radial, segment);
        end
        return;
    end
end
candidates(worstIdx) = make_candidate(score, x0, period, d, wing, idxStart, idxEnd, locality, radial, segment);
[~, order] = sort([candidates.score], "descend", "MissingPlacement", "last");
candidates = candidates(order);
end

function c = make_candidate(score, x0, period, d, wing, idxStart, idxEnd, locality, radial, segment)
c = struct("score", score, "x0", x0(:), "period", period, ...
    "closeReturnDistance", d, "wing", string(wing), ...
    "idxStart", idxStart, "idxEnd", idxEnd, "wingLocality", locality, ...
    "medianRadius", radial, "segment", segment);
end

function orbit = build_trajectory_line_orbit(seed, wing, p, useU0, cfg)
dyn = lorenz_dynamics();
n = cfg.orbitChartSamples;
X = resample_closed_curve(seed.segment, n);
period = seed.period;
velocity = periodic_curve_velocity(X, period);
flowMismatch = zeros(3, n);
for i = 1:n
    flowMismatch(:, i) = velocity(:, i) - dyn.rhs(X(:, i), p);
end
if useU0
    nominalVec = flowMismatch;
    source = "controlled_nominal_u0";
    residual = seed.closeReturnDistance;
else
    nominalVec = zeros(3, n);
    source = "wing_trajectory_line_no_u0";
    residual = sqrt(mean(vecnorm(flowMismatch, 2, 1).^2, "omitnan"));
end
orbit = finalize_orbit(X, velocity, nominalVec, period, wing, ...
    source, residual, p, cfg);
orbit.discovery = seed;
orbit.originalFlowMismatchRms = sqrt(mean(vecnorm(flowMismatch, 2, 1).^2, "omitnan"));
end

function X = resample_closed_curve(segment, n)
segment = segment(:, all(isfinite(segment), 1));
if size(segment, 2) < 3
    error("Degenerate Lorenz wing segment.");
end
if norm(segment(:, end) - segment(:, 1)) > 1e-12
    segment = [segment, segment(:, 1)];
end
d = [0, cumsum(vecnorm(diff(segment, 1, 2), 2, 1))];
if d(end) < 1e-10
    error("Degenerate Lorenz wing reference segment.");
end
s = linspace(0, d(end), n + 1);
s = s(1:end-1);
X = zeros(3, n);
for r = 1:3
    X(r, :) = interp1(d, segment(r, :), s, "pchip");
end
X = smooth_periodic_rows(X, 2);
end

function X = smooth_periodic_rows(X, passes)
n = size(X, 2);
for pass = 1:passes
    X = 0.18*X(:, [n, 1:n-1]) + 0.64*X + 0.18*X(:, [2:n, 1]);
end
end

function V = periodic_curve_velocity(X, period)
n = size(X, 2);
dt = period / n;
V = (X(:, [2:n, 1]) - X(:, [n, 1:n-1])) / (2*dt);
end

function orbit = finalize_orbit(X, velocity, nominalVec, period, wing, source, residual, p, cfg)
n = size(X, 2);
frames = orbit_frames_from_velocity(velocity);
transverseG = transverse_input_directions(frames);
thetaGrid = linspace(0, 2*pi, n + 1);
thetaGrid = thetaGrid(1:end-1);
nPlot = max(1200, 4*n);
thetaPlot = linspace(0, 2*pi, nPlot);
plotX = zeros(3, nPlot);
for k = 1:nPlot
    plotX(:, k) = periodic_interp(thetaGrid, X, thetaPlot(k));
end
nomNorm = vecnorm(nominalVec, 2, 1);
orbit = struct();
orbit.thetaGrid = thetaGrid;
orbit.X = X;
orbit.plotX = plotX;
orbit.frames = frames;
orbit.velocity = velocity;
orbit.nominalControlVec = nominalVec;
orbit.transverseG = transverseG;
orbit.period = period;
orbit.dt = cfg.orbitStepFraction * period;
orbit.wing = string(wing);
orbit.source = string(source);
orbit.residual = residual;
orbit.nominalControlRms = sqrt(mean(nomNorm.^2, "omitnan"));
orbit.nominalControlMax = max(nomNorm);
orbit.wingLocality = orbit_wing_locality(X, wing);
orbit.params = p;
end

function frames = orbit_frames_from_velocity(velocity)
n = size(velocity, 2);
frames = zeros(3, 2, n);
for i = 1:n
    tangent = velocity(:, i) / max(norm(velocity(:, i)), 1e-12);
    ref = [0; 0; 1];
    if abs(dot(ref, tangent)) > 0.92
        ref = [0; 1; 0];
    end
    e1 = ref - tangent * dot(tangent, ref);
    e1 = e1 / max(norm(e1), 1e-12);
    e2 = cross(tangent, e1);
    e2 = e2 / max(norm(e2), 1e-12);
    frames(:, :, i) = [e1, e2];
end
end

function G = transverse_input_directions(frames)
n = size(frames, 3);
G = zeros(3, 2, n);
for i = 1:n
    G(:, :, i) = frames(:, :, i);
end
end

function locality = orbit_wing_locality(X, wing)
if strcmpi(string(wing), "positive")
    locality = mean(X(1, :) > 0);
else
    locality = mean(X(1, :) < 0);
end
end

function Y = periodic_interp(thetaGrid, values, theta)
n = numel(thetaGrid);
pos = mod(theta, 2*pi) / (2*pi) * n + 1;
i0 = floor(pos);
alpha = pos - i0;
i0 = mod(i0 - 1, n) + 1;
i1 = mod(i0, n) + 1;
Y = (1 - alpha) * values(:, i0) + alpha * values(:, i1);
end

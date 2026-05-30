function sys = factory_upo(kind, cfg, name, label, params, xInit, inputScale, trainRadius, testRadius)
%FACTORY_UPO Chaotic UPO represented by a local section chart.

switch kind
    case "rossler"
        ode = @(t, x, u) rossler_ode(t, x, u, params);
        escapeRadius = 5.0; successTol = 0.06; maxReturn = 10; nCross = 220; tMax = 25;
        qState = 110; lqrR = 1.05;
    case "lorenz"
        ode = @(t, x, u) lorenz_ode(t, x, u, params);
        escapeRadius = 8.0; successTol = 0.018; maxReturn = 12; nCross = 260; tMax = 12;
        qState = 140; lqrR = 1.15;
    case "halvorsen"
        ode = @(t, x, u) halvorsen_ode(t, x, u, params);
        escapeRadius = 6.0; successTol = 0.06; maxReturn = 14; nCross = 260; tMax = 30;
        qState = 110; lqrR = 1.05;
end

section = canonical_x_section();
target = cached_or_discovered_upo(name, kind, params, ode, xInit, section, 1, maxReturn, nCross, cfg);

sys = base_structure_system(name, label, "chaotic_upo", "unstable_periodic_orbit", 2, 3);
sys.chartType = "section_return";
sys.returnMode = "section";
sys.returnCount = target.returnCount;
sys.period = target.period;
sys.tMax = tMax;
sys.eventDirection = 1;
sys.ode = ode;
sys.section = section;
sys.section.point = target.point;
sys.section.basis = section.basis;
sys.chart = make_chart(target.point, section.basis);
sys.p = target.point;
sys.target = target;
sys.chaosInit = xInit;
sys.structureTrajectory = @(cfgLocal) one_structure_trajectory(sys, cfgLocal);
sys.inputScale = inputScale;
sys.trainRadius = trainRadius;
sys.testRadius = testRadius;
sys.escapeRadius = escapeRadius;
sys.successTol = successTol;
sys.nTrainPerControl = choose_by_mode(cfg, 180, 2200);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 660; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 800);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = qState;
sys.lqrQFeature = 0.02;
sys.lqrR = lqrR;
end

function target = cached_or_discovered_upo(name, kind, params, ode, xInit, section, direction, maxReturn, nCross, cfg)
cacheOk = isfield(cfg, "useUpoCache") && cfg.useUpoCache && isfield(cfg, "cacheDir");
cachePath = "";
if cacheOk
    ensure_dir(cfg.cacheDir);
    cachePath = fullfile(cfg.cacheDir, sprintf("%s_upo_target.mat", char(name)));
    if exist(cachePath, "file") == 2
        S = load(cachePath, "target", "cacheInfo");
        if isfield(S, "target") && isfield(S, "cacheInfo") ...
                && strcmp(S.cacheInfo.kind, char(kind)) ...
                && isequaln(S.cacheInfo.params, params) ...
                && isequaln(S.cacheInfo.xInit, xInit)
            target = S.target;
            return;
        end
    end
end

target = discover_upo_on_section(ode, xInit, section, direction, maxReturn, nCross, cfg);
if cacheOk
    cacheInfo = struct("kind", char(kind), "params", params, "xInit", xInit); %#ok<NASGU>
    try
        save(cachePath, "target", "cacheInfo");
    catch
    end
end
end

function section = canonical_x_section()
section = struct();
section.normal = [1; 0; 0];
section.point = [0; 0; 0];
section.basis = [0 0; 1 0; 0 1];
end

function target = discover_upo_on_section(ode, xInit, section, direction, maxReturnCount, nCross, cfg)
crossings = collect_section_crossings(ode, xInit, section, direction, nCross, cfg);
coords = section.basis' * (crossings - section.point);

best = struct("dist", Inf, "i", 1, "m", 1);
for m = 1:maxReturnCount
    for i = 1:(size(coords, 2) - m)
        d = norm(coords(:, i + m) - coords(:, i));
        score = d + 2e-3 * m;
        if score < best.dist + 2e-3 * best.m
            best = struct("dist", d, "i", i, "m", m);
        end
    end
end

s0 = coords(:, best.i);
[s, residual, period, ok] = refine_section_periodic_point(ode, s0, section, direction, best.m, cfg);
if ~ok
    s = s0;
    [~, residual, period] = section_return_map(ode, s, section, direction, best.m, cfg);
end

target = struct();
target.point = section.point + section.basis * s;
target.returnCount = best.m;
target.period = period;
target.residual = residual;
target.initialCloseReturnDistance = best.dist;
target.shootingConverged = ok;
end

function crossings = collect_section_crossings(ode, xInit, section, direction, nCross, cfg)
opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol);
[~, X] = ode45(@(t, x) ode(t, x, 0), [0, 60], xInit(:), opts);
x = X(end, :)';
crossings = zeros(3, nCross);
count = 0;
while count < nCross
    f0 = ode(0, x, 0);
    xStart = x + 1e-7 * f0 / max(norm(f0), 1e-12);
    optsEvent = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol, ...
        "Events", @(t, y) section_event(t, y, section.normal, section.point, direction));
    [~, X, TE, XE] = ode45(@(t, y) ode(t, y, 0), [0, 30], xStart, optsEvent);
    if isempty(TE)
        x = X(end, :)';
    else
        x = XE(end, :)';
        count = count + 1;
        crossings(:, count) = x;
    end
end
end

function [s, residual, period, ok] = refine_section_periodic_point(ode, s0, section, direction, returnCount, cfg)
s = s0(:);
ok = false;
if exist("fsolve", "file") == 2
    try
        opts = optimoptions("fsolve", "Display", "off", ...
            "FunctionTolerance", 1e-10, "StepTolerance", 1e-10, ...
            "MaxIterations", 70, "MaxFunctionEvaluations", 350);
        [sFs, ~, exitflag] = fsolve(@(ss) section_residual(ode, ss, section, direction, returnCount, cfg), s, opts);
        [sNextFs, residual, period, mapOk] = section_return_map(ode, sFs, section, direction, returnCount, cfg);
        if exitflag > 0 && mapOk && norm(sNextFs - sFs(:)) < 1e-7
            s = sFs(:);
            ok = true;
            return;
        end
    catch
    end
end

for iter = 1:14
    [sNext, residual, period, mapOk] = section_return_map(ode, s, section, direction, returnCount, cfg);
    if ~mapOk
        period = NaN;
        residual = Inf;
        return;
    end
    r = sNext - s;
    if norm(r) < 1e-8
        ok = true;
        return;
    end
    J = zeros(2);
    h = 1e-5 * max(1, norm(s));
    for j = 1:2
        e = zeros(2, 1); e(j) = 1;
        [sp, ~, ~, okp] = section_return_map(ode, s + h*e, section, direction, returnCount, cfg);
        if ~okp
            period = NaN;
            residual = Inf;
            return;
        end
        J(:, j) = ((sp - (s + h*e)) - r) / h;
    end
    delta = -pinv(J) * r;
    s = s + delta;
end
[~, residual, period] = section_return_map(ode, s, section, direction, returnCount, cfg);
end

function r = section_residual(ode, s, section, direction, returnCount, cfg)
[sNext, ~, ~, ok] = section_return_map(ode, s, section, direction, returnCount, cfg);
if ok
    r = sNext - s(:);
else
    r = [1e3; 1e3];
end
end

function [sNext, residual, period, ok] = section_return_map(ode, s, section, direction, returnCount, cfg)
x = section.point + section.basis * s(:);
period = 0;
ok = true;
for k = 1:returnCount
    f0 = ode(0, x, 0);
    xStart = x + 1e-7 * f0 / max(norm(f0), 1e-12);
    opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol, ...
        "Events", @(t, y) section_event(t, y, section.normal, section.point, direction));
    [T, X, TE, XE] = ode45(@(t, y) ode(t, y, 0), [0, 30], xStart, opts);
    if isempty(TE)
        ok = false;
        x = X(end, :)';
        break;
    end
    period = period + T(end);
    x = XE(end, :)';
end
sNext = section.basis' * (x - section.point);
residual = norm(sNext - s(:));
end

function [value, isterminal, direction] = section_event(~, x, normal, point, eventDirection)
value = normal(:)' * (x(:) - point(:));
isterminal = 1;
direction = eventDirection;
end

function dx = rossler_ode(~, x, u, p)
dx = [-x(2) - x(3); x(1) + p.a * x(2) + p.inputGain * u; p.b + x(3) * (x(1) - p.c)];
end

function dx = lorenz_ode(~, x, u, p)
dx = [p.sigma * (x(2) - x(1)); x(1) * (p.rho - x(3)) - x(2) + p.inputGain * u; x(1) * x(2) - p.beta * x(3)];
end

function dx = halvorsen_ode(~, x, u, p)
dx = [-p.a * x(1) - 4*x(2) - 4*x(3) - x(2)^2; ...
      -p.a * x(2) - 4*x(3) - 4*x(1) - x(3)^2 + p.inputGain*u; ...
      -p.a * x(3) - 4*x(1) - 4*x(2) - x(1)^2];
end

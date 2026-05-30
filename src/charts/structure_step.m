function [eta, ok, traj] = structure_step(sys, zeta, vNorm, cfg, keepTrajectory)
%STRUCTURE_STEP Advance the local transverse chart by one structure step.

if nargin < 5
    keepTrajectory = false;
end

u = sys.inputScale * vNorm;
traj = [];
try
    switch lower(sys.chartType)
        case {'poincare', 'fixed_return', 'section_return'}
            [eta, ok, traj] = return_map_step(sys, zeta, u, cfg, keepTrajectory);
        case {'sampled_flow', 'analytic_map'}
            [eta, ok, traj] = sampled_flow_step(sys, zeta, u, cfg, keepTrajectory);
        otherwise
            error("Unknown chartType: %s", sys.chartType);
    end
catch
    eta = nan(sys.q, 1);
    ok = false;
end
end

function [eta, ok, traj] = return_map_step(sys, zeta, u, cfg, keepTrajectory)
x0 = sys.chart.toState(zeta);
traj = [];
opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol);

if strcmpi(sys.returnMode, "fixed")
    if keepTrajectory
        tGrid = linspace(0, sys.period, cfg.trajectoryPoints);
        [T, X] = ode45(@(t, x) sys.ode(t, x, u), tGrid, x0, opts);
    else
        [~, X] = ode45(@(t, x) sys.ode(t, x, u), [0, sys.period], x0, opts);
    end
    xEnd = X(end, :)';
    if isfield(sys, "phaseIndex") && sys.phaseIndex > 0
        xEnd(sys.phaseIndex) = sys.chart.base(sys.phaseIndex);
    end
    eta = sys.chart.fromState(xEnd);
    ok = all(isfinite(eta));
elseif strcmpi(sys.returnMode, "event")
    [xEnd, ok, T, X] = integrate_planar_event(sys.ode, x0, u, sys.eventDirection, sys.tMax, cfg);
    eta = sys.chart.fromState(xEnd);
elseif strcmpi(sys.returnMode, "section")
    [xEnd, ok, T, X] = integrate_section_returns(sys, x0, u, cfg, keepTrajectory);
    eta = sys.chart.fromState(xEnd);
else
    error("Unknown returnMode: %s", sys.returnMode);
end

if keepTrajectory
    traj = struct("T", T, "X", X, "v", u / max(sys.inputScale, 1e-12));
end
end

function [eta, ok, traj] = sampled_flow_step(sys, zeta, u, cfg, keepTrajectory)
x0 = sys.chart.toState(zeta);
traj = [];
if isfield(sys, "map")
    xEnd = sys.map(x0, u, sys.stepTime);
    T = [0; sys.stepTime];
    X = [x0(:)'; xEnd(:)'];
else
    tGrid = [0, sys.stepTime];
    if keepTrajectory
        tGrid = linspace(0, sys.stepTime, cfg.trajectoryPoints);
    end
    opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol);
    [T, X] = ode45(@(t, x) sys.ode(t, x, u), tGrid, x0, opts);
    xEnd = X(end, :)';
end
eta = sys.chart.fromState(xEnd);
ok = all(isfinite(eta));
if keepTrajectory
    traj = struct("T", T, "X", X, "v", u / max(sys.inputScale, 1e-12));
end
end

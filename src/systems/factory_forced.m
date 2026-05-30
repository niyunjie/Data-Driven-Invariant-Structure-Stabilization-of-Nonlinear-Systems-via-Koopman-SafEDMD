function sys = factory_forced(kind, cfg, name, label, params, inputScale, trainRadius, testRadius)
%FACTORY_FORCED Forced systems represented by stroboscopic invariant structures.

switch kind
    case "duffing"
        ode = @(t, x, u) forced_duffing_ode(t, x, u, params);
        guess = [0.8; 0; 0];
    case "pendulum"
        ode = @(t, x, u) forced_pendulum_ode(t, x, u, params);
        guess = [0.8; 0; 0];
end

period = 2*pi/params.omega;
p = find_stroboscopic_fixed_point(ode, guess, period, cfg);

sys = base_structure_system(name, label, "forced_periodic_responses", "periodic_response", 2, 3);
sys.chartType = "fixed_return";
sys.returnMode = "fixed";
sys.period = period;
sys.tMax = period;
sys.p = [p(1); p(2); 0];
sys.phaseIndex = 3;
sys.ode = ode;
sys.chart = make_chart(sys.p, [1 0; 0 1; 0 0]);
sys.structureTrajectory = @(cfgLocal) one_structure_trajectory(sys, cfgLocal);
sys.inputScale = inputScale;
sys.trainRadius = trainRadius;
sys.testRadius = testRadius;
sys.escapeRadius = 1.5;
sys.successTol = 0.045;
sys.nTrainPerControl = choose_by_mode(cfg, 170, 2400);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 520; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 850);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = 75;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.8;
end

function dx = forced_duffing_ode(~, x, u, p)
dx = [x(2); ...
      -p.delta * x(2) - p.alpha * x(1) - p.beta * x(1)^3 + p.force * cos(x(3)) + p.inputGain * u; ...
      p.omega];
end

function dx = forced_pendulum_ode(~, x, u, p)
dx = [x(2); ...
      -p.damping * x(2) - sin(x(1)) + p.force * cos(x(3)) + p.inputGain * u; ...
      p.omega];
end

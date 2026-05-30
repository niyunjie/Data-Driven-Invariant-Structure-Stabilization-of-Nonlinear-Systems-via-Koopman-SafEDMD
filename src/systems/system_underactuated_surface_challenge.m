function sys = system_underactuated_surface_challenge(cfg)
%SYSTEM_UNDERACTUATED_SURFACE_CHALLENGE Two normal directions, one input.

sys = base_structure_system("underactuated_surface_challenge", "Underactuated surface challenge", ...
    "invariant_manifolds", "underactuated_surface", 2, 4);
sys.experimentRole = "challenge";
sys.theoryFit = "weak";
sys.expectedOutcome = "uncertain";
sys.normalBehavior = "two_normals_one_control";
sys.chartType = "sampled_flow";
sys.stepTime = 0.09;
sys.ode = @(~, x, u) [0.2; 0.15*cos(x(1)); 0.38*x(3) + u; -0.08*x(4) + 0.22*x(3)^2 + 0.15*u];
sys.chart.toState = @(zeta) [0; 0; zeta(1); zeta(2)];
sys.chart.fromState = @(x) [x(3); x(4)];
sys.structureTrajectory = @(cfgLocal) surface_trace(cfgLocal);
sys.inputScale = 0.22;
sys.trainRadius = 0.22;
sys.testRadius = 0.16;
sys.escapeRadius = 1.0;
sys.successTol = 0.030;
sys.nTrainPerControl = choose_by_mode(cfg, 190, 2400);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 650; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 800);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = 90;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.95;
end

function X = surface_trace(cfg)
t = linspace(0, 5, cfg.trajectoryPoints)';
X = [t, 0.35*sin(t), zeros(size(t)), zeros(size(t))];
end

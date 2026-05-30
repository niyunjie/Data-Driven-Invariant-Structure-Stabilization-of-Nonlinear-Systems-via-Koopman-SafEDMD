function sys = system_invariant_plane_3d(cfg)
%SYSTEM_INVARIANT_PLANE_3D Invariant plane z=0 with unstable normal dynamics.

sys = base_structure_system("invariant_plane_3d", "Invariant plane patch", ...
    "invariant_manifolds", "invariant_plane", 1, 3);
sys.experimentRole = "theory_positive";
sys.theoryFit = "clean";
sys.normalBehavior = "unstable_normal_stabilized_by_feedback";
sys.chartType = "sampled_flow";
sys.stepTime = 0.10;
sys.ode = @(~, x, u) [-0.18*x(2); 0.18*x(1); 0.42*x(3) - 0.08*x(3)^3 + u];
sys.chart.toState = @(zeta) [0.75; 0; zeta(1)];
sys.chart.fromState = @(x) x(3);
sys.structureTrajectory = @(cfgLocal) plane_patch_trace(cfgLocal);
sys.linearDictionaryOnly = true;
sys.inputScale = 0.75;
sys.trainRadius = 0.16;
sys.testRadius = 0.10;
sys.escapeRadius = 1.5;
sys.successTol = 0.012;
sys.nTrainPerControl = choose_by_mode(cfg, 170, 2200);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 560; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 720);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = cfg.nStepsDefault;
sys.lqrQState = 85;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.55;
end

function X = plane_patch_trace(cfg)
t = linspace(0, 4*pi, cfg.trajectoryPoints)';
r = linspace(0.15, 1.05, cfg.trajectoryPoints)';
X = [r .* cos(t), r .* sin(t), zeros(size(t))];
end

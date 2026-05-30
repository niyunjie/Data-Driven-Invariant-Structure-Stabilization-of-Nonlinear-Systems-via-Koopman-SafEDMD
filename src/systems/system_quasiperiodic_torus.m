function sys = system_quasiperiodic_torus(cfg)
%SYSTEM_QUASIPERIODIC_TORUS Four-dimensional invariant torus.

r1 = 1.0; r2 = 0.65;
omega1 = 1.0; omega2 = sqrt(2);
gamma = [0.90; 1.05];

sys = base_structure_system("quasiperiodic_torus", "Quasiperiodic invariant torus", ...
    "quasiperiodic_tori", "invariant_torus", 2, 4);
sys.experimentRole = "noninvasive_stable";
sys.expectedOutcome = "stable_no_harm";
sys.normalBehavior = "already_transversely_stable_torus";
sys.chartType = "sampled_flow";
sys.stepTime = 0.14;
sys.ode = @(t, x, u) torus_ode(t, x, u, r1, r2, omega1, omega2, gamma);
sys.chart.toState = @(zeta) [r1 + zeta(1); 0; r2 + zeta(2); 0];
sys.chart.fromState = @(x) [norm(x(1:2)) - r1; norm(x(3:4)) - r2];
sys.structureTrajectory = @(cfgLocal) torus_projection(r1, r2, omega1, omega2, cfgLocal);
sys.linearDictionaryOnly = true;
sys.inputScale = 0.02;
sys.trainRadius = 0.16;
sys.testRadius = 0.10;
sys.escapeRadius = 0.9;
sys.successTol = 0.030;
sys.nTrainPerControl = choose_by_mode(cfg, 210, 2800);
if strcmpi(cfg.mode, "rich"); sys.nTrainPerControl = 760; end
sys.nVal = choose_by_mode(cfg, cfg.nValDefault, 900);
sys.nTrials = cfg.nTrialsDefault;
sys.nSteps = max(cfg.nStepsDefault, 30);
sys.lqrQState = 80;
sys.lqrQFeature = 0.02;
sys.lqrR = 5.00;
end

function dx = torus_ode(~, x, u, r1, r2, omega1, omega2, gamma)
dx = zeros(4, 1);
rs = [r1; r2];
omegas = [omega1; omega2];
for i = 1:2
    id = 2*i - 1;
    xi = x(id:id+1);
    r = norm(xi);
    e = r - rs(i);
    radialSpeed = -gamma(i) * e + u;
    radial = radialSpeed * xi / max(r, 1e-12);
    rot = omegas(i) * [-xi(2); xi(1)];
    dx(id:id+1) = radial + rot;
end
end

function X = torus_projection(r1, r2, omega1, omega2, cfg)
t = linspace(0, 80, cfg.trajectoryPoints)';
X = [r1*cos(omega1*t), r1*sin(omega1*t), r2*cos(omega2*t), r2*sin(omega2*t)];
end

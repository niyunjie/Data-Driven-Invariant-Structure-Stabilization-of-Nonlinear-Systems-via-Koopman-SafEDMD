function sys = system_quasiperiodic_torus_weak(cfg)
%SYSTEM_QUASIPERIODIC_TORUS_WEAK Weakly normally attracting torus.

sys = system_quasiperiodic_torus(cfg);
sys.name = "quasiperiodic_torus_weak";
sys.label = "Weakly normally hyperbolic quasiperiodic torus";
sys.experimentRole = "challenge";
sys.theoryFit = "weak";
sys.expectedOutcome = "uncertain";
sys.normalBehavior = "weak_normal_hyperbolicity";
sys.inputScale = 0.10;
sys.trainRadius = 0.24;
sys.testRadius = 0.15;
sys.successTol = 0.035;
sys.lqrR = 1.15;
end

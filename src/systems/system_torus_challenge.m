function sys = system_torus_challenge(cfg)
%SYSTEM_TORUS_CHALLENGE Torus with weak actuation and model mismatch.

sys = system_quasiperiodic_torus(cfg);
sys.name = "torus_challenge";
sys.label = "Weakly actuated torus challenge";
sys.experimentRole = "challenge";
sys.theoryFit = "weak";
sys.expectedOutcome = "uncertain";
sys.normalBehavior = "underactuated_transverse_directions";
sys.inputScale = 0.035;
sys.trainRadius = 0.30;
sys.testRadius = 0.20;
sys.escapeRadius = 1.0;
sys.successTol = 0.04;
sys.lqrR = 1.6;
end

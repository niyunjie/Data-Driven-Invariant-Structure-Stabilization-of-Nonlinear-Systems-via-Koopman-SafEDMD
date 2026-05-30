function sys = system_invariant_curve_challenge(cfg)
%SYSTEM_INVARIANT_CURVE_CHALLENGE Discrete invariant curve with weak actuation.

sys = system_invariant_curve_map(cfg);
sys.name = "invariant_curve_challenge";
sys.label = "Weakly actuated invariant curve challenge";
sys.experimentRole = "challenge";
sys.theoryFit = "weak";
sys.expectedOutcome = "uncertain";
sys.normalBehavior = "weak_control_authority";
sys.inputScale = 0.018;
sys.trainRadius = 0.22;
sys.testRadius = 0.16;
sys.successTol = 0.035;
sys.lqrR = 1.4;
end

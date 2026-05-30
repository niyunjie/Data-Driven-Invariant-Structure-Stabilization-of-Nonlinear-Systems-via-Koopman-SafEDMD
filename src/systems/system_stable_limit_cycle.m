function sys = system_stable_limit_cycle(cfg)
%SYSTEM_STABLE_LIMIT_CYCLE Open-loop stable cycle, noninvasive feedback check.

params = struct("alpha", -0.10, "r0", 1.0, "rOuter", 2.0, "omega", 1.0, "inputGain", 1.0, "shear", 0.05);
sys = factory_cycles("hopf", cfg, "stable_limit_cycle", "Open-loop stable invariant cycle", params, 0.035, 0.24, 0.16);
sys.category = "limit_cycles";
sys.experimentRole = "noninvasive_stable";
sys.theoryFit = "clean";
sys.expectedOutcome = "stable_no_harm";
sys.normalBehavior = "already_transversely_stable";
sys.lqrR = 1.20;
end

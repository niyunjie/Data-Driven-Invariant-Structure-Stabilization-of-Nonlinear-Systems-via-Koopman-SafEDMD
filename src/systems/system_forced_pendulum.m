function sys = system_forced_pendulum(cfg)
params = struct("damping", 0.32, "force", 0.55, "omega", 1.0, "inputGain", 1.0);
sys = factory_forced("pendulum", cfg, "forced_pendulum", "Damped forced pendulum response", params, 0.08, 0.22, 0.16);
sys.experimentRole = "noninvasive_stable";
sys.expectedOutcome = "stable_no_harm";
sys.normalBehavior = "already_stable_periodic_response";
end

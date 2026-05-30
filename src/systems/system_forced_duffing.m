function sys = system_forced_duffing(cfg)
params = struct("delta", 0.20, "alpha", 1.0, "beta", 0.10, "force", 0.80, "omega", 1.0, "inputGain", 1.0);
sys = factory_forced("duffing", cfg, "forced_duffing", "Forced Duffing periodic response", params, 0.10, 0.30, 0.22);
sys.experimentRole = "noninvasive_stable";
sys.expectedOutcome = "stable_no_harm";
sys.normalBehavior = "already_stable_periodic_response";
end

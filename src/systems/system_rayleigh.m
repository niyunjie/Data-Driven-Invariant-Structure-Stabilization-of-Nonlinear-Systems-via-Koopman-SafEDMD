function sys = system_rayleigh(cfg)
params = struct("mu", 1.0);
sys = factory_cycles("rayleigh", cfg, "rayleigh", "Rayleigh limit-cycle structure", params, 0.16, 0.36, 0.26);
sys.experimentRole = "noninvasive_stable";
sys.expectedOutcome = "stable_no_harm";
sys.normalBehavior = "already_transversely_stable";
end

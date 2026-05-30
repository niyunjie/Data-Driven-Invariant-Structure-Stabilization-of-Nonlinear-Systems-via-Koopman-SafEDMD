function sys = system_van_der_pol(cfg)
params = struct("mu", 1.0);
sys = factory_cycles("vdp", cfg, "van_der_pol", "Van der Pol limit-cycle structure", params, 0.18, 0.45, 0.34);
sys.experimentRole = "noninvasive_stable";
sys.expectedOutcome = "stable_no_harm";
sys.normalBehavior = "already_transversely_stable";
end

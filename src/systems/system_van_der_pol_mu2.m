function sys = system_van_der_pol_mu2(cfg)
params = struct("mu", 2.0);
sys = factory_cycles("vdp", cfg, "van_der_pol_mu2", "Relaxation Van der Pol structure", params, 0.22, 0.38, 0.28);
sys.experimentRole = "noninvasive_stable";
sys.expectedOutcome = "stable_no_harm";
sys.normalBehavior = "already_transversely_stable";
end

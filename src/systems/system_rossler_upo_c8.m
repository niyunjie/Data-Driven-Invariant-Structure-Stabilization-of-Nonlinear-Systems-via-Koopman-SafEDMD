function sys = system_rossler_upo_c8(cfg)
params = struct("a", 0.2, "b", 0.2, "c", 8.0, "inputGain", 1.0);
sys = factory_upo("rossler", cfg, "rossler_upo_c8", "Rossler UPO c=8 invariant structure", params, [1; 0; 0], 0.38, 0.22, 0.11);
sys.experimentRole = "challenge";
sys.theoryFit = "plausible";
sys.expectedOutcome = "empirical_success_possible";
sys.normalBehavior = "simulation_success_but_certificate_hard";
end

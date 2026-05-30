function sys = system_lorenz_upo(cfg)
params = struct("sigma", 10, "rho", 28, "beta", 8/3, "inputGain", 1.0);
sys = factory_upo("lorenz", cfg, "lorenz_upo", "Lorenz UPO invariant structure", params, [1; 1; 20], 2.0, 0.10, 0.04);
sys.experimentRole = "challenge";
sys.theoryFit = "weak";
sys.expectedOutcome = "uncertain";
sys.normalBehavior = "section_return_not_locally_regular_enough";
end

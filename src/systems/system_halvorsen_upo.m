function sys = system_halvorsen_upo(cfg)
params = struct("a", 1.4, "inputGain", 1.0);
sys = factory_upo("halvorsen", cfg, "halvorsen_upo", "Halvorsen UPO invariant structure", params, [1; 0; 0], 0.08, 0.08, 0.035);
sys.experimentRole = "challenge";
sys.theoryFit = "weak";
sys.expectedOutcome = "failure_possible";
sys.normalBehavior = "chaotic_upo_return_not_certified";
end

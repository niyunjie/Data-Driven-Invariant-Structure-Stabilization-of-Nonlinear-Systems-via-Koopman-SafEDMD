function sys = system_forced_duffing_hard(cfg)
params = struct("delta", 0.14, "alpha", 1.0, "beta", 0.22, "force", 1.00, "omega", 1.0, "inputGain", 1.0);
sys = factory_forced("duffing", cfg, "forced_duffing_hard", "Hard forced Duffing response", params, 0.12, 0.24, 0.18);
sys.experimentRole = "challenge";
sys.theoryFit = "plausible";
sys.expectedOutcome = "uncertain";
sys.normalBehavior = "nonlinear_forced_response";
end

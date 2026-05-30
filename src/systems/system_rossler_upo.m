function sys = system_rossler_upo(cfg)
params = struct("a", 0.2, "b", 0.2, "c", 5.7, "inputGain", 1.0);
sys = factory_upo("rossler", cfg, "rossler_upo", "Rossler UPO invariant structure", params, [1; 0; 0], 0.45, 0.30, 0.15);
end

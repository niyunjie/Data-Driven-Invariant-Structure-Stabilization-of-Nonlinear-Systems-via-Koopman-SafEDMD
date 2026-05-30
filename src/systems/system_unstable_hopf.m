function sys = system_unstable_hopf(cfg)
params = struct("alpha", 0.08, "r0", 1.0, "rOuter", 2.0, "omega", 1.0, "inputGain", 1.0, "shear", 0.0);
sys = factory_cycles("hopf", cfg, "unstable_hopf", "Unstable Hopf invariant cycle", params, 0.04, 0.22, 0.18);
end

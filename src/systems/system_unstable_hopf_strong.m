function sys = system_unstable_hopf_strong(cfg)
params = struct("alpha", 0.22, "r0", 1.0, "rOuter", 1.75, "omega", 1.15, "inputGain", 1.0, "shear", 0.2);
sys = factory_cycles("hopf", cfg, "unstable_hopf_strong", "Strongly unstable Hopf cycle", params, 0.09, 0.15, 0.11);
end

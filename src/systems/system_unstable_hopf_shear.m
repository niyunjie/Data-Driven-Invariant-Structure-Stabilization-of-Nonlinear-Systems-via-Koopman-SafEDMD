function sys = system_unstable_hopf_shear(cfg)
params = struct("alpha", 0.09, "r0", 1.0, "rOuter", 2.0, "omega", 1.0, "inputGain", 1.0, "shear", 0.45);
sys = factory_cycles("hopf", cfg, "unstable_hopf_shear", "Unstable Hopf cycle with shear", params, 0.045, 0.20, 0.16);
end

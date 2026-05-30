function sys = system_unstable_ellipse(cfg)
params = struct("alpha", 0.08, "r0", 1.0, "rOuter", 2.0, "omega", 1.0, "inputGain", 1.0, "shear", 0.0, "a", 1.45, "b", 0.72);
sys = factory_cycles("ellipse", cfg, "unstable_ellipse", "Unstable elliptical invariant cycle", params, 0.045, 0.26, 0.20);
end

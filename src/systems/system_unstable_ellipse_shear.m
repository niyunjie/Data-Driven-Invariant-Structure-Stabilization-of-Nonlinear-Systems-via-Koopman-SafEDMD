function sys = system_unstable_ellipse_shear(cfg)
params = struct("alpha", 0.10, "r0", 1.0, "rOuter", 1.95, "omega", 1.0, "inputGain", 1.0, "shear", 0.35, "a", 1.35, "b", 0.65);
sys = factory_cycles("ellipse", cfg, "unstable_ellipse_shear", "Sheared unstable ellipse", params, 0.055, 0.22, 0.17);
end

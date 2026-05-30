function sys = system_nhim_cylinder(cfg)
%SYSTEM_NHIM_CYLINDER Normally hyperbolic invariant cylinder, section chart.

sys = system_nhim_circle(cfg);
sys.name = "nhim_cylinder";
sys.label = "Normally hyperbolic invariant cylinder section";
sys.structureType = "nhim_cylinder";
sys.trainRadius = 0.25;
sys.testRadius = 0.16;
sys.lqrR = 0.85;
end

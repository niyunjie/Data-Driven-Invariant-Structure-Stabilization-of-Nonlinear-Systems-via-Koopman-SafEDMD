function sys = base_structure_system(name, label, category, structureType, q, n)
%BASE_STRUCTURE_SYSTEM Shared system fields.

sys = struct();
sys.name = char(name);
sys.label = char(label);
sys.category = char(category);
sys.structureType = char(structureType);
sys.structureSubtype = char(structureType);
sys.experimentRole = "theory_positive";
sys.theoryFit = "clean";
sys.expectedOutcome = "success";
sys.normalBehavior = "transverse_stable_by_feedback";
sys.q = q;
sys.n = n;
sys.inputDim = 1;
sys.inputScale = 1.0;
sys.chartType = "poincare";
sys.returnMode = "event";
sys.phaseIndex = 0;
sys.trainRadius = 0.2;
sys.testRadius = 0.15;
sys.escapeRadius = 1.0;
sys.successTol = 0.03;
sys.nTrainPerControl = 300;
sys.nVal = 150;
sys.nTrials = 60;
sys.nSteps = 18;
sys.lqrQState = 60;
sys.lqrQFeature = 0.03;
sys.lqrR = 0.8;
sys.structureTrajectory = [];
end

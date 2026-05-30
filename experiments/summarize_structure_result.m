function summary = summarize_structure_result(result, ~)
%SUMMARIZE_STRUCTURE_RESULT Compact row for result tables.

sys = result.system;
sel = result.selected;
theory = sel.theory;
openFinal = robust_median(result.openLoop.norms(end, :), 2);
closedFinal = robust_median(result.closedLoop.norms(end, :), 2);

summary = struct();
summary.system = string(sys.name);
summary.category = string(sys.category);
summary.structureType = string(sys.structureType);
summary.structureSubtype = string(sys.structureSubtype);
summary.experimentRole = string(sys.experimentRole);
summary.theoryFit = string(sys.theoryFit);
summary.expectedOutcome = string(sys.expectedOutcome);
summary.normalBehavior = string(sys.normalBehavior);
summary.chartType = string(sys.chartType);
summary.q = sys.q;
summary.n = sys.n;
summary.samples = size(result.data.trainZeta, 2);
summary.dictionary = string(sel.candidate.label);
summary.validationRmse = sel.validation.zetaRmse;
summary.rhoAK = theory.rhoAK;
summary.commonP = theory.commonP;
summary.smallGainMargin = theory.smallGainMargin;
summary.theoryPass = theory.commonP && theory.smallGainMargin > 0;
summary.openSuccess = result.openLoop.successRate;
summary.closedSuccess = result.closedLoop.successRate;
summary.radiusOpenSuccess = mean(result.radiusSweep.openSuccess);
summary.radiusClosedSuccess = mean(result.radiusSweep.closedSuccess);
summary.openFinalMedian = openFinal;
summary.closedFinalMedian = closedFinal;
summary.improvement = openFinal / max(closedFinal, 1e-12);
summary.maxControlMedian = robust_median(max(abs(result.closedLoop.controls), [], 1), 2);
summary.onStructureControlMax = result.onStructureControlMax;
if isfield(result, "onStructure")
    summary.onStructureControlRms = result.onStructure.rmsControl;
    summary.onStructureSampleCount = result.onStructure.sampleCount;
else
    summary.onStructureControlRms = result.onStructureControlMax;
    summary.onStructureSampleCount = 1;
end
summary.failureReason = string(classify_failure(result));
end

function reason = classify_failure(result, ~)
theory = result.selected.theory;
if result.closedLoop.successRate >= 0.8
    if ~(theory.commonP && theory.smallGainMargin > 0)
        reason = "empirical_success_theory_failed";
    else
        reason = "none";
    end
    return;
end
if result.closedLoop.successRate < 0.2 && result.openLoop.successRate >= 0.8
    reason = "closed_loop_degraded_stable_structure";
elseif ~theory.commonP
    reason = "common_P_failed";
elseif theory.smallGainMargin <= 0
    reason = "small_gain_failed";
elseif result.closedLoop.successRate < 0.5
    reason = "empirical_convergence_failed";
else
    reason = "diagnostic_borderline";
end
end

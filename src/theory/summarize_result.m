function summary = summarize_result(result)
%THEORY_SUMMARIZE_RESULT Flatten result into a table-ready struct.

S = result.structure;
cert = result.certificate;
summary = struct();
summary.system = string(result.sys.name);
summary.structure = string(S.name);
summary.structureId = string(S.id);
summary.structureType = string(S.type);
if isfield(S, "lorenzVariant")
    summary.lorenzVariant = string(S.lorenzVariant);
else
    summary.lorenzVariant = "";
end
if isfield(S, "selectionGroup")
    summary.selectionGroup = string(S.selectionGroup);
else
    summary.selectionGroup = "";
end
if isfield(S, "candidateIndex")
    summary.candidateIndex = S.candidateIndex;
else
    summary.candidateIndex = NaN;
end
summary.selectionScore = NaN;
if isfield(S, "targetSource")
    summary.targetSource = string(S.targetSource);
else
    summary.targetSource = "";
end
if isfield(S, "targetResidual")
    summary.targetResidual = S.targetResidual;
else
    summary.targetResidual = NaN;
end
if isfield(S, "nominalControlRms")
    summary.nominalControlRms = S.nominalControlRms;
else
    summary.nominalControlRms = NaN;
end
summary.thetaType = string(S.thetaDomain.type);
summary.thetaDim = S.thetaDomain.dim;
summary.zetaDim = S.zetaDim;
summary.chartStatus = string(result.chartDiagnostics.status);
summary.chartRoundTripMax = result.chartDiagnostics.roundTripMax;
summary.nominalInvarianceMax = result.chartDiagnostics.nominalInvarianceMax;
summary.fitRmse = result.model.fitRmse;
summary.validationRmse = result.model.validation.zetaRmse;
summary.thetaDriftValidationMax = result.model.validation.thetaDriftMax;
summary.certificateStatus = string(cert.status);
summary.localSpectralRadiusMax = cert.localSpectralRadiusMax;
summary.qMin = cert.qMin;
summary.qMinSample = cert.qMinSample;
summary.qGridCorrection = cert.qGridCorrection;
summary.thetaFillDistance = cert.thetaFillDistance;
summary.pMin = cert.pMin;
summary.pMax = cert.pMax;
summary.Lp = cert.Lp;
summary.delta = cert.delta;
summary.beta = cert.beta;
summary.deltaTheta = cert.deltaTheta;
summary.bestMargin = cert.bestMargin;
summary.sampleBestMargin = cert.sampleBestMargin;
summary.certifiedRadius = cert.bestRadius;
summary.sampleCertifiedRadius = cert.sampleBestRadius;
summary.openSuccessRate = result.openLoop.successRate;
summary.closedSuccessRate = result.closedLoop.successRate;
summary.openFinalMedian = result.openLoop.finalMedian;
summary.closedFinalMedian = result.closedLoop.finalMedian;
summary.closedDecayRatio = result.closedLoop.decayRatioMedian;
summary.controlEnergyMedian = result.closedLoop.controlEnergyMedian;
end

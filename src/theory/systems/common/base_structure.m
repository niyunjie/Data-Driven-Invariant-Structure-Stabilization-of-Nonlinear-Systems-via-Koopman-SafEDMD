function S = base_structure(id, type, domain, zetaDim)
%BASE_STRUCTURE Common metadata for one theory chart.

S = struct();
S.id = string(id);
S.name = string(id);
S.type = string(type);
S.thetaDomain = domain;
S.zetaDim = zetaDim;
S.inputDim = 1;
S.inputScale = 1.0;
S.trainRadius = 0.18;
S.testRadius = 0.12;
S.escapeRadius = 0.9;
S.successTol = 0.025;
S.chart = struct();
S.nominal = struct();
end

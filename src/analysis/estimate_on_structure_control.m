function diag = estimate_on_structure_control(sys, dict, K, cfg)
%ESTIMATE_ON_STRUCTURE_CONTROL Check that feedback vanishes on the structure.

if nargin < 4 || ~isfield(cfg, "nOnStructureSamples")
    nSamples = 9;
else
    nSamples = cfg.nOnStructureSamples;
end

Zeta = zeros(sys.q, max(1, nSamples));
if isfield(sys, "onStructureZetaSamples") && ~isempty(sys.onStructureZetaSamples)
    Zeta = sys.onStructureZetaSamples;
end

controls = zeros(1, size(Zeta, 2));
for i = 1:size(Zeta, 2)
    z = lift_data(dict, Zeta(:, i));
    controls(i) = K * z;
end

absControls = abs(controls);
diag = struct();
diag.maxControl = max(absControls);
diag.rmsControl = sqrt(mean(absControls.^2));
diag.meanControl = mean(absControls);
diag.sampleCount = size(Zeta, 2);
diag.controls = controls;
if ~isfinite(diag.maxControl)
    diag.maxControl = Inf;
end
end

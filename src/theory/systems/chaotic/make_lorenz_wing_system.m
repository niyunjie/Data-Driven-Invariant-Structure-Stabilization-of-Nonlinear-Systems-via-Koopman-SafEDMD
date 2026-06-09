function [label, structures, sysMeta] = make_lorenz_wing_system(cfg, variant)
%MAKE_LORENZ_WING_SYSTEM Lorenz strict and u0-extension wing chart libraries.

if nargin < 2 || strlength(string(variant)) == 0
    if isfield(cfg, "lorenzVariant")
        variant = string(cfg.lorenzVariant);
    else
        variant = "strict";
    end
end
variant = lower(string(variant));

[p, equilibria] = lorenz_standard_configuration();
targetLines = lorenz_wing_target_lines(p, equilibria, cfg);

switch variant
    case "strict"
        label = "Lorenz strict wing trajectory-line chart candidate library";
        structures = make_candidate_structures(targetLines, p, equilibria, "strict", cfg);
    case {"u0", "u0_extension"}
        label = "Lorenz u0-extension wing chart candidate library";
        structures = make_candidate_structures(targetLines, p, equilibria, "u0_extension", cfg);
    otherwise
        error("Unknown Lorenz variant: %s.", variant);
end

sysMeta = struct("selectionMode", "best_by_margin", ...
    "selectionMetric", "margin_control_composite");
end

function [p, equilibria] = lorenz_standard_configuration()
p = struct("sigma", 10, "rho", 28, "beta", 8/3);
a = sqrt(p.beta * (p.rho - 1));
equilibria = [[0; 0; 0], [a; a; p.rho - 1], [-a; -a; p.rho - 1]];
end

function structures = make_candidate_structures(targetLines, p, equilibria, variant, cfg)
maxPerWing = 4;
if isfield(cfg, "lorenzU0CandidatesPerWing")
    maxPerWing = cfg.lorenzU0CandidatesPerWing;
end

wingNames = targetLines.wingNames;
structures = {};
allOrbits = {};
for w = 1:numel(wingNames)
    candidates = targetLines.candidates{w};
    nKeep = min(maxPerWing, numel(candidates));
    for k = 1:nKeep
        useU0 = strcmpi(string(variant), "u0_extension");
        orbit = targetLines.makeOrbit(candidates(k), wingNames(w), useU0);
        if useU0
            id = sprintf("%s_wing_u0_candidate_%02d", char(wingNames(w)), k);
            name = sprintf("Lorenz %s-wing u0 target candidate %02d", char(wingNames(w)), k);
        else
            id = sprintf("%s_wing_strict_candidate_%02d", char(wingNames(w)), k);
            name = sprintf("Lorenz %s-wing strict target candidate %02d", char(wingNames(w)), k);
        end

        allOrbits{end+1} = orbit; %#ok<AGROW>
        S = lorenz_wing_structure(id, name, orbit, {orbit}, equilibria, p, variant, cfg);
        S.selectionGroup = wingNames(w);
        S.candidateIndex = k;
        S.candidateSourceScore = candidates(k).score;
        structures{end+1} = S; %#ok<AGROW>
    end
end

% Store all candidates for diagnostics; selected-result plotting overwrites
% allOrbits with the selected positive/negative pair.
for i = 1:numel(structures)
    structures{i}.lorenz.candidateOrbits = allOrbits;
end
end

function S = lorenz_wing_structure(id, name, orbit, allOrbits, equilibria, p, variant, cfg)
domain = theta_domain("circle", 1);
ops = lorenz_wing_chart_ops();

S = base_structure(id, "chaotic_upo_orbit", domain, 2);
S.name = string(name);
S.lorenz = struct("params", p, "equilibria", equilibria, "allOrbits", {allOrbits});
S.orbit = orbit;
S.inputDim = 2;
S.inputScale = [4.0; 4.0];
S.trainRadius = 0.045;
S.testRadius = 0.026;
S.escapeRadius = 0.75;
S.successTol = 0.014;
S.chartTolerance = 5.0e-3;
S.omega = 2*pi * cfg.orbitStepFraction;
S.lorenzVariant = string(variant);
S.targetSource = orbit.source;
S.targetResidual = orbit.residual;
S.nominalControlRms = orbit.nominalControlRms;
S.nominalControlMax = orbit.nominalControlMax;
S.wing = orbit.wing;
S.chart.toState = @(theta, zeta) ops.toState(orbit, theta, zeta);
S.chart.fromState = @(x) ops.fromState(orbit, x);
S.chart.distance = @(x) norm(ops.fromStateZeta(orbit, x));
S.nominal.g = @(theta) theta_wrap(domain, theta + S.omega);
S.step = @(theta, zeta, u) ops.step(S, theta, zeta, u, cfg);
if strcmpi(string(variant), "u0_extension")
    S.openLoopStep = @(theta, zeta) ops.step(S, theta, zeta, zeros(S.inputDim, 1), cfg);
else
    S.openLoopStep = @(theta, zeta) ops.originalStep(S, theta, zeta, cfg);
end
end

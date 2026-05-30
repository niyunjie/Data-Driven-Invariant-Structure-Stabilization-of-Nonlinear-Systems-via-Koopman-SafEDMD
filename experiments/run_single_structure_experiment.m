function result = run_single_structure_experiment(systemName, cfg)
%RUN_SINGLE_STRUCTURE_EXPERIMENT Fit, control, evaluate, and plot one system.

sys = make_system(systemName, cfg);
if isfield(cfg, "forceNTrainPerControl") && ~isempty(cfg.forceNTrainPerControl)
    sys.nTrainPerControl = cfg.forceNTrainPerControl;
end
if isfield(cfg, "forceNVal") && ~isempty(cfg.forceNVal)
    sys.nVal = cfg.forceNVal;
end
if isfield(cfg, "forceNTrials") && ~isempty(cfg.forceNTrials)
    sys.nTrials = cfg.forceNTrials;
end
if isfield(cfg, "forceNSteps") && ~isempty(cfg.forceNSteps)
    sys.nSteps = cfg.forceNSteps;
end
data = sample_structure_dataset(sys, cfg);

candidates = dictionary_candidates(sys, cfg);
candidateResults = cell(numel(candidates), 1);
for i = 1:numel(candidates)
    dict = build_dictionary(candidates(i), sys.q, data.trainZeta);
    model = fit_structure_safedmd(data, dict, cfg);
    validation = validate_structure_model(data, dict, model);
    controller = design_structure_controller(model, dict, sys, cfg);
    best = choose_best_gain(sys, dict, model, controller, cfg);
    theory = check_structure_theory(sys, dict, model, best.K, cfg, true);
    selection = evaluate_structure_controller(sys, dict, best.K, cfg, cfg.nSelectTrials, sys.testRadius);
    candidateResults{i} = struct("candidate", candidates(i), "dict", dict, "model", model, ...
        "validation", validation, "controller", controller, "selected", best, ...
        "theory", theory, "selection", selection);
end

selectedIndex = select_candidate(candidateResults);
selected = candidateResults{selectedIndex};

openLoop = simulate_structure_ensemble(sys, selected.dict, zeros(size(selected.selected.K)), cfg, ...
    sys.nTrials, sys.testRadius, false);
closedLoop = simulate_structure_ensemble(sys, selected.dict, selected.selected.K, cfg, ...
    sys.nTrials, sys.testRadius, true);
radiusSweep = run_radius_sweep(sys, selected.dict, selected.selected.K, cfg);
certificate = estimate_structure_certificate(sys, selected.dict, selected.model, selected.selected.K, cfg);
onStructure = estimate_on_structure_control(sys, selected.dict, selected.selected.K, cfg);

result = struct();
result.system = sys;
result.data = data;
result.candidateResults = candidateResults;
result.selectedIndex = selectedIndex;
result.selected = selected;
result.openLoop = openLoop;
result.closedLoop = closedLoop;
result.radiusSweep = radiusSweep;
result.certificate = certificate;
result.onStructure = onStructure;
result.onStructureControlMax = onStructure.maxControl;
result.summary = summarize_structure_result(result, cfg);

if ~isfield(cfg, "skipPlots") || ~cfg.skipPlots
    plot_structure_result(result, cfg);
end
end

function idx = select_candidate(candidateResults)
score = -Inf(1, numel(candidateResults));
for i = 1:numel(candidateResults)
    c = candidateResults{i};
    score(i) = 5 * c.selection.successRate ...
        - 0.2 * c.validation.zetaRmse ...
        - 0.1 * max(c.theory.rhoAK - 0.95, 0) ...
        + 0.05 * double(c.theory.isSchur) ...
        + 0.02 * sign(c.theory.smallGainMargin);
end
[~, idx] = max(score);
end

function best = choose_best_gain(sys, dict, model, controller, cfg)
%CHOOSE_BEST_GAIN Scale the base feedback and screen closed-loop behavior.

bestScore = -Inf;
best = struct("K", controller.Kbase, "scale", 1, "successRate", 0);
for s = cfg.gainScales
    K = s * controller.Kbase;
    eval = evaluate_structure_controller(sys, dict, K, cfg, cfg.nSelectTrials, sys.testRadius);
    AK = model.A + model.B0 * K;
    score = 4 * eval.successRate - 0.1 * spectral_radius(AK) - 0.05 * eval.medianFinal;
    if score > bestScore
        bestScore = score;
        best = struct("K", K, "scale", s, "successRate", eval.successRate, ...
            "medianFinal", eval.medianFinal);
    end
end
end

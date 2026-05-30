function candidates = dictionary_candidates(sysOrQ, cfg)
%DICTIONARY_CANDIDATES Interpretable observable dictionaries.

if isstruct(sysOrQ)
    sys = sysOrQ;
    q = sys.q;
else
    sys = struct();
    q = sysOrQ;
end

candidates = struct("type", {}, "degree", {}, "nRbf", {}, "label", {});
candidates(end+1) = struct("type", "poly", "degree", 1, "nRbf", 0, "label", "linear");
if isfield(sys, "linearDictionaryOnly") && sys.linearDictionaryOnly
    return;
end
candidates(end+1) = struct("type", "poly", "degree", 2, "nRbf", 0, "label", "poly2");
if cfg.richDictionaries
    candidates(end+1) = struct("type", "poly", "degree", 3, "nRbf", 0, "label", "poly3");
    if q <= 2
        candidates(end+1) = struct("type", "poly_rbf", "degree", 2, "nRbf", 12, "label", "poly2_rbf12");
    end
end
end

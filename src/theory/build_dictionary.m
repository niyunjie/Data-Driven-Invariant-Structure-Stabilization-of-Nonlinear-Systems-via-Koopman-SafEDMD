function dict = build_dictionary(q, cfg)
%THEORY_BUILD_DICTIONARY Polynomial transverse observable dictionary.

dict = struct();
dict.q = q;
dict.degree = cfg.theoryDictionaryDegree;
dict.nRbf = cfg.theoryRbfCenters;
dict.centers = [];
dict.rbfScale = 1;
dict.N = size(lift_data(dict, zeros(q, 1)), 1);
end

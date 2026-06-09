function M = field_eval(field, theta)
%THEORY_FIELD_EVAL Evaluate a matrix-valued sampled theta field.

w = interp_weights(field.domain, field.thetaGrid, theta, field.scale);
M = zeros(size(field.values{1}));
for i = 1:numel(field.values)
    M = M + w(i) * field.values{i};
end
end

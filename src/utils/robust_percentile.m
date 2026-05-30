function y = robust_percentile(X, pct, dim)
%ROBUST_PERCENTILE Percentile ignoring NaN/Inf.

if nargin < 3
    dim = 1;
end
X(~isfinite(X)) = NaN;
try
    y = prctile(X, pct, dim);
catch
    y = quantile(X, pct / 100, dim);
end
end

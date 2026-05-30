function y = robust_median(X, dim)
%ROBUST_MEDIAN Median ignoring NaN/Inf.

if nargin < 2
    dim = 1;
end
X(~isfinite(X)) = NaN;
y = median(X, dim, "omitnan");
end

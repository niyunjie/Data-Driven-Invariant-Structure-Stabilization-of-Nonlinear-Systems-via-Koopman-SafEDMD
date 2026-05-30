function rho = spectral_radius(A)
%SPECTRAL_RADIUS Robust spectral radius.

if isempty(A) || any(~isfinite(A(:)))
    rho = Inf;
else
    rho = max(abs(eig(A)));
end
end

function chart = make_chart(base, basis)
%MAKE_CHART Create affine chart x = base + basis*zeta.

chart = struct();
chart.base = base(:);
chart.basis = basis;
chart.toState = @(zeta) chart.base + chart.basis * zeta(:);
chart.fromState = @(x) chart.basis' * (x(:) - chart.base);
end

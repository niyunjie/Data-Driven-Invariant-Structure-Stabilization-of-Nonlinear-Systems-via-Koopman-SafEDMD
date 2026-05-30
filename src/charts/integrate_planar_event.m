function [xEnd, ok, T, X] = integrate_planar_event(ode, x0, u, eventDirection, tMax, cfg)
%INTEGRATE_PLANAR_EVENT Integrate to the next y=0 crossing after launch.

f0 = ode(0, x0, u);
xStart = x0(:) + 1e-7 * f0 / max(norm(f0), 1e-12);
opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol, ...
    "Events", @(t, x) y_section_event(t, x, eventDirection));
[T, X, TE, XE] = ode45(@(t, x) ode(t, x, u), [0, tMax], xStart, opts);
if isempty(TE)
    ok = false;
    xEnd = X(end, :)';
else
    ok = true;
    xEnd = XE(end, :)';
end
end

function [value, isterminal, direction] = y_section_event(~, x, eventDirection)
value = x(2);
isterminal = 1;
direction = eventDirection;
end

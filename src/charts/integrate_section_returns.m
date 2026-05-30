function [xEnd, ok, Tall, Xall] = integrate_section_returns(sys, x0, u, cfg, keepTrajectory)
%INTEGRATE_SECTION_RETURNS Integrate one or more section returns.

returnCount = 1;
if isfield(sys, "returnCount")
    returnCount = sys.returnCount;
end

x = x0(:);
Tall = [];
Xall = [];
tOffset = 0;
ok = true;

for k = 1:returnCount
    f0 = sys.ode(0, x, u);
    xStart = x + 1e-7 * f0 / max(norm(f0), 1e-12);
    opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol, ...
        "Events", @(t, y) local_section_event(t, y, sys.section.normal, sys.section.point, sys.eventDirection));
    [T, X, TE, XE] = ode45(@(t, y) sys.ode(t, y, u), [0, sys.tMax], xStart, opts);
    if keepTrajectory
        Tall = [Tall; tOffset + T(:)]; %#ok<AGROW>
        Xall = [Xall; X]; %#ok<AGROW>
        if ~isempty(Tall)
            tOffset = Tall(end);
        end
    end
    if isempty(TE)
        ok = false;
        xEnd = X(end, :)';
        return;
    end
    x = XE(end, :)';
end

xEnd = x;
if ~keepTrajectory
    Tall = [];
    Xall = [];
end
end

function [value, isterminal, direction] = local_section_event(~, x, normal, point, eventDirection)
value = normal(:)' * (x(:) - point(:));
isterminal = 1;
direction = eventDirection;
end

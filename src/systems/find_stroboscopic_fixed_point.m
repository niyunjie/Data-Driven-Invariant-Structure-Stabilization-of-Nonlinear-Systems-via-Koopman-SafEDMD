function p = find_stroboscopic_fixed_point(ode, guess, period, cfg)
%FIND_STROBOSCOPIC_FIXED_POINT Fixed point of one forcing period map.

s = guess(1:2);
if exist("fsolve", "file") == 2
    try
        opts = optimoptions("fsolve", "Display", "off", ...
            "FunctionTolerance", 1e-10, "StepTolerance", 1e-10, ...
            "MaxIterations", 80, "MaxFunctionEvaluations", 400);
        s = fsolve(@(ss) residual(ss, ode, period, cfg), s, opts);
    catch
        s = newton_fallback(s, ode, period, cfg);
    end
else
    s = newton_fallback(s, ode, period, cfg);
end
p = [s(:); 0];
end

function r = residual(s, ode, period, cfg)
opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol);
[~, X] = ode45(@(t, x) ode(t, x, 0), [0, period], [s(:); 0], opts);
xEnd = X(end, :)';
r = xEnd(1:2) - s(:);
end

function s = newton_fallback(s, ode, period, cfg)
for k = 1:15
    r = residual(s, ode, period, cfg);
    if norm(r) < 1e-8
        return;
    end
    J = zeros(2);
    h = 1e-5 * max(1, norm(s));
    for j = 1:2
        e = zeros(2, 1);
        e(j) = 1;
        J(:, j) = (residual(s + h*e, ode, period, cfg) - r) / h;
    end
    s = s - pinv(J) * r;
end
end

function p = find_planar_poincare_fixed_point(ode, guess, eventDirection, tMax, cfg)
%FIND_PLANAR_POINCARE_FIXED_POINT Find x-coordinate fixed point on y=0.

f = @(s) return_residual(s, ode, eventDirection, tMax, cfg);
try
    if exist("fzero", "file") == 2
        s0 = guess(1);
        p1 = fzero(f, [max(0.1, 0.5*s0), 1.8*s0]);
    else
        p1 = guess(1);
    end
catch
    p1 = guess(1);
    for k = 1:18
        r = f(p1);
        h = 1e-5 * max(1, abs(p1));
        dr = (f(p1 + h) - r) / h;
        if abs(dr) < 1e-10
            break;
        end
        p1 = p1 - r / dr;
    end
end
p = [p1; 0];
end

function r = return_residual(s, ode, eventDirection, tMax, cfg)
[xEnd, ok] = integrate_planar_event(ode, [s; 0], 0, eventDirection, tMax, cfg);
if ok
    r = xEnd(1) - s;
else
    r = 1e3;
end
end

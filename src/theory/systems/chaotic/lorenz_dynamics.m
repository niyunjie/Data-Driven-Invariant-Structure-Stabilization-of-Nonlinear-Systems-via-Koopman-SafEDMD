function dyn = lorenz_dynamics()
%LORENZ_DYNAMICS Function handles for the standard Lorenz flow.

dyn.rhs = @lorenz_rhs;
dyn.rk4 = @rk4_lorenz;
dyn.flow = @flow_lorenz;
end

function xT = flow_lorenz(x0, T, p, cfg)
opts = odeset("RelTol", cfg.odeRelTol, "AbsTol", cfg.odeAbsTol);
[~, X] = ode45(@(t, x) lorenz_rhs(x, p), [0, T], x0(:), opts);
xT = X(end, :)';
end

function x = rk4_lorenz(x, p, h)
k1 = lorenz_rhs(x, p);
k2 = lorenz_rhs(x + 0.5*h*k1, p);
k3 = lorenz_rhs(x + 0.5*h*k2, p);
k4 = lorenz_rhs(x + h*k3, p);
x = x + (h/6) * (k1 + 2*k2 + 2*k3 + k4);
end

function dx = lorenz_rhs(x, p)
dx = [p.sigma * (x(2) - x(1)); ...
      x(1) * (p.rho - x(3)) - x(2); ...
      x(1) * x(2) - p.beta * x(3)];
end

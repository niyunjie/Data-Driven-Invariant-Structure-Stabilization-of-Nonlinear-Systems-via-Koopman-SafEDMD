function spec = engineering_dynamics(name)
%ENGINEERING_DYNAMICS Reduced-order continuous systems for engineering charts.

switch lower(string(name))
    case "forced_duffing_vibration"
        p = struct("omega0", 1.0, "zeta", 0.03, "alpha", 1.0, ...
            "forcing", 0.20, "Omega", 1.30, "inputGain", 1.0);
        spec = base_spec(name, "nonlinear_vibration_periodic_response", ...
            ["q", "qdot", "phi"], p, 1.0, 0.12, 0.075, 0.52, 0.020);
        spec.rhs = @(x, u) duffing_rhs(x, u, p);
    case "coupled_structure_sloshing_tld"
        p = struct("omegaS", 1.0, "zetaS", 0.035, ...
            "omegaL", 1.12, "zetaL", 0.025, ...
            "alphaS", 0.40, "alphaL", 1.0, "coupling", 0.05, ...
            "forcing", 0.18, "Omega", 1.30, "inputGain", 1.0);
        spec = base_spec(name, "sloshing_vibration_periodic_response", ...
            ["x", "xdot", "eta", "etadot", "phi"], p, [0.85; 0.65], 0.050, 0.030, 0.55, 0.012);
        spec.inputDim = 2;
        spec.rhs = @(x, u) sloshing_rhs(x, u, p);
    otherwise
        error("Unknown engineering dynamics: %s.", name);
end
end

function spec = base_spec(name, type, stateLabels, p, inputScale, trainRadius, testRadius, escapeRadius, successTol)
spec = struct();
spec.name = string(name);
spec.kind = string(name);
spec.type = string(type);
spec.stateLabels = string(stateLabels);
spec.params = p;
spec.Omega = p.Omega;
spec.period = 2*pi / p.Omega;
spec.inputDim = 1;
spec.inputScale = inputScale;
spec.trainRadius = trainRadius;
spec.testRadius = testRadius;
spec.escapeRadius = escapeRadius;
spec.successTol = successTol;
spec.controlLabel = "structure acceleration control";
end

function dx = duffing_rhs(x, u, p)
q = x(1);
v = x(2);
phi = x(3);
u = scalar_input(u);
dx = [ ...
    v; ...
    -2*p.zeta*p.omega0*v - p.omega0^2*q - p.alpha*q^3 ...
        + p.forcing*cos(phi) + p.inputGain*u; ...
    p.Omega ...
    ];
end

function dx = sloshing_rhs(x, u, p)
xs = x(1);
vx = x(2);
eta = x(3);
veta = x(4);
phi = x(5);
u = vector_input(u, 2);
dx = [ ...
    vx; ...
    -2*p.zetaS*p.omegaS*vx - p.omegaS^2*xs - p.alphaS*xs^3 ...
        - p.coupling*(xs - eta) + p.forcing*cos(phi) + p.inputGain*u(1); ...
    veta; ...
    -2*p.zetaL*p.omegaL*veta - p.omegaL^2*eta - p.alphaL*eta^3 ...
        - p.coupling*(eta - xs) + 0.75*p.inputGain*u(2); ...
    p.Omega ...
    ];
end

function u = scalar_input(u)
if isempty(u)
    u = 0;
else
    u = u(1);
end
end

function u = vector_input(u, m)
if isempty(u)
    u = zeros(m, 1);
else
    u = u(:);
    if numel(u) < m
        u(end+1:m, 1) = 0;
    end
    u = u(1:m);
end
end

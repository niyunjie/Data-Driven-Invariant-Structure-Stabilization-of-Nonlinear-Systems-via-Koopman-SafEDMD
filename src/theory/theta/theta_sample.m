function Theta = theta_sample(domain, n)
%THEORY_THETA_SAMPLE Random samples in a compact theta domain.

switch lower(string(domain.type))
    case "point"
        Theta = zeros(max(domain.dim, 1), n);
    case "circle"
        Theta = 2*pi*rand(1, n);
    case "torus"
        Theta = 2*pi*rand(domain.dim, n);
    case "interval"
        a = domain.bounds(1);
        b = domain.bounds(2);
        Theta = a + (b - a) * rand(1, n);
    case {"box", "surface_param"}
        Theta = zeros(domain.dim, n);
        for d = 1:domain.dim
            a = domain.bounds(d, 1);
            b = domain.bounds(d, 2);
            Theta(d, :) = a + (b - a) * rand(1, n);
        end
    case "empirical_cloud"
        idx = randi(size(domain.points, 2), 1, n);
        Theta = domain.points(:, idx);
    otherwise
        error("Unknown theta domain: %s.", domain.type);
end
end

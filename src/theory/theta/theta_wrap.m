function theta = theta_wrap(domain, theta)
%THEORY_THETA_WRAP Wrap theta to its compact coordinate chart.

switch lower(string(domain.type))
    case {"circle", "torus"}
        theta = mod(theta, 2*pi);
    case "interval"
        theta = min(max(theta, domain.bounds(1)), domain.bounds(2));
    case "box"
        for d = 1:domain.dim
            theta(d, :) = min(max(theta(d, :), domain.bounds(d, 1)), domain.bounds(d, 2));
        end
    case "surface_param"
        for d = 1:domain.dim
            if abs(domain.bounds(d, 1)) < 1e-12 && abs(domain.bounds(d, 2) - 2*pi) < 1e-12
                theta(d, :) = mod(theta(d, :), 2*pi);
            else
                theta(d, :) = min(max(theta(d, :), domain.bounds(d, 1)), domain.bounds(d, 2));
            end
        end
    otherwise
        % point and empirical domains are left unchanged.
end
end

function Theta = theta_grid(domain, cfg)
%THEORY_THETA_GRID Deterministic sample grid for a compact theta domain.

switch lower(string(domain.type))
    case "point"
        Theta = zeros(max(domain.dim, 1), 1);
    case "circle"
        n = cfg.thetaGridSize.circle;
        Theta = linspace(0, 2*pi, n + 1);
        Theta = Theta(1:end-1);
    case "torus"
        sz = cfg.thetaGridSize.torus;
        axes = cell(1, domain.dim);
        for d = 1:domain.dim
            nd = sz(min(d, numel(sz)));
            a = linspace(0, 2*pi, nd + 1);
            axes{d} = a(1:end-1);
        end
        Theta = grid_from_axes(axes);
    case "interval"
        n = cfg.thetaGridSize.interval;
        Theta = linspace(domain.bounds(1), domain.bounds(2), n);
    case {"box", "surface_param"}
        sz = cfg.thetaGridSize.box;
        axes = cell(1, domain.dim);
        for d = 1:domain.dim
            nd = sz(min(d, numel(sz)));
            axes{d} = linspace(domain.bounds(d, 1), domain.bounds(d, 2), nd);
        end
        Theta = grid_from_axes(axes);
    case "empirical_cloud"
        nAll = size(domain.points, 2);
        if isfield(cfg, "theoryEmpiricalGridMax")
            nUse = min(nAll, cfg.theoryEmpiricalGridMax);
        else
            nUse = min(nAll, 96);
        end
        idx = unique(round(linspace(1, nAll, nUse)), "stable");
        Theta = domain.points(:, idx);
    otherwise
        error("Unknown theta domain: %s.", domain.type);
end

if size(Theta, 1) ~= max(domain.dim, 1)
    Theta = Theta';
end
end

function G = grid_from_axes(axes)
dim = numel(axes);
mesh = cell(1, dim);
[mesh{:}] = ndgrid(axes{:});
n = numel(mesh{1});
G = zeros(dim, n);
for d = 1:dim
    G(d, :) = reshape(mesh{d}, 1, n);
end
end

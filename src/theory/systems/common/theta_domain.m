function domain = theta_domain(type, dim, bounds)
%THETA_DOMAIN Descriptor for a chart's theta coordinate domain.

domain = struct();
domain.type = string(type);
domain.dim = dim;
if nargin >= 3
    domain.bounds = bounds;
else
    domain.bounds = [];
end
end

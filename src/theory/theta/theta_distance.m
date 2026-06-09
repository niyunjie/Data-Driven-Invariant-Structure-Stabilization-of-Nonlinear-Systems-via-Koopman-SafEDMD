function D = theta_distance(domain, A, B)
%THEORY_THETA_DISTANCE Pairwise coordinate distance between theta columns.

if isempty(A) || isempty(B)
    D = [];
    return;
end
if size(A, 1) ~= size(B, 1)
    error("Theta dimensions do not match.");
end

na = size(A, 2);
nb = size(B, 2);
D = zeros(na, nb);
for i = 1:na
    diff = B - A(:, i);
    switch lower(string(domain.type))
        case {"circle", "torus"}
            diff = atan2(sin(diff), cos(diff));
        case "surface_param"
            for d = 1:size(diff, 1)
                if abs(domain.bounds(d, 1)) < 1e-12 && abs(domain.bounds(d, 2) - 2*pi) < 1e-12
                    diff(d, :) = atan2(sin(diff(d, :)), cos(diff(d, :)));
                end
            end
    end
    D(i, :) = sqrt(sum(diff.^2, 1));
end
end

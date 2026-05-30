function Z = lift_data(dict, X)
%LIFT_DATA Lift transverse coordinates into observable coordinates.

q = dict.q;
if size(X, 1) ~= q
    if size(X, 2) == q
        X = X';
    else
        error("lift_data expects a %d-by-N matrix.", q);
    end
end
N = size(X, 2);
Z = X(1:q, :);

if dict.degree >= 2
    quad = [];
    for i = 1:q
        for j = i:q
            quad = [quad; X(i, :) .* X(j, :)]; %#ok<AGROW>
        end
    end
    Z = [Z; quad];
end

if dict.degree >= 3
    cubic = [];
    for i = 1:q
        for j = i:q
            for k = j:q
                cubic = [cubic; X(i, :) .* X(j, :) .* X(k, :)]; %#ok<AGROW>
            end
        end
    end
    Z = [Z; cubic];
end

if isfield(dict, "centers") && ~isempty(dict.centers)
    R = zeros(size(dict.centers, 2), N);
    for c = 1:size(dict.centers, 2)
        D = X - dict.centers(:, c);
        R(c, :) = exp(-sum(D.^2, 1) / (2 * dict.rbfScale^2));
    end
    Z = [Z; R];
end
end

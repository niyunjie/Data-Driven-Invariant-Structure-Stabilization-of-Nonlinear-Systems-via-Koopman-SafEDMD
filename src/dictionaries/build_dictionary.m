function dict = build_dictionary(candidate, q, trainingZeta)
%BUILD_DICTIONARY Build an interpretable lifting dictionary.

dict = candidate;
dict.q = q;
dict.centers = [];
if candidate.nRbf > 0
    n = min(candidate.nRbf, size(trainingZeta, 2));
    idx = round(linspace(1, size(trainingZeta, 2), n));
    dict.centers = trainingZeta(:, idx);
    d = pdist_local(dict.centers);
    dict.rbfScale = max(median(d(d > 0)), 1e-3);
else
    dict.rbfScale = 1;
end
dict.N = size(lift_data(dict, zeros(q, 1)), 1);
end

function d = pdist_local(X)
n = size(X, 2);
d = zeros(1, n * max(n - 1, 0) / 2);
k = 0;
for i = 1:n
    for j = i+1:n
        k = k + 1;
        d(k) = norm(X(:, i) - X(:, j));
    end
end
end

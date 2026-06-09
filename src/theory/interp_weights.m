function w = interp_weights(domain, thetaGrid, theta, scale)
%THEORY_INTERP_WEIGHTS Smooth normalized RBF weights over theta samples.

if size(theta, 2) ~= 1
    theta = theta(:, 1);
end
if size(thetaGrid, 2) == 1
    w = 1;
    return;
end

D = theta_distance(domain, theta, thetaGrid);
d = D(1, :);
positive = d(d > 1e-12);
if isempty(positive)
    localScale = scale;
else
    localScale = max(scale, median(positive));
end
ww = exp(-(d.^2) / (2 * max(localScale, 1e-9)^2));
if sum(ww) < 1e-14
    [~, idx] = min(d);
    ww = zeros(size(d));
    ww(idx) = 1;
end
w = ww(:) / sum(ww);
end

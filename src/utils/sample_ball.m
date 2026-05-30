function X = sample_ball(q, radius, n)
%SAMPLE_BALL Uniform-ish samples in a q-dimensional ball.

X = zeros(q, n);
for i = 1:n
    d = randn(q, 1);
    d = d / max(norm(d), 1e-12);
    X(:, i) = radius * rand()^(1 / max(q, 1)) * d;
end
end

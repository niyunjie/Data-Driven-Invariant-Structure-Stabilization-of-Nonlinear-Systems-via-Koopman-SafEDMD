function model = fit_structure_safedmd(data, dict, cfg)
%FIT_STRUCTURE_SAFEDMD Fit z+ = A z + B0 v + Btilde(v kron z).

Zx = lift_data(dict, data.trainZeta);
Zy = lift_data(dict, data.trainEta);
V = data.trainV;
idx0 = abs(V) < 1e-12;

if nnz(idx0) < dict.N
    A = ridge_solve(Zy, Zx, cfg.ridge);
else
    A = ridge_solve(Zy(:, idx0), Zx(:, idx0), cfg.ridge);
end

idx = ~idx0;
if nnz(idx) < 3
    C = zeros(dict.N, dict.N + 1);
else
    Theta = [V(idx); Zx(:, idx) .* V(idx)];
    Err = Zy(:, idx) - A * Zx(:, idx);
    C = ridge_solve(Err, Theta, cfg.ridge);
end

model = struct();
model.A = A;
model.B0 = C(:, 1);
model.Btilde = C(:, 2:end);
model.N = dict.N;
model.q = dict.q;
end

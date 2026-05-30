function W = ridge_solve(Y, X, lambda)
%RIDGE_SOLVE Solve Y ~= W X.

W = (Y * X') / (X * X' + lambda * eye(size(X, 1)));
end

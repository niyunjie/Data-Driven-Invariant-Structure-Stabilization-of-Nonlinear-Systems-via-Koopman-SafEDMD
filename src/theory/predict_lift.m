function zNext = predict_lift(model, theta, z, u)
%THEORY_PREDICT_LIFT Evaluate the learned transverse SafEDMD model.

A = field_eval(model.A, theta);
B = field_eval(model.B, theta);
BT = field_eval(model.Btilde, theta);
zNext = A * z + B * u(:) + BT * kron(u(:), z);
end

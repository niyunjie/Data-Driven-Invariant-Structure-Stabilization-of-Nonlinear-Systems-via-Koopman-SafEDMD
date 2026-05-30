function Zp = predict_lift(model, Z, v)
%PREDICT_LIFT Predict lifted next state.

Zp = model.A * Z + model.B0 * v + model.Btilde * (Z .* v);
end

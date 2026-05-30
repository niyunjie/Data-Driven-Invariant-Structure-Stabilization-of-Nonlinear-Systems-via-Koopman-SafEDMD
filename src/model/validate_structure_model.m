function validation = validate_structure_model(data, dict, model)
%VALIDATE_STRUCTURE_MODEL Validation metrics in lifted and zeta coordinates.

Z = lift_data(dict, data.valZeta);
Ztrue = lift_data(dict, data.valEta);
Zpred = predict_lift(model, Z, data.valV);
zetaPred = Zpred(1:dict.q, :);

errZeta = data.valEta - zetaPred;
errLift = Ztrue - Zpred;
validation = struct();
validation.zetaRmse = sqrt(mean(sum(errZeta.^2, 1), "omitnan"));
validation.liftRmse = sqrt(mean(sum(errLift.^2, 1), "omitnan"));
validation.maxZetaError = max(vecnorm(errZeta, 2, 1));
end

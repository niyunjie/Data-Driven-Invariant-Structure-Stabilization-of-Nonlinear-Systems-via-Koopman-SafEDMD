function field = make_field(domain, thetaGrid, values, scale)
%THEORY_MAKE_FIELD Wrap sampled matrices as an interpolated field.

field = struct();
field.domain = domain;
field.thetaGrid = thetaGrid;
field.values = values;
field.scale = scale;
end

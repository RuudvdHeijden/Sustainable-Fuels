function [aROHR, aHR] = heatRelease(CA_deg, p_bar, V_m3, gamma)
% Apparent rate of heat release aROHR [J/deg] (handbook formula, no heat loss)
% and the cumulative heat released aHR [J]. gamma can be one number or a vector.
CA = CA_deg(:);
p  = p_bar(:) * 1e5;                                 % [Pa]
V  = V_m3(:);
g  = gamma(:);

dVdCA = gradient(V, CA);
dpdCA = gradient(p, CA);

aROHR = g ./ (g - 1) .* p .* dVdCA + 1 ./ (g - 1) .* V .* dpdCA;
aHR   = cumtrapz(CA, aROHR);
end

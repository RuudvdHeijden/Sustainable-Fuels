function [LHV_J_per_kg, CHO, w_add] = blendFuel(volFrac_add, rho_base, rho_add, LHV_base, LHV_add, CHO_base, CHO_add)
% Properties of a blend of a base fuel (B7) and an added fuel, from the volume fraction.
% LHV is mass-weighted. The formula CxHyOz is mole-weighted (per mol of blend),
% so the heat release (gasComposition) sees the right C/H/O ratio.
w_add = volFrac_add*rho_add / (volFrac_add*rho_add + (1 - volFrac_add)*rho_base);   % mass fraction [-]
LHV_J_per_kg = w_add*LHV_add + (1 - w_add)*LHV_base;

M = @(c) 12.011*c(1) + 1.008*c(2) + 15.999*c(3);      % molar mass [g/mol]
n_add  = w_add / M(CHO_add);                           % mol per g of blend
n_base = (1 - w_add) / M(CHO_base);
x_add  = n_add / (n_add + n_base);                     % mole fraction [-]
CHO    = x_add*CHO_add + (1 - x_add)*CHO_base;
end

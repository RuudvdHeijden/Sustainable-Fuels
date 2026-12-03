function [Y_air, Y_burned, AFR_st] = gasComposition(CHO, lambda, Sp)
% Mass fractions of the cylinder gas before (air) and after (burned gas) combustion,
% for a fuel CxHyOz with CHO = [x y z] and air excess ratio lambda. Sp order: O2, N2, CO2, H2O.
x = CHO(1); y = CHO(2); z = CHO(3);
M      = [Sp.Mass];                                  % molar masses [kg/mol]
M_fuel = (12.011*x + 1.008*y + 15.999*z) / 1000;     % fuel molar mass [kg/mol]
a      = x + y/4 - z/2;                              % mol O2 per mol fuel at stoichiometric

n_air    = [lambda*a,      3.76*lambda*a, 0, 0  ];   % mol per mol fuel
n_burned = [(lambda-1)*a,  3.76*lambda*a, x, y/2];   % complete combustion, lambda >= 1

Y_air    = n_air    .* M / sum(n_air    .* M);
Y_burned = n_burned .* M / sum(n_burned .* M);
AFR_st   = a * (M(1) + 3.76*M(2)) / M_fuel;          % stoichiometric air-fuel ratio [kg/kg]
end

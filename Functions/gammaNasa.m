function gamma = gammaNasa(T_K, Y, Sp)
% Ratio of specific heats gamma = Cp/Cv of the gas mixture at each temperature,
% from the NASA polynomials (CpNasa). Y holds mass fractions, one row per point.
global Runiv
R  = Runiv * (Y * (1 ./ [Sp.Mass]'));               % mixture gas constant [J/kg/K]
Cp = zeros(size(T_K));
for i = 1:length(Sp)
    Cp = Cp + Y(:,i) .* CpNasa(T_K, Sp(i));         % mixture Cp [J/kg/K]
end
gamma = Cp ./ (Cp - R);
end

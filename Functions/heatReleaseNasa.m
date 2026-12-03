function hr = heatReleaseNasa(CA_deg, p_bar, V_m3, mdot_fuel_gps, CHO, lambda, rpm, window_deg, Sp)
% Heat release with gamma(CA) from the NASA polynomials. The gas changes from air to
% burned gas as the fuel burns, so composition, T, gamma and heat release are iterated.
global Runiv

in = CA_deg >= window_deg(1) & CA_deg <= window_deg(2);
CA = CA_deg(in);
p  = p_bar(in);
V  = V_m3(in);

m_fuel = (mdot_fuel_gps / 1000) / (rpm / 120);       % fuel per cycle [kg]
[Y_air, Y_burned, AFR_st] = gasComposition(CHO, lambda, Sp);
m_air  = lambda * AFR_st * m_fuel;                   % trapped air per cycle [kg]

xb = zeros(size(CA));                                % start: nothing burned yet
for iter = 1:3
    Y     = (1 - xb) .* Y_air + xb .* Y_burned;      % mass fractions per crank angle
    m     = m_air + xb * m_fuel;                     % gas mass in the cylinder [kg]
    R     = Runiv * (Y * (1 ./ [Sp.Mass]'));         % gas constant [J/kg/K]
    T     = (p * 1e5) .* V ./ (m .* R);              % gas temperature [K]
    gamma = gammaNasa(T, Y, Sp);
    [aROHR, aHR] = heatRelease(CA, p, V, gamma);
    [CA10, CA50, CA90, xb, Q_total] = burnAngles(CA, aHR);
end

hr.CA_deg    = CA;
hr.aROHR     = aROHR;      % [J/deg]
hr.aHR       = aHR;        % [J]
hr.T_K       = T;
hr.gamma     = gamma;
hr.CA10      = CA10;
hr.CA50      = CA50;
hr.CA90      = CA90;
hr.Q_total_J = Q_total;   % total heat released [J]
hr.m_fuel_kg = m_fuel;     % fuel per cycle, for the heat release check
end

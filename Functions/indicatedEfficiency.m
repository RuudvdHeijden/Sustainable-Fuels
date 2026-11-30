function eta_i_percent = indicatedEfficiency(p_bar, V_m3, rpm, mdot_fuel_gps, LHV_J_per_kg)
% Indicated efficiency [%]: work per cycle (area of the closed pV loop)
% times cycles per second, divided by fuel power (fuel flow x LHV).
p_Pa = [p_bar(:); p_bar(1)] * 1e5;
V    = [V_m3(:);  V_m3(1)];
W_J  = trapz(V, p_Pa);

P_W         = W_J * rpm / 120;
fuelPower_W = (mdot_fuel_gps / 1000) * LHV_J_per_kg;

eta_i_percent = 100 * P_W / fuelPower_W;
end

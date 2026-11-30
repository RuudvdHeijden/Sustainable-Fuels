function p_bar = pegPressure(CA_deg, p_bar_raw, p_intake_bar)
% Shifts the measured pressure so it matches the intake pressure
% around BDC of the intake stroke (-185 to -175 deg CA).
inWindow = CA_deg >= -185 & CA_deg <= -175;
offset   = p_intake_bar - mean(p_bar_raw(inWindow));
p_bar    = p_bar_raw + offset;
end

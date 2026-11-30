function V_m3 = cylinderVolume(CA_deg, bore_m, stroke_m, conrod_m, compressionRatio)
% Cylinder volume [m^3] at each crank angle,
% from the slider-crank geometry (bore, stroke, conrod, compression ratio).
r_m   = stroke_m / 2;
Ap_m2 = pi/4 * bore_m^2;
Vd_m3 = Ap_m2 * stroke_m;
Vc_m3 = Vd_m3 / (compressionRatio - 1);

V_m3 = Vc_m3 + Ap_m2 * ( r_m*(1 - cosd(CA_deg)) + conrod_m ...
                         - sqrt(conrod_m^2 - (r_m*sind(CA_deg)).^2) );
end

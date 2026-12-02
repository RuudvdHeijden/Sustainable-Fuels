function V_m3 = CylinderVolume(CA_deg, Cyl)
r_m   = Cyl.Stroke / 2;
Ap_m2 = pi/4 * Cyl.Bore^2;
Vd_m3 = Ap_m2 * Cyl.Stroke;
Vc_m3 = Vd_m3 / (Cyl.CompressionRatio - 1);
V_m3  = Vc_m3 + Ap_m2 * ( r_m*(1 - cosd(CA_deg)) + Cyl.ConRod ...
                          - sqrt(Cyl.ConRod^2 - (r_m*sind(CA_deg)).^2) );
end
%% BSNOx vs BSCO2 for all fuels
% One point per load and fuel: the run with the LOWEST BSCO2 at that load.
% Points of one fuel are connected by a line (low -> high load); each fuel (and each OME blend) has its own colour.
% Needs the same Data folder and Functions\CylinderVolume.m as PV_CA_diagrams.m.
clear; clc; close all;

%% ---------------- USER SETTINGS ----------------
fuels          = {'Diesel','V-Power','HVO','OME8','OME12.5','OME25'};
dataFolder     = 'Data';
iselect        = 200;     % cycle used for the work (ignored if useMeanCycle = true)
useMeanCycle   = false;   % true = average of all cycles
rpm            = 1500;
skipSlow       = 0;       % samples to skip at the start of the slow files
excludeFlagged = true;    % ignore runs with fuel-flow drift > 15 % when picking the lowest BSCO2
labelMode      = 'load';   % 'none' | 'soi' | 'both' (text next to each point)
saveFig        = false;   % true = save BSNOx_vs_BSCO2.png

set(groot,'DefaultFigureVisible','on','DefaultFigureWindowStyle','normal');
addpath('Functions');

%% ---------------- Engine geometry ----------------
mm = 1e-3;
Cyl.Bore             = 104*mm;
Cyl.Stroke           = 85*mm;
Cyl.CompressionRatio = 21.5;
Cyl.ConRod           = 136.5*mm;
Cyl.TDCangle         = 180;

%% ---------------- Plot setup ----------------
cols    = [0.20 0.20 0.20     % Diesel   dark grey
           0.49 0.18 0.56     % V-Power  purple
           0.47 0.67 0.19     % HVO      green
           0.93 0.69 0.13     % OME8     amber
           0.85 0.33 0.10     % OME12.5  orange
           0.64 0.08 0.18];   % OME25    dark red
markers = {'o','s','^','d','v','p'};

scr = get(groot,'ScreenSize');
fig = figure('Name','BSNOx vs BSCO2','NumberTitle','off','Color','w', ...
             'Position',[0.15*scr(3) 0.12*scr(4) 0.62*scr(3) 0.72*scr(4)]);
ax = axes(fig); hold(ax,'on'); grid(ax,'on'); box(ax,'on'); ax.FontSize = 11;

Tcell = {};                                          % collects one table per fuel

%% ---------------- Loop over fuels ----------------
for f = 1:numel(fuels)
    fuel = fuels{f};
    fprintf('Processing %s ...\n', fuel);
    K = kpiForFuel(fuel, dataFolder, iselect, useMeanCycle, rpm, skipSlow, Cyl);

    ok = ~isnan(K.BSCO2) & ~isnan(K.BSNOx);          % need both values to plot a point
    if excludeFlagged, ok = ok & ~K.flag; end

    loads = sort(unique(K.load));
    pts = NaN(numel(loads),4);                       % [load SOI BSCO2 BSNOx]
    for i = 1:numel(loads)
        cand = find(ok & K.load == loads(i));
        if isempty(cand), continue; end
        [~,j] = min(K.BSCO2(cand));                  % lowest BSCO2 at this load
        r = cand(j);
        pts(i,:) = [loads(i) K.soi(r) K.BSCO2(r) K.BSNOx(r)];
    end
    pts = pts(~isnan(pts(:,3)),:);

    if isempty(pts)
        warning('%s: no run with valid BSCO2 and BSNOx -> not plotted (missing gas data?).', fuel);
        continue
    end

    c = cols(mod(f-1,size(cols,1))+1,:);
    m = markers{mod(f-1,numel(markers))+1};
    plot(ax, pts(:,3), pts(:,4), ['-' m], 'Color',c, 'MarkerFaceColor',c, ...
         'LineWidth',1.6, 'MarkerSize',8, 'DisplayName',fuel);
    
    
    switch labelMode
        case 'soi',  lab = arrayfun(@(s) sprintf('  SOI %d',s), pts(:,2), 'UniformOutput',false);
        case 'load', lab = arrayfun(@(l) sprintf('  %.1f bar',l), pts(:,1), 'UniformOutput',false);
        case 'both', lab = arrayfun(@(l,s) sprintf('  %.1f bar, SOI %d',l,s), pts(:,1), pts(:,2), 'UniformOutput',false);
        otherwise,   lab = [];
    end
    if ~isempty(lab), text(ax, pts(:,3), pts(:,4), lab, 'FontSize',8, 'Color',c); end

    Tcell{end+1} = table(repmat({fuel},size(pts,1),1), pts(:,1), pts(:,2), pts(:,3), pts(:,4), ...
        'VariableNames',{'Fuel','Load_bar','SOI_deg','BSCO2_g_kWh','BSNOx_g_kWh'}); %#ok<SAGROW>
end

xlabel(ax,'BSCO_2 [g/kWh]'); ylabel(ax,'BSNO_x [g/kWh]');
title(ax,'BSNO_x vs BSCO_2 (lowest-BSCO_2 run per load)');
xlim(ax, [0 max(xlim(ax))]);
ylim(ax, [0 max(ylim(ax))]);
legend(ax,'Location','best','Box','off');

if isempty(Tcell), error('No points to plot: check the data files and gasData.'); end
Tpts = vertcat(Tcell{:});
disp(Tpts);
try, writetable(Tpts,'BSNOx_vs_BSCO2_points.xlsx'); catch ME, warning('Excel not written: %s',ME.message); end
if saveFig, exportgraphics(fig,'BSNOx_vs_BSCO2.png','Resolution',200); end

%% =====================================================================
%% Local functions (must stay at the end of the script)
%% =====================================================================
function K = kpiForFuel(fuel, dataFolder, iselect, useMeanCycle, rpm, skipSlow, Cyl)
% Work, fuel flow, BSCO2 and BSNOx for every run of one fuel (same method as PV_CA_diagrams.m)
    bara = 1e5;
    M_C = 12.011;  M_H = 1.008;  M_O = 15.999;  M_O2 = 31.998;  M_N2 = 28.014;  M_NO2 = 46.0055;
    NptsCycle = 720/0.2;

    C  = conditionList(fuel);   Pf = fuelProps(fuel);   G = gasData(fuel);
    n  = size(C,1);
    if numel(G.lambda) ~= n || numel(G.CO2_pct) ~= n || numel(G.NOx_ppm) ~= n
        error('gasData(%s): need %d values per vector.', fuel, n);
    end

    W = NaN(n,1);  mfuel = NaN(n,1);  drift = NaN(n,1);
    for k = 1:n
        fastFile = fullfile(dataFolder, C{k,3});
        raw  = table2array(readtable(fastFile));
        Ncyc = floor(size(raw,1)/NptsCycle);
        raw  = raw(1:Ncyc*NptsCycle,:);
        Ca = reshape(raw(:,1), NptsCycle, Ncyc);
        p  = reshape(raw(:,2), NptsCycle, Ncyc);
        if useMeanCycle
            Ca1 = Ca(:,1);  p1 = mean(p,2);
        else
            ic = min(iselect, Ncyc);  Ca1 = Ca(:,ic);  p1 = p(:,ic);
        end
        V = CylinderVolume(Ca1, Cyl);                % [m^3]
        W(k) = trapz(V, p1*bara);                    % [J/cycle]

        slowFile = strrep(fastFile, '_fdaq', '_sdaq');
        if exist(slowFile,'file')
            slow  = table2array(readtable(slowFile));
            mflow = slow(skipSlow+1:end, 1);         % fuel flow [g/s]
            mfuel(k) = mean(mflow,'omitnan');
            mf = mflow(~isnan(mflow));  q = floor(numel(mf)/4);
            if q > 0
                drift(k) = 100*(mean(mf(end-q+1:end)) - mean(mf(1:q)))/mean(mf);
            end
        else
            warning('Slow file not found: %s', slowFile);
        end
    end

    P_kW  = W*rpm/120/1000;
    BSFC  = mfuel./P_kW*3600;                        % [g/kWh]
    BSCO2 = BSFC*Pf.wC*44.01/M_C;                    % [g/kWh]

    lam = G.lambda(:);  CO2 = G.CO2_pct(:);  NOx = G.NOx_ppm(:);
    if isnan(Pf.AFRst)
        nC = Pf.wC_el*1000/M_C;  nH = Pf.wH_el*1000/M_H;  nO = Pf.wO_el*1000/M_O;
        AFRst = (nC + nH/4 - nO/2)*(M_O2 + 3.76*M_N2)/1000;
    else
        AFRst = Pf.AFRst;
    end
    mdot_NOx_mg_s = NaN(n,1);
    hasLam = ~isnan(lam) & ~isnan(NOx);              % lambda route
    mdot_exh = lam*AFRst.*mfuel + mfuel;             % exhaust mass flow [g/s]
    mdot_NOx_mg_s(hasLam) = Pf.u_NOx*NOx(hasLam).*mdot_exh(hasLam);
    useCB = ~hasLam & ~isnan(CO2) & ~isnan(NOx);     % carbon balance when lambda is missing
    NOx_g_per_kg = NOx*1e-6.*(Pf.wC*1000/M_C)./(CO2/100)*M_NO2;
    mdot_NOx_mg_s(useCB) = NOx_g_per_kg(useCB).*mfuel(useCB);

    K.load  = [C{:,1}]';
    K.soi   = [C{:,2}]';
    K.BSCO2 = BSCO2;
    K.BSNOx = mdot_NOx_mg_s/1000./P_kW*3600;         % [g/kWh]
    K.flag  = abs(drift) > 15;                       % unsteady fuel flow
end

function P = fuelProps(fuel)
% LHV [J/kg]; wC = carbon mass fraction used for BSCO2 / carbon balance;
% wC_el, wH_el, wO_el = elemental composition for the stoichiometric air-fuel ratio;
% AFRst = fixed value (NaN = compute from composition); u_NOx = NOx/exhaust density ratio.
    switch fuel
        case 'Diesel'      % B7, handbook Table 2.1 (as in the OME scripts)
            P = struct('LHV',43.0e6,'wC',0.858,'wC_el',0.858,'wH_el',0.136,'wO_el',0.006, ...
                       'AFRst',NaN,'u_NOx',0.001586);
        case 'V-Power'     % ASSUMED equal to B7 until V-Power data is available -> update!
            P = struct('LHV',43.0e6,'wC',0.858,'wC_el',0.858,'wH_el',0.136,'wO_el',0.006, ...
                       'AFRst',NaN,'u_NOx',0.001586);
        case 'HVO'         % values from HVO.m
            P = struct('LHV',44.0e6,'wC',0.84865,'wC_el',0.84865,'wH_el',0.15135,'wO_el',0, ...
                       'AFRst',14.95,'u_NOx',0.00159);
        case 'OME8',       P = blendProps(0.08);    % OME3 share by VOLUME
        case 'OME12.5',    P = blendProps(0.125);
        case 'OME25',      P = blendProps(0.25);
        otherwise, error('Unknown fuel: %s', fuel);
    end
end

function P = blendProps(xv)
% B7 + OME3 blend, same data as OME_*_fixed.m. xv = OME3 volume fraction.
    rho_B7 = 836.1;  rho_OME3 = 1057;                 % [kg/m3]
    LHV_B7 = 43.0e6; LHV_OME3 = 19.6e6;               % [J/kg]
    wC_B7  = 0.858;  wH_B7 = 0.136;  wO_B7 = 0.006;
    wC_OME3_ECN = 0.43;                               % carbon fraction OME, Sandia ECN
    M_C = 12.011;  M_H = 1.008;  M_O = 15.999;
    M_OME3 = 5*M_C + 12*M_H + 4*M_O;                  % C5H12O4

    xm_OME = xv*rho_OME3/(xv*rho_OME3 + (1-xv)*rho_B7);   % volume -> mass fraction
    xm_B7  = 1 - xm_OME;

    P.LHV   = xm_B7*LHV_B7 + xm_OME*LHV_OME3;
    P.wC    = xm_B7*wC_B7  + xm_OME*wC_OME3_ECN;
    P.wC_el = xm_B7*wC_B7  + xm_OME*5*M_C/M_OME3;
    P.wH_el = xm_B7*wH_B7  + xm_OME*12*M_H/M_OME3;
    P.wO_el = xm_B7*wO_B7  + xm_OME*4*M_O/M_OME3;
    P.AFRst = NaN;
    P.u_NOx = xm_B7*0.001586 + xm_OME*0.001596;
end

function G = gasData(fuel)
% Gas-analyser readings, ONE value per run in the SAME ORDER as conditionList.
% lambda = NaN where no lambda reading exists (then NOx uses the carbon balance with CO2).
    switch fuel
        case 'Diesel'
            G.lambda  = [2.768; 4.107; 4.234; 4.436; 7.98; 8.039; 7.686; 7.689];
            G.CO2_pct = [5.07; 3.42; 3.3; 3.14; 1.73; 1.72; 1.81; 1.80];
            G.NOx_ppm = [553; 358; 400; 433; 141; 168; 221; 266];
        case 'V-Power'     % fill in when measured (8 values each)
            G.lambda  = [2.810; 4.251; 4.318; 4.112; 7.542; 7.610; 7.351; 7.365];
            G.CO2_pct = [5.11; 3.28; 3.19; 3.36; 1.88; 1.88; 1.86; 1.88];
            G.NOx_ppm = [558; 322; 442; 459; 137; 172; 228; 273];
        case 'HVO'
            G.lambda  = [4.000; 4.056; 4.004; 6.090; 6.063; 6.034; 6.203; 0; 0; 0; 0];
            G.CO2_pct = [3.53; 3.49; 3.52; 2.32; 2.32; 2.35; 2.28; 1.31; 1.29; 1.25; 1.24];
            G.NOx_ppm = [254; 320; 374; 141; 196; 235; 278; 56; 69; 90; 103];
        case 'OME8'
            G.lambda  = [4.078; 4.167; 6.38; 6.524; 6.221; 6.346; 0; 0; 0; 0];
            G.CO2_pct = [3.53; 3.44; 2.22; 2.17; 2.29; 2.24; 1.4; 1.25; 1.29; 1.28];
            G.NOx_ppm = [317; 410; 166; 212; 263; 312; 55; 79; 100; 132];
        case 'OME12.5'
            G.lambda  = [3.052; 4.594; 4.594; 7.563; 8.236; 7.786; 7.75];
            G.CO2_pct = [4.57; 3.03; 3.04; 1.83; 1.69; 1.78; 1.79];
            G.NOx_ppm = [429; 251; 360; 104; 146; 194; 224];
        case 'OME25'
            G.lambda  = [4.035; 4.049; 6.085; 6.015; 6.017; 5.884; 9.830; 0; 0; 0];
            G.CO2_pct = [3.57; 3.56; 2.34; 2.38; 2.38; 2.43; 1.45; 1.43; 1.37; 1.35];
            G.NOx_ppm = [302; 384; 160; 216; 259; 331; 64; 83; 100; 122];
        otherwise, error('Unknown fuel: %s', fuel);
    end
    G.lambda(G.lambda == 0) = NaN;                   % 0 = no lambda reading from the analyser
end

function C = conditionList(fuel)
% {load [bar], SOI [deg bTDC], fast data file}
    switch fuel
        case 'Diesel'
            C = {
                4.5, 14, '20261124_0000017_group41_diesel_4.5_14_fdaq.txt'
                3.0, 14, '20261124_0000018_group41_diesel_3.0_14_fdaq.txt'
                3.0, 16, '20261124_0000019_group41_diesel_3.0_16_fdaq.txt'
                3.0, 18, '20261124_0000020_group41_diesel_3.0_18_fdaq.txt'
                1.5, 14, '20261124_0000021_group41_diesel_1.5_14_fdaq.txt'
                1.5, 17, '20261124_0000022_group41_diesel_1.5_17_fdaq.txt'
                1.5, 19, '20261124_0000023_group41_diesel_1.5_19_fdaq.txt'
                1.5, 21, '20261124_0000024_group41_diesel_1.5_21_fdaq.txt'};
        case 'V-Power'
            C = {
                4.5, 14, '20261211_0000006_V-Power_1500RPM_14A_4.5P_fdaq.txt'
                3.0, 14, '20261211_0000004_V-Power_1500RPM_14A_3.0P_fdaq.txt'
                3.0, 17, '20261211_0000005_V-Power_1500RPM_17A_3.0P_fdaq.txt'
                3.0, 18, '20261211_0000007_V-Power_1500RPM_18A_3.0P_fdaq.txt'
                1.5, 14, '20261211_0000000_V-Power_1500RPM_14A_1.5P_fdaq.txt'
                1.5, 17, '20261211_0000001_V-Power_1500RPM_17A_1.5P_fdaq.txt'
                1.5, 19, '20261211_0000002_V-Power_1500RPM_19A_1.5P_fdaq.txt'
                1.5, 21, '20261211_0000003_V-Power_1500RPM_21A_1.5P_fdaq.txt'};
        case 'HVO'
            C = {
                4.5, 14, '20261127_0000008_HVO_1500RPM_IMEP2_4,5P_14a_fdaq.txt'
                4.5, 17, '20261127_0000009_HVO_1500RPM_IMEP2_4,5P_17a_fdaq.txt'
                4.5, 19, '20261127_0000010_HVO_1500RPM_IMEP2_4,5P_19a_fdaq.txt'
                3.0, 14, '20261127_0000004_HVO_1500RPM_IMEP2_3.0P_14a_fdaq.txt'
                3.0, 17, '20261127_0000005_HVO_1500RPM_IMEP2_3.0P_17a_fdaq.txt'
                3.0, 19, '20261127_0000006_HVO_1500RPM_IMEP2_3.0P_19A_fdaq.txt'
                3.0, 21, '20261127_0000007_HVO_1500RPM_IMEP2_3.0P_21a_fdaq.txt'
                1.5, 14, '20261127_0000000_HVO_1500RPM_IMEP2_1.5P_14a_fdaq.txt'
                1.5, 17, '20261127_0000001_HVO_1500RPM_IMEP2_1.5P_17a_fdaq.txt'
                1.5, 19, '20261127_0000002_HVO_1500RPM_IMEP2_1.5P_19a_fdaq.txt'
                1.5, 21, '20261127_0000003_HVO_1500RPM_IMEP2_1.5P_21a_fdaq.txt'};
        case 'OME8'
            C = {
                4.5, 14, '20261208_0000009_OME_8_1500RPM_IMEP4.5_14d_fdaq.txt'
                4.5, 17, '20261208_0000010_OME_8_1500RPM_IMEP4.5_17d_fdaq.txt'
                3.0, 14, '20261208_0000005_OME_8_1500RPM_IMEP3_14d_fdaq.txt'
                3.0, 17, '20261208_0000006_OME_8_1500RPM_IMEP3_17d_fdaq.txt'
                3.0, 19, '20261208_0000007_OME_8_1500RPM_IMEP3_19d_fdaq.txt'
                3.0, 21, '20261208_0000008_OME_8_1500RPM_IMEP3_21d_fdaq.txt'
                1.5, 14, '20261208_0000001_OME_8_1500RPM_IMEP1.5_14d_fdaq.txt'
                1.5, 17, '20261208_0000002_OME_8_1500RPM_IMEP1.5_17d_fdaq.txt'
                1.5, 19, '20261208_0000003_OME_8_1500RPM_IMEP1.5_19d_fdaq.txt'
                1.5, 21, '20261208_0000004_OME_8_1500RPM_IMEP1.5_21d_fdaq.txt'};
        case 'OME12.5'
            C = {
                4.5, 14, '20261201_0000008_OME12.5_1500RPM_IMEP4.5_SOI14_fdaq.txt'
                3.0, 14, '20261201_0000006_OME12.5_1500RPM_IMEP3_SOI14_fdaq.txt'
                3.0, 17, '20261201_0000007_OME12.5_1500RPM_IMEP3_SOI17_fdaq.txt'
                1.5, 14, '20261201_0000001_OME12.5_1500RPM_IMEP1.5_SOI14_fdaq.txt'
                1.5, 17, '20261201_0000003_OME12.5_1500RPM_IMEP1.5_SOI17_fdaq.txt'
                1.5, 19, '20261201_0000004_OME12.5_1500RPM_IMEP1.5_SOI19_fdaq.txt'
                1.5, 21, '20261201_0000005_OME12.5_1500RPM_IMEP1.5_SOI21_fdaq.txt'};
        case 'OME25'
            C = {
                4.5, 14, '20261204_0000008_OME25_1500RPM_IMEP2_4.5P_14A_fdaq.txt'
                4.5, 17, '20261204_0000009_OME25_1500RPM_IMEP2_4.5P_17A_fdaq.txt'
                3.0, 14, '20261204_0000004_OME25_1500RPM_IMEP2_3.0P_14A_fdaq.txt'
                3.0, 17, '20261204_0000005_OME25_1500RPM_IMEP2_3.0P_17A_fdaq.txt'
                3.0, 19, '20261204_0000006_OME25_1500RPM_IMEP2_3.0P_19A_fdaq.txt'
                3.0, 21, '20261204_0000007_OME25_1500RPM_IMEP2_3.0P_21A_fdaq.txt'
                1.5, 14, '20261204_0000000_OME25_1500RPM_IMEP2_1.5P_14A_fdaq.txt'
                1.5, 17, '20261204_0000001_OME25_1500RPM_IMEP2_1.5P_17A_fdaq.txt'
                1.5, 19, '20261204_0000002_OME25_1500RPM_IMEP2_1.5P_19A_fdaq.txt'
                1.5, 21, '20261204_0000003_OME25_1500RPM_IMEP2_1.5P_21A_fdaq.txt'};
        otherwise
            error('Unknown fuel "%s". Add a case in conditionList, fuelProps and gasData.', fuel);
    end
end

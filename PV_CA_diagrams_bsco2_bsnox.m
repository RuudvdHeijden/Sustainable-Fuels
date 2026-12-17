%% PV and p-CA diagrams + efficiency, BSFC, BSCO2 and BSNOx for ONE fuel at a time
% Change only 'fuel' below and run.
% Output: 3 windows (p-CA, PV linear, PV log-log; rows = load, columns = SOI)
%         and a KPI table (also written to KPI_<fuel>.xlsx).
clear; clc; close all;

%% ---------------- USER SETTINGS ----------------
fuel          = 'OME12.5';   % 'Diesel' | 'V-Power' | 'HVO' | 'OME8' | 'OME12.5' | 'OME25'
dataFolder    = 'Data';  % folder with the *_fdaq.txt / *_sdaq.txt files
iselect       = 200;     % cycle to plot / use for work (ignored if useMeanCycle = true)
useMeanCycle  = false;   % true = use the average of all cycles instead
rpm           = 1500;
skipSlow      = 0;       % samples to skip at the start of the slow file
saveFigs      = false;   % true = also save PNGs in folder 'Figures'
saveKPI       = true;    % true = write KPI_<fuel>.xlsx

set(groot,'DefaultFigureVisible','on','DefaultFigureWindowStyle','normal');
addpath('Functions');    % needs CylinderVolume.m

%% ---------------- Units and engine geometry ----------------
mm   = 1e-3;  dm = 0.1;  bara = 1e5;
Cyl.Bore             = 104*mm;
Cyl.Stroke           = 85*mm;
Cyl.CompressionRatio = 21.5;
Cyl.ConRod           = 136.5*mm;
Cyl.TDCangle         = 180;
Vd = pi/4*Cyl.Bore^2*Cyl.Stroke;               % displacement volume [m^3]

C  = conditionList(fuel);       % {load [bar], SOI, fast data file}
Pf = fuelProps(fuel);           % LHV, carbon fraction, composition, u_NOx
G  = gasData(fuel);             % lambda, CO2 [vol-%], NOx [ppm] per run
n  = size(C,1);
NptsCycle = 720/0.2;            % data points per cycle (0.2 deg resolution)

%% ---------------- Load data ----------------
R = struct();
for k = 1:n
    fastFile = fullfile(dataFolder, C{k,3});
    raw = table2array(readtable(fastFile));

    Ncyc = floor(size(raw,1)/NptsCycle);
    if mod(size(raw,1),NptsCycle) ~= 0
        warning('%s: rows are not a multiple of %d, last partial cycle dropped.', C{k,3}, NptsCycle);
    end
    raw = raw(1:Ncyc*NptsCycle,:);
    Ca  = reshape(raw(:,1), NptsCycle, Ncyc);       % [deg]
    p   = reshape(raw(:,2), NptsCycle, Ncyc);       % [bar]

    if useMeanCycle
        Ca1 = Ca(:,1);  p1 = mean(p,2);
    else
        ic = min(iselect, Ncyc);
        if ic ~= iselect
            warning('%s has only %d cycles, using cycle %d.', C{k,3}, Ncyc, ic);
        end
        Ca1 = Ca(:,ic); p1 = p(:,ic);
    end

    V = CylinderVolume(Ca1, Cyl);                   % [m^3]
    W = trapz(V, p1*bara);                          % indicated work per cycle [J]

    % slow file: column 1 = fuel mass flow [g/s]
    mflow = NaN;
    slowFile = strrep(fastFile, '_fdaq', '_sdaq');
    if exist(slowFile,'file')
        slow  = table2array(readtable(slowFile));
        mflow = slow(skipSlow+1:end, 1);
    else
        warning('Slow file not found: %s', slowFile);
    end

    R(k).load  = C{k,1};
    R(k).soi   = C{k,2};
    R(k).Ca    = Ca1;
    R(k).p     = p1;                                 % [bar]
    R(k).V     = V/dm^3;                             % [dm^3] for plotting
    R(k).W     = W;
    R(k).mflow = mflow;
    R(k).mfuel = mean(mflow,'omitnan');              % [g/s]
end

%% ---------------- Plot grid: rows = load, columns = SOI ----------------
loads = sort(unique([R.load]),'descend');
sois  = unique([R.soi]);
pmax  = 10*ceil(max(arrayfun(@(s) max(s.p), R))/10);

scr    = get(groot,'ScreenSize');                   % fit the window to the screen
figPos = [0.05*scr(3), 0.08*scr(4), 0.90*scr(3), 0.80*scr(4)];

fig1 = plotGrid(R, loads, sois, 'pca',   fuel, figPos, pmax);
fig2 = plotGrid(R, loads, sois, 'pv',    fuel, figPos, pmax);
fig3 = plotGrid(R, loads, sois, 'pvlog', fuel, figPos, pmax);

if saveFigs
    if ~exist('Figures','dir'), mkdir('Figures'); end
    exportgraphics(fig1, fullfile('Figures',[fuel '_p_CA.png']),     'Resolution',200);
    exportgraphics(fig2, fullfile('Figures',[fuel '_PV.png']),       'Resolution',200);
    exportgraphics(fig3, fullfile('Figures',[fuel '_PV_loglog.png']),'Resolution',200);
end

%% ---------------- Work, power, efficiency, BSFC, BSCO2 ----------------
if numel(G.lambda) ~= n || numel(G.CO2_pct) ~= n || numel(G.NOx_ppm) ~= n
    error('gasData(%s): need %d values per vector (one per run, same order as conditionList).', fuel, n);
end

M_C = 12.011;  M_H = 1.008;  M_O = 15.999;  M_O2 = 31.998;  M_N2 = 28.014;  M_NO2 = 46.0055;

mdot_fuel_g_s = [R.mfuel]';                          % [g/s]
W      = [R.W]';                                     % [J/cycle]
IMEP   = W/Vd/bara;                                  % [bar] check: close to the set load
P_kW   = W*rpm/120/1000;                             % indicated power [kW]
m_cycle = mdot_fuel_g_s/1000*120/rpm;                % fuel per cycle [kg]
eta_pct = 100*W./(m_cycle*Pf.LHV);                   % indicated efficiency [%]
BSFC   = mdot_fuel_g_s./P_kW*3600;                   % [g/kWh]
BSCO2  = BSFC*Pf.wC*44.01/M_C;                       % [g/kWh] carbon balance, all C leaves as CO2

% Fuel flow check: last quarter vs first quarter of the slow-file fuel flow
drift_pct = NaN(n,1);
for k = 1:n
    mf = R(k).mflow;  mf = mf(~isnan(mf));  q = floor(numel(mf)/4);
    if q > 0
        drift_pct(k) = 100*(mean(mf(end-q+1:end)) - mean(mf(1:q)))/mean(mf);
    end
end
fuelFlag = abs(drift_pct) > 15;                      % fuel meter not steady -> eta/BSFC/BSCO2 unreliable

%% ---------------- BSNOx ----------------
lam = G.lambda(:);  CO2 = G.CO2_pct(:);  NOx = G.NOx_ppm(:);

% Stoichiometric air-fuel ratio
if isnan(Pf.AFRst)
    nC = Pf.wC_el*1000/M_C;  nH = Pf.wH_el*1000/M_H;  nO = Pf.wO_el*1000/M_O;
    nO2_stoich = nC + nH/4 - nO/2;                   % [mol O2 / kg fuel]
    AFRst = nO2_stoich*(M_O2 + 3.76*M_N2)/1000;      % [kg air / kg fuel]
else
    AFRst = Pf.AFRst;
end

mdot_NOx_mg_s = NaN(n,1);
NOx_method    = repmat({'no gas data'}, n, 1);

% (a) lambda route: NOx mass flow from exhaust mass flow
hasLam = ~isnan(lam) & ~isnan(NOx);
mdot_air_g_s     = lam*AFRst.*mdot_fuel_g_s;         % [g/s]
mdot_exhaust_g_s = mdot_air_g_s + mdot_fuel_g_s;     % [g/s]
mdot_NOx_mg_s(hasLam) = Pf.u_NOx*NOx(hasLam).*mdot_exhaust_g_s(hasLam);   % [mg/s]
NOx_method(hasLam)    = {'lambda'};

% (b) no lambda: carbon balance with the measured CO2 fraction, NOx counted as NO2
useCB = ~hasLam & ~isnan(CO2) & ~isnan(NOx);
NOx_g_per_kg_fuel = NOx*1e-6.*(Pf.wC*1000/M_C)./(CO2/100)*M_NO2;
mdot_NOx_mg_s(useCB) = NOx_g_per_kg_fuel(useCB).*mdot_fuel_g_s(useCB);    % (g/kg)(g/s) = mg/s
NOx_method(useCB)    = {'carbon balance (no lambda)'};

BSNOx = mdot_NOx_mg_s/1000./P_kW*3600;               % [g/kWh]

%% ---------------- KPI table ----------------
T = table([R.load]', [R.soi]', IMEP, P_kW, mdot_fuel_g_s, drift_pct, fuelFlag, ...
          eta_pct, BSFC, BSCO2, BSNOx, NOx_method, ...
    'VariableNames', {'Load_bar','SOI_deg','IMEP_bar','P_ind_kW','Fuel_g_s','Fuel_drift_pct', ...
                      'Fuel_flag','Eta_ind_pct','BSFC_g_kWh','BSCO2_g_kWh','BSNOx_g_kWh','NOx_method'});
fprintf('\n%s KPIs (indicated), LHV = %.1f MJ/kg, carbon = %.1f wt%%\n', fuel, Pf.LHV/1e6, 100*Pf.wC);
disp(T);
if any(fuelFlag)
    warning('Fuel flow drift above 15 %% for run(s) %s: eta, BSFC and BSCO2 are not reliable there.', ...
        mat2str(find(fuelFlag)'));
end
if all(isnan(BSNOx))
    disp('Note: no gas-analyser data for this fuel yet -> BSNOx is NaN. Fill in gasData below.');
end
if saveKPI
    try
        writetable(T, ['KPI_' fuel '.xlsx']);
    catch ME
        warning('Could not write KPI_%s.xlsx (is it open in Excel?): %s', fuel, ME.message);
    end
end

%% =====================================================================
%% Local functions (must stay at the end of the script)
%% =====================================================================
function fig = plotGrid(R, loads, sois, kind, fuel, figPos, pmax)
    names = struct('pca','p-CA diagrams','pv','PV diagrams','pvlog','PV diagrams (log-log)');
    fig = figure('Name',[fuel ' - ' names.(kind)], 'NumberTitle','off', ...
                 'Color','w', 'Position',figPos);
    tl = tiledlayout(fig, numel(loads), numel(sois), ...
                     'TileSpacing','compact', 'Padding','compact');
    title(tl, [fuel ' - ' names.(kind)]);

    for k = 1:numel(R)
        r  = find(loads == R(k).load);
        c  = find(sois  == R(k).soi);
        ax = nexttile(tl, (r-1)*numel(sois) + c);
        hold(ax,'on'); grid(ax,'on'); box(ax,'on');
        ax.FontSize = 9;

        switch kind
            case 'pca'
                plot(ax, R(k).Ca, R(k).p, 'LineWidth',1);
                xlim(ax,[-360 360]); xticks(ax,-360:120:360); ylim(ax,[0 pmax]);
            case 'pv'
                idx = abs(R(k).Ca) <= 180;          % compression + expansion only
                plot(ax, R(k).V(idx), R(k).p(idx), 'LineWidth',1);
                xlim(ax,[0 0.8]); ylim(ax,[0 pmax]);
            case 'pvlog'
                idx = abs(R(k).Ca) <= 180 & R(k).p > 0;
                loglog(ax, R(k).V(idx), R(k).p(idx), 'LineWidth',1);
                xlim(ax,[0.02 0.8]); ylim(ax,[0.5 pmax]);
                xticks(ax,[0.02 0.05 0.1 0.2 0.5 0.8]);
        end
        title(ax, sprintf('%.1f bar | SOI %d', R(k).load, R(k).soi), 'FontSize',9);
    end

    if strcmp(kind,'pca')
        xlabel(tl,'Crank angle [deg]'); ylabel(tl,'Pressure [bar]');
    else
        xlabel(tl,'V [dm^3]');          ylabel(tl,'Pressure [bar]');
    end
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
            G.lambda  = NaN(8,1);
            G.CO2_pct = NaN(8,1);
            G.NOx_ppm = NaN(8,1);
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

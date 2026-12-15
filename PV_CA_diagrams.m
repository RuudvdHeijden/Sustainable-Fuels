%% PV and p-CA diagrams for ONE fuel at a time
% Change only 'fuel' below (Diesel | HVO | OME12.5 | OME25) and run.
% Output: 3 windows (p-CA, PV linear, PV log-log). Rows = load, columns = SOI.
clear; clc; close all;

%% ---------------- USER SETTINGS ----------------
fuel          = 'OME8';   % 'Diesel' | 'HVO' | 'OME12.5' | 'OME25' | 'OME8'
dataFolder    = 'Data';  % folder with the *_fdaq.txt / *_sdaq.txt files
iselect       = 200;     % cycle to plot (ignored if useMeanCycle = true)
useMeanCycle  = false;   % true = use the average of all cycles instead
rpm           = 1500;
skipSlow      = 0;       % samples to skip at the start of the slow file (Simple.m used 20)
saveFigs      = false;   % true = also save PNGs in folder 'Figures'

set(groot,'DefaultFigureVisible','on','DefaultFigureWindowStyle','normal');
addpath('Functions');    % needs CylinderVolume.m

%% ---------------- Units and engine geometry ----------------
mm   = 1e-3;  dm = 0.1;  bara = 1e5;
Cyl.Bore             = 104*mm;
Cyl.Stroke           = 85*mm;
Cyl.CompressionRatio = 21.5;
Cyl.ConRod           = 136.5*mm;
Cyl.TDCangle         = 180;

C   = conditionList(fuel);      % {load [bar], SOI, fast data file}
LHV = fuelLHV(fuel);            % lower heating value [J/kg]
n   = size(C,1);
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

    % slow file -> fuel mass flow [g/s] -> efficiency
    eta = NaN;
    slowFile = strrep(fastFile, '_fdaq', '_sdaq');
    if exist(slowFile,'file')
        slow  = table2array(readtable(slowFile));
        mflow = slow(skipSlow+1:end, 1);
        m_cycle = mean(mflow)/1000*120/rpm;         % fuel per cycle [kg]
        eta = W/(m_cycle*LHV);
    else
        warning('Slow file not found: %s', slowFile);
    end

    R(k).load = C{k,1};
    R(k).soi  = C{k,2};
    R(k).Ca   = Ca1;
    R(k).p    = p1;                                 % [bar]
    R(k).V    = V/dm^3;                             % [dm^3] for plotting
    R(k).W    = W;
    R(k).eta  = eta;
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

%% ---------------- Work and efficiency ----------------
T = table([R.load]', [R.soi]', [R.W]', [R.eta]', ...
    'VariableNames', {'Load_bar','SOI','Work_J_per_cycle','Efficiency'});
disp(T);
if isnan(LHV)
    disp('Note: LHV for this fuel is not set (NaN) -> efficiency is NaN. Fill it in fuelLHV below.');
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

function LHV = fuelLHV(fuel)
    switch fuel
        case 'Diesel',   LHV = 42.5e6;   % [J/kg]
        case 'HVO',      LHV = 44e6;
        case {'OME8','OME12.5','OME25'}
            LHV = NaN;                   % fill in the blend LHV [J/kg]
        otherwise, error('Unknown fuel: %s', fuel);
    end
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

        otherwise
            error('Unknown fuel "%s". Add a case in conditionList.', fuel);
    end
end

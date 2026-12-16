%% main_plots.m
% Makes 6 figures, each in its own window: (1) pressure + injector current vs crank angle,
% (2) pV diagram log-log, (3) efficiency vs SOI, (4) NOx vs soot,
% (5) rate of heat release and (6) cumulative heat release (gamma from the NASA polynomials).
% Helper functions are in the Functions folder.
% Only edit SETTINGS. Five fuels are set up: B7 (ds 1), OME12.5 (ds 2), HVO (ds 3),
% OME8 (ds 4), OME25 (ds 5).
% Choose the fuels with fuelsToPlot and how to show them with plotMode.

clear; clc; close all;
addpath('Functions', 'Nasa');

global Runiv            % used by the NASA functions
Runiv = 8.314;          % universal gas constant [J/mol/K]

%% SETTINGS

% Engine geometry
bore_m           = 104e-3;
stroke_m         = 85e-3;
conrod_m         = 136.5e-3;
compressionRatio = 21.5;
rpm              = 1500;

% Same geometry as a struct, for Functions/CylinderVolume.m (also used by Diesel_B7.m)
Cyl.Bore = bore_m; Cyl.Stroke = stroke_m; Cyl.ConRod = conrod_m; Cyl.CompressionRatio = compressionRatio;

% Datasets: one folder + file pattern for the fdaq/sdaq files, and one emissions CSV each.
% emis = '' when a fuel has no gas-analyser/soot data: then no heat release and no Figure 4.

% Base fuel B7 (also used to build the blends)
rho_B7 = 836.1;          % density [kg/m3], project handbook
LHV_B7 = 43e6;           % [J/kg]
CHO_B7 = [10.8 18.7 0];  % fuel formula CxHyOz (Diesel in the NASA database)

ds(1).name         = 'B7 diesel';
ds(1).folder       = 'Data';
ds(1).pattern      = '*group41_diesel*_fdaq.txt';
ds(1).LHV_J_per_kg = LHV_B7;
ds(1).emis         = 'emissions_diesel.csv';
ds(1).style        = '-';
ds(1).marker       = 'o';
ds(1).CHO          = CHO_B7;

% OME3 (used in the blends): C5H12O4, LHV 19.6 MJ/kg (Jono, SSA2),
% density 1057 kg/m3 (Sandia ECN, same value as the OME_*_fixed.m scripts)
rho_OME3 = 1057;         % [kg/m3]
LHV_OME3 = 19.6e6;       % [J/kg]
CHO_OME3 = [5 12 4];

% Diesel/OME3 87.5/12.5 vol%
[LHV_OME, CHO_OME] = blendFuel(0.125, rho_B7, rho_OME3, LHV_B7, LHV_OME3, CHO_B7, CHO_OME3);
ds(2).name         = 'Diesel/OME 12.5';
ds(2).folder       = 'Data';
ds(2).pattern      = '*OME12.5*_fdaq.txt';
ds(2).LHV_J_per_kg = LHV_OME;
ds(2).emis         = 'emissions_OME12.5.csv';
ds(2).style        = '--';
ds(2).marker       = 's';
ds(2).CHO          = CHO_OME;

% Pure HVO from used cooking oil (not a blend). LHV 44 MJ/kg (minutes meeting 10,
% still to be verified), formula approx. C17H36 (paraffins)
ds(3).name         = 'HVO';
ds(3).folder       = 'Data';
ds(3).pattern      = '*HVO*_fdaq.txt';
ds(3).LHV_J_per_kg = 44e6;
ds(3).emis = 'emissions_HVO25.csv';
ds(3).style        = ':';
ds(3).marker       = '^';
ds(3).CHO          = [17 36 0];

% Diesel/OME3 92/8 vol% (engine 2). Lambda at 1.5 bar is estimated in the CSV from O2 and
% CO2 (the analyser showed 0.000 there), scaled to match the analyser at the other loads.
[LHV_OME8, CHO_OME8] = blendFuel(0.08, rho_B7, rho_OME3, LHV_B7, LHV_OME3, CHO_B7, CHO_OME3);
ds(4).name         = 'Diesel/OME 8';
ds(4).folder       = 'Data';
ds(4).pattern      = '*OME_8*_fdaq.txt';
ds(4).LHV_J_per_kg = LHV_OME8;
ds(4).emis         = 'emissions_OME8.csv';
ds(4).style        = '-.';
ds(4).marker       = 'd';
ds(4).CHO          = CHO_OME8;

% Diesel/OME3 75/25 vol% (engine 2). Lambda at 1.5 bar, SOI 17-21 is estimated in the
% CSV in the same way. No data at 4.5 bar, SOI 19 and 21.
[LHV_OME25, CHO_OME25] = blendFuel(0.25, rho_B7, rho_OME3, LHV_B7, LHV_OME3, CHO_B7, CHO_OME3);
ds(5).name         = 'Diesel/OME 25';
ds(5).folder       = 'Data';
ds(5).pattern      = '*OME25*_fdaq.txt';
ds(5).LHV_J_per_kg = LHV_OME25;
ds(5).emis         = 'emissions_OME25.csv';
ds(5).style        = '--';
ds(5).marker       = 'v';
ds(5).CHO          = CHO_OME25;

% Fuels to plot: numbers of the datasets above, e.g. [1 2 3 4 5], [1 3] or 2
% Per engine: engine 1 = [1 2], engine 2 = [3 4 5]
fuelsToPlot = [1 2 3 4 5];

% How to show the selected fuels:
%   'together' = all selected fuels in the same figures
%   'separate' = one set of figures per fuel
%   'both'     = the combined figures first, then one set per fuel
plotMode = 'together';

% Load shown in Figures 1, 2 and 5 [bar]
plotLoad_bar = 3.0;

% SOI shown in Figures 1, 2 and 5 [deg bTDC]. [] = all SOIs at plotLoad_bar.
% Example: plotSOI_deg = 14; shows one line per fuel (easier to compare fuels).
plotSOI_deg = [14];

% Loads and their colours in Figures 3 and 4 (blue, orange, green)
loads_bar  = [1.5, 3.0, 4.5];
loadColors = [0.00 0.45 0.74;
              0.85 0.33 0.10;
              0.47 0.67 0.19];

% Crank angle range used for the heat release (Figure 5) [deg CA]
hrWindow_deg = [-30 90];

%% Load and process the selected fuels

if any(fuelsToPlot < 1 | fuelsToPlot > length(ds))
    error('fuelsToPlot can only contain dataset numbers 1 to %d.', length(ds));
end
ds = ds(fuelsToPlot);

Sp = loadSpecies(fullfile('Nasa', 'NasaThermalDatabase.mat'), {'O2', 'N2', 'CO2', 'H2O'});

for k = 1:length(ds)

    fdaqList = dir(fullfile(ds(k).folder, ds(k).pattern));
    if isempty(fdaqList)
        warning('No %s files in %s', ds(k).pattern, ds(k).folder);
    end
    if isempty(ds(k).emis)
        emis = [];
        fprintf('%s: no emissions file, so no heat release and no NOx-soot plot.\n', ds(k).name);
    else
        emis = readtable(ds(k).emis);
    end

    for j = 1:length(fdaqList)

        fdaqPath = fullfile(ds(k).folder, fdaqList(j).name);
        sdaqPath = strrep(fdaqPath, '_fdaq.txt', '_sdaq.txt');

        run = loadRun(fdaqPath, sdaqPath);
        run.p_bar = pegPressure(run.CA_deg, run.p_bar_raw, run.p_intake_bar);
        run.V_m3 = CylinderVolume(run.CA_deg, Cyl);
        run.eta_i_percent = indicatedEfficiency(run.p_bar, run.V_m3, rpm, ...
                                                run.mdot_fuel_gps, ds(k).LHV_J_per_kg);
        run.datasetName = ds(k).name;
        run.style       = ds(k).style;

        % Heat release: lambda comes from the emissions CSV (same load and SOI)
        if isempty(emis)
            row = false;
        else
            row = abs(emis.Load_bar - run.load_bar) < 0.05 & abs(emis.SOI_deg - run.SOI_deg) < 0.5;
        end
        p_hr_bar = smoothdata(run.p_bar, 'sgolay', 21);   % Savitzky-Golay filter, 21 points = 4 deg CA window
        if any(row)
            lambda = emis.Lambda(find(row, 1));
            run.hr = heatReleaseNasa(run.CA_deg, p_hr_bar, run.V_m3, run.mdot_fuel_gps, ...
                                     ds(k).CHO, lambda, rpm, hrWindow_deg, Sp);
            run.hr.ratio_percent = 100 * run.hr.Q_total_J / (run.hr.m_fuel_kg * ds(k).LHV_J_per_kg);
        else
            if ~isempty(emis)
                warning('No lambda in %s for %.1f bar, SOI %g: heat release skipped.', ...
                        ds(k).emis, run.load_bar, run.SOI_deg);
            end
            run.hr = [];
        end

        ds(k).runs(j) = run;
    end
end

%% Results table

% HR/Qfuel = total heat release / fuel energy per cycle (should be a bit below 100 %)
fprintf('\n%-16s %7s %9s %9s %7s %7s %7s %9s\n', 'Dataset', 'Load', 'SOI', 'eta_i', ...
        'CA10', 'CA50', 'CA90', 'HR/Qfuel');
fprintf('%-16s %7s %9s %9s %7s %7s %7s %9s\n', '', '[bar]', '[degCA]', '[%]', ...
        '[deg]', '[deg]', '[deg]', '[%]');
fprintf('%s\n', repmat('-', 1, 77));

for k = 1:length(ds)
    for j = 1:length(ds(k).runs)
        r = ds(k).runs(j);
        if isempty(r.hr)
            hrVals = [NaN NaN NaN NaN];
        else
            hrVals = [r.hr.CA10 r.hr.CA50 r.hr.CA90 r.hr.ratio_percent];
        end
        fprintf('%-16s %7.1f %9.0f %9.1f %7.1f %7.1f %7.1f %9.0f\n', ds(k).name, ...
                r.load_bar, r.SOI_deg, r.eta_i_percent, hrVals);
    end
end
fprintf('\n');

%% Figures
% Every figure opens in its own window. plotGroups says which fuels share a set of figures.

nFuels = length(ds);
switch plotMode
    case 'together'
        plotGroups = {1:nFuels};
    case 'separate'
        plotGroups = num2cell(1:nFuels);
    case 'both'
        plotGroups = [{1:nFuels}, num2cell(1:nFuels)];
        if nFuels == 1
            plotGroups = {1};
        end
    otherwise
        error('plotMode must be ''together'', ''separate'' or ''both''.');
end

for g = 1:length(plotGroups)

    G       = plotGroups{g};                    % fuels in this set of figures
    fuelTag = strjoin({ds(G).name}, ' + ');     % added to the figure window names

    % Runs shown in Figures 1, 2, 5 and 6
    selectedRuns = {};
    for k = G
        for j = 1:length(ds(k).runs)
            r = ds(k).runs(j);
            okSOI = isempty(plotSOI_deg) || any(abs(r.SOI_deg - plotSOI_deg) < 0.5);
            if abs(r.load_bar - plotLoad_bar) < 0.05 && okSOI
                selectedRuns{end+1} = r;
            end
        end
    end
    lineColors = lines(max(length(selectedRuns), 1));
    hasHR      = any(cellfun(@(r) ~isempty(r.hr), selectedRuns));
    hasEmis    = any(~cellfun(@isempty, {ds(G).emis}));

    % ---- Figure 1: pressure + injector current vs crank angle ----

    figure('Name', ['1 Pressure and injector current - ' fuelTag]);

    yyaxis left
    hold on;
    for m = 1:length(selectedRuns)
        r = selectedRuns{m};
        plot(r.CA_deg, r.p_bar, 'LineStyle', r.style, 'Color', lineColors(m,:), ...
            'LineWidth', 1.5, 'DisplayName', sprintf('%s, SOI = %g deg', r.datasetName, r.SOI_deg));
    end
    ylabel('Cylinder pressure [bar]');

    yyaxis right
    hold on;
    for m = 1:length(selectedRuns)
        r = selectedRuns{m};
        plot(r.CA_deg, r.i_A, 'LineStyle', r.style, 'Color', lineColors(m,:), ...
            'LineWidth', 0.75, 'HandleVisibility', 'off');
    end
    ylabel('Injector current [A]');

    ax = gca;
    ax.YAxis(1).Color = 'k';
    ax.YAxis(2).Color = 'k';

    xlabel('Crank angle [deg CA]');
    xlim([-30 60]);
    title(sprintf('Pressure and injector current, %.1f bar', plotLoad_bar));
    legend('show', 'Location', 'best');
    grid on;

    % ---- Figure 2: pV diagram, log-log axes ----

    figure('Name', ['2 pV diagram - ' fuelTag]);
    set(gca, 'XScale', 'log', 'YScale', 'log');
    hold on;
    for m = 1:length(selectedRuns)
        r = selectedRuns{m};
        plot(r.V_m3 * 1000, r.p_bar, 'LineStyle', r.style, 'Color', lineColors(m,:), ...
            'LineWidth', 1.5, 'DisplayName', sprintf('%s, SOI = %g deg', r.datasetName, r.SOI_deg));
    end
    xlabel('Volume [dm^3]');
    ylabel('Pressure [bar]');
    title(sprintf('pV diagram (log-log), %.1f bar', plotLoad_bar));
    legend('show', 'Location', 'best');
    grid on;

    % ---- Figure 3: efficiency vs SOI ----

    figure('Name', ['3 Efficiency vs SOI - ' fuelTag]);
    hold on;
    for k = G
        for L = 1:length(loads_bar)

            SOI_list = [];
            eta_list = [];
            for j = 1:length(ds(k).runs)
                r = ds(k).runs(j);
                if abs(r.load_bar - loads_bar(L)) < 0.05
                    SOI_list(end+1) = r.SOI_deg;
                    eta_list(end+1) = r.eta_i_percent;
                end
            end

            if isempty(SOI_list)
                continue;
            end

            [SOI_list, order] = sort(SOI_list);
            eta_list = eta_list(order);

            plot(SOI_list, eta_list, 'LineStyle', ds(k).style, 'Color', loadColors(L,:), ...
                'Marker', ds(k).marker, 'LineWidth', 1.5, ...
                'DisplayName', sprintf('%s, %.1f bar', ds(k).name, loads_bar(L)));
        end
    end
    xlabel('Start of injection, SOI [deg bTDC]');
    ylabel('Indicated efficiency [%]');
    title('Indicated efficiency vs SOI');
    legend('show', 'Location', 'best');
    grid on;

    % ---- Figure 4: NOx vs soot (labels = SOI) ----

    if hasEmis
        figure('Name', ['4 NOx vs soot - ' fuelTag]);
        hold on;
        for k = G

            if isempty(ds(k).emis)
                continue;   % no gas-analyser/soot data for this fuel
            end
            emis = readtable(ds(k).emis);

            for L = 1:length(loads_bar)

                rows = abs(emis.Load_bar - loads_bar(L)) < 0.05;
                if ~any(rows)
                    continue;
                end

                FSN = emis.FSN(rows);
                NOx = emis.NOx_ppm(rows);
                SOI = emis.SOI_deg(rows);

                plot(FSN, NOx, 'LineStyle', ds(k).style, 'Color', loadColors(L,:), ...
                    'Marker', ds(k).marker, 'MarkerFaceColor', loadColors(L,:), 'LineWidth', 1.5, ...
                    'DisplayName', sprintf('%s, %.1f bar', ds(k).name, loads_bar(L)));
                text(FSN + 0.003, NOx, string(SOI), 'FontSize', 8);
            end
        end
        xlabel('Soot, FSN [-]');
        ylabel('NOx [ppm]');
        title('NOx vs soot (labels = SOI)');
        legend('show', 'Location', 'best');
        grid on;
    else
        fprintf('%s: no emissions data, so no NOx vs soot figure.\n', fuelTag);
    end

    % ---- Figures 5 and 6: heat release (gamma from NASA polynomials) ----

    if ~hasHR
        fprintf('%s: no heat release results, so no Figures 5 and 6.\n', fuelTag);
        continue;
    end

    figure('Name', ['5 Rate of heat release - ' fuelTag]);
    hold on;
    for m = 1:length(selectedRuns)
        r = selectedRuns{m};
        if isempty(r.hr), continue; end
        plot(r.hr.CA_deg, r.hr.aROHR, 'LineStyle', r.style, 'Color', lineColors(m,:), ...
            'LineWidth', 1.5, 'DisplayName', sprintf('%s, SOI = %g deg', r.datasetName, r.SOI_deg));
    end
    xlabel('Crank angle [deg CA]');
    ylabel('aROHR [J/deg]');
    title(sprintf('Rate of heat release, %.1f bar', plotLoad_bar));
    legend('show', 'Location', 'best');
    grid on;

    figure('Name', ['6 Cumulative heat release - ' fuelTag]);
    hold on;
    for m = 1:length(selectedRuns)
        r = selectedRuns{m};
        if isempty(r.hr), continue; end
        plot(r.hr.CA_deg, r.hr.aHR, 'LineStyle', r.style, 'Color', lineColors(m,:), ...
            'LineWidth', 1.5, 'DisplayName', sprintf('%s, SOI = %g deg', r.datasetName, r.SOI_deg));
        CA_marks = [r.hr.CA10 r.hr.CA50 r.hr.CA90];
        plot(CA_marks, interp1(r.hr.CA_deg, r.hr.aHR, CA_marks), 'o', ...
            'Color', lineColors(m,:), 'MarkerFaceColor', lineColors(m,:), 'HandleVisibility', 'off');
    end
    xlabel('Crank angle [deg CA]');
    ylabel('Cumulative heat release aHR [J]');
    title(sprintf('Cumulative heat release, %.1f bar (dots: CA10, 50, 90)', plotLoad_bar));
    legend('show', 'Location', 'best');
    grid on;

end

%% main_plots.m
% Makes 5 figures: (1) pressure + injector current vs crank angle,
% (2) pV diagram linear, (3) pV diagram log-log, (4) efficiency vs SOI,
% (5) NOx vs soot.
% Only edit USER SETTINGS. To overlay a second fuel, fill in ds(2).

clear; clc; close all;

%% SETTINGS

% Engine geometry
bore_m           = 104e-3;
stroke_m         = 85e-3;
conrod_m         = 136.5e-3;
compressionRatio = 21.5;
rpm              = 1500;

% Datasets: one folder with fdaq/sdaq files + one emissions CSV each
ds(1).name         = 'B7 diesel';
ds(1).folder       = fullfile('Data', 'Our group');
ds(1).LHV_J_per_kg = 43e6;
ds(1).emis         = 'emissions_diesel.csv';
ds(1).style        = '-';

% Second dataset: uncomment and fill in
% ds(2).name         = 'FUEL BLEND NAME';
% ds(2).folder       = fullfile('Data', 'FUEL BLEND FOLDER');
% ds(2).LHV_J_per_kg = NaN; % fill in a sourced LHV [J/kg]
% ds(2).emis         = 'emissions_blend.csv';
% ds(2).style        = '--';

% Load shown in Figures 1, 2 and 3 [bar]
plotLoad_bar = 3.0;

% Loads and their colours in Figures 4 and 5 (blue, orange, green)
loads_bar  = [1.5, 3.0, 4.5];
loadColors = [0.00 0.45 0.74;
              0.85 0.33 0.10;
              0.47 0.67 0.19];

%% Load and process all runs

for k = 1:length(ds)

    fdaqList = dir(fullfile(ds(k).folder, '*_fdaq.txt'));

    for j = 1:length(fdaqList)

        fdaqPath = fullfile(ds(k).folder, fdaqList(j).name);
        sdaqPath = strrep(fdaqPath, '_fdaq.txt', '_sdaq.txt');

        run = loadRun(fdaqPath, sdaqPath);
        run.p_bar = pegPressure(run.CA_deg, run.p_bar_raw, run.p_intake_bar);
        run.V_m3 = cylinderVolume(run.CA_deg, bore_m, stroke_m, conrod_m, compressionRatio);
        run.eta_i_percent = indicatedEfficiency(run.p_bar, run.V_m3, rpm, ...
                                                run.mdot_fuel_gps, ds(k).LHV_J_per_kg);
        run.datasetName = ds(k).name;
        run.style       = ds(k).style;

        ds(k).runs(j) = run;
    end
end

%% Results table

fprintf('\n%-14s %7s %9s %9s\n', 'Dataset', 'Load', 'SOI', 'eta_i');
fprintf('%-14s %7s %9s %9s\n', '', '[bar]', '[degCA]', '[%]');
fprintf('%s\n', repmat('-', 1, 42));

for k = 1:length(ds)
    for j = 1:length(ds(k).runs)
        r = ds(k).runs(j);
        fprintf('%-14s %7.1f %9.0f %9.1f\n', ds(k).name, r.load_bar, r.SOI_deg, r.eta_i_percent);
    end
end
fprintf('\n');

%% Runs shown in Figures 1, 2 and 3

selectedRuns = {};
for k = 1:length(ds)
    for j = 1:length(ds(k).runs)
        r = ds(k).runs(j);
        if abs(r.load_bar - plotLoad_bar) < 0.05
            selectedRuns{end+1} = r; 
        end
    end
end

lineColors = lines(max(length(selectedRuns), 1));

%% Figure 1: pressure + injector current vs crank angle

figure(1);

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
title(sprintf('Cylinder pressure and injector current, load = %.1f bar', plotLoad_bar));
legend('show', 'Location', 'best');
grid on;

%% Figure 2: pV diagram, linear axes

figure(2);
hold on;
for m = 1:length(selectedRuns)
    r = selectedRuns{m};
    plot(r.V_m3 * 1000, r.p_bar, 'LineStyle', r.style, 'Color', lineColors(m,:), ...
        'LineWidth', 1.5, 'DisplayName', sprintf('%s, SOI = %g deg', r.datasetName, r.SOI_deg));
end
xlabel('Volume [dm^3]');
ylabel('Pressure [bar]');
title(sprintf('pV diagram (linear axes), load = %.1f bar', plotLoad_bar));
legend('show', 'Location', 'best');
grid on;

%% Figure 3: pV diagram, log-log axes

figure(3);
set(gca, 'XScale', 'log', 'YScale', 'log');
hold on;
for m = 1:length(selectedRuns)
    r = selectedRuns{m};
    plot(r.V_m3 * 1000, r.p_bar, 'LineStyle', r.style, 'Color', lineColors(m,:), ...
        'LineWidth', 1.5, 'DisplayName', sprintf('%s, SOI = %g deg', r.datasetName, r.SOI_deg));
end
xlabel('Volume [dm^3]');
ylabel('Pressure [bar]');
title(sprintf('pV diagram (log-log axes), load = %.1f bar', plotLoad_bar));
legend('show', 'Location', 'best');
grid on;

%% Figure 4: efficiency vs SOI

figure(4);
hold on;
for k = 1:length(ds)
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
            'Marker', 'o', 'LineWidth', 1.5, ...
            'DisplayName', sprintf('%s, %.1f bar', ds(k).name, loads_bar(L)));
    end
end
xlabel('Start of injection, SOI [deg bTDC]');
ylabel('Indicated efficiency [%]');
title('Indicated efficiency vs start of injection');
legend('show', 'Location', 'best');
grid on;

%% Figure 5: NOx vs soot (labels = SOI)

figure(5);
hold on;
for k = 1:length(ds)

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
            'Marker', 'o', 'MarkerFaceColor', loadColors(L,:), 'LineWidth', 1.5, ...
            'DisplayName', sprintf('%s, %.1f bar', ds(k).name, loads_bar(L)));
        text(FSN + 0.003, NOx, string(SOI), 'FontSize', 8);
    end
end
xlabel('Soot, FSN [-]');
ylabel('NOx [ppm]');
title('NOx vs soot trade-off (labels = SOI in deg bTDC)');
legend('show', 'Location', 'best');
grid on;


%% Helper functions

function run = loadRun(fdaqPath, sdaqPath)
[~, nameOnly] = fileparts(fdaqPath);
tokens = strsplit(nameOnly, '_');
run.load_bar = str2double(tokens{end-2});
run.SOI_deg  = str2double(tokens{end-1});

fdaq = readmatrix(fdaqPath);
nPoints = 3600;
nCycles = size(fdaq, 1) / nPoints;

CA_mat = reshape(fdaq(:,1), nPoints, nCycles);
p_mat  = reshape(fdaq(:,2), nPoints, nCycles);
i_mat  = reshape(fdaq(:,3), nPoints, nCycles);

run.CA_deg    = CA_mat(:,1);
run.p_bar_raw = mean(p_mat, 2);
run.i_A       = mean(i_mat, 2);

sdaq = readmatrix(sdaqPath);
run.mdot_fuel_gps = mean(sdaq(21:end, 1));
run.p_intake_bar  = mean(sdaq(21:end, 4));
end


function p_bar = pegPressure(CA_deg, p_bar_raw, p_intake_bar)
inWindow = CA_deg >= -185 & CA_deg <= -175;
offset   = p_intake_bar - mean(p_bar_raw(inWindow));
p_bar    = p_bar_raw + offset;
end


function V_m3 = cylinderVolume(CA_deg, bore_m, stroke_m, conrod_m, compressionRatio)
r_m   = stroke_m / 2;
Ap_m2 = pi/4 * bore_m^2;
Vd_m3 = Ap_m2 * stroke_m;
Vc_m3 = Vd_m3 / (compressionRatio - 1);

V_m3 = Vc_m3 + Ap_m2 * ( r_m*(1 - cosd(CA_deg)) + conrod_m ...
                         - sqrt(conrod_m^2 - (r_m*sind(CA_deg)).^2) );
end


function eta_i_percent = indicatedEfficiency(p_bar, V_m3, rpm, mdot_fuel_gps, LHV_J_per_kg)
p_Pa = [p_bar(:); p_bar(1)] * 1e5;
V    = [V_m3(:);  V_m3(1)];
W_J  = trapz(V, p_Pa);

P_W         = W_J * rpm / 120;
fuelPower_W = (mdot_fuel_gps / 1000) * LHV_J_per_kg;

eta_i_percent = 100 * P_W / fuelPower_W;
end

function run = loadRun(fdaqPath, sdaqPath)
% Loads one run: reads load and SOI from the file name, averages pressure
% and injector current over all cycles, and takes mean fuel flow and intake pressure.
[~, nameOnly] = fileparts(fdaqPath);
[run.load_bar, run.SOI_deg] = loadAndSOIFromName(nameOnly);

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

function [load_bar, SOI_deg] = loadAndSOIFromName(nameOnly)
% Reads load [bar] and SOI [deg bTDC] from the file name. Four naming styles:
%   ..._diesel_1.5_14_fdaq          (B7, Group 41)
%   ..._IMEP1.5_SOI14_fdaq          (OME12.5)
%   ..._IMEP2_1.5P_14a_fdaq         (HVO and OME25, comma allowed: 4,5P)
%   ..._IMEP1.5_14d_fdaq            (OME8)
t = regexp(nameOnly, '_IMEP([\d.,]+)_SOI(\d+)_', 'tokens', 'once');
if isempty(t)
    t = regexp(nameOnly, '_([\d.,]+)P_(\d+)[aA]_', 'tokens', 'once');
end
if isempty(t)
    t = regexp(nameOnly, '_IMEP([\d.,]+)_(\d+)[a-zA-Z]_', 'tokens', 'once');
end
if isempty(t)
    tokens = strsplit(nameOnly, '_');
    t = tokens(end-2:end-1);
end
load_bar = str2double(strrep(t{1}, ',', '.'));
SOI_deg  = str2double(t{2});
if isnan(load_bar) || isnan(SOI_deg)
    warning('loadRun: could not read load and SOI from %s', nameOnly);
end
end

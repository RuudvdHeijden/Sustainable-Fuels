function run = loadRun(fdaqPath, sdaqPath)
% Loads one run: reads load and SOI from the file name, averages pressure
% and injector current over all cycles, and takes mean fuel flow and intake pressure.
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

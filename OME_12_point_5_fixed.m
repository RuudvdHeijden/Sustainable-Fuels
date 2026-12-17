%% Info
% Toerental: 1500 RPM
% SOA van 4.2º voor TDC
% Resolutie van 0.2º CA
% Data voor 69 cycles (maximale van de Smetec, de OGO gensets kunnen in principe “onbeperkt” aan)
% 
%% init
clear all; clc;close all;
set(0,'DefaultFigureVisible','off');
addpath( "Functions","Nasa");
%% Units
mm      = 1e-3;dm=0.1;
bara    = 1e5;
MJ      = 1e6;
kWhr    = 1000*3600;
volperc = 0.01; % Emissions are in volume percentages
ppm     = 1e-6; % Some are in ppm (also a volume- not a mass-fraction)
g       = 1e-3;
s       = 1;
%% Load NASA maybe you need it at some point?
% Global (for the Nasa database in case you wish to use it).
global Runiv
Runiv = 8.314;
[SpS,El]        = myload(fullfile('Nasa','NasaThermalDatabase.mat'),{'Diesel','O2','N2','CO2','H2O'});
%% Engine geom data (check if these are correct)
Cyl.Bore                = 104*mm;
Cyl.Stroke              = 85*mm;
Cyl.CompressionRatio    = 21.5;
Cyl.ConRod              = 136.5*mm;
Cyl.TDCangle            = 180;
% -- Valve closing events can sometimes be seen in fast oscillations in the pressure signal (due
% to the impact when the Valve hits its seat).
CaIVO = -355;
CaIVC = -135;
CaEVO = 149;
CaEVC = -344;
CaSOI = -3.2;
% Write a function [V] = CylinderVolume(Ca,Cyl) that will give you Volume
% for the given Cyl geometry. If you can do that you can create pV-diagrams
%% Fuel properties of the blend
x_OME3_vol = 0.125;      % OME3 share of the blend BY VOLUME (minutes meeting 7)
x_B7_vol   = 1 - x_OME3_vol;
rho_B7     = 836.1;      % [kg/m3] B7, handbook Table 2.1
rho_OME3   = 1057;       % [kg/m3] OME, Sandia ECN fuel table (OME3-6 mix)
LHV_B7     = 43.0e6;     % [J/kg]  B7, handbook Table 2.1
LHV_OME3   = 19.6e6;     % [J/kg]  OME3, Pitsch et al. 2024 (Jono, SSA 2)
wC_B7      = 0.858;      % [-] carbon mass fraction B7, handbook Table 2.1
wC_OME3_ECN = 0.43;      % [-] carbon mass fraction OME, Sandia ECN

% Volume fraction -> mass fraction (LHV and carbon content are per kg)
x_OME3_mass = x_OME3_vol*rho_OME3 / (x_OME3_vol*rho_OME3 + x_B7_vol*rho_B7);
x_B7_mass   = 1 - x_OME3_mass;
LHV_blend   = x_B7_mass*LHV_B7 + x_OME3_mass*LHV_OME3;      % [J/kg]
wC_blend    = x_B7_mass*wC_B7  + x_OME3_mass*wC_OME3_ECN;   % [-]
fprintf('OME12.5: OME3 %.1f wt%%, LHV %.1f MJ/kg, carbon %.1f wt%%\n', ...
        100*x_OME3_mass, LHV_blend/1e6, 100*wC_blend);

%% Load data (if txt file)
FullName        = fullfile('Data','ExampleDataSet.txt');
dataIn          = table2array(readtable(FullName));
[Nrows,Ncols]   = size(dataIn);                    % Determine size of array
NdatapointsperCycle = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles         = Nrows/NdatapointsperCycle;       % This must be an integer. If not checkwhat is going on
Ca              = reshape(dataIn(:,1),[],Ncycles); % Both p and Ca are now matrices of size (NCa,Ncycles)
p               = reshape(dataIn(:,2),[],Ncycles)*bara; % type 'help reshape' in the command window if you want to know what it does (reshape is a Matlab buit-in command
%% Plotting 
f1=figure(1);
set(f1,'Position',[ 200 800 1200 400]);             % Just a size I like. Your choice
pp = plot(Ca,p/bara,'LineWidth',1);                 % Plots the whole matrix
xlabel('Ca');ylabel('p [bar]');                     % Always add axis labels
xlim([-360 360]);ylim([0 50]);                      % Matter of taste
iselect = 10;                                    % Plot cycle 10 again in the same plot to emphasize it. Just to show how to access individual cycles.
line(Ca(:,iselect),p(:,iselect)/bara,'LineWidth',2,'Color','r');
YLIM = ylim;
% Add some extras to the plot
line([CaIVC CaIVC],YLIM,'LineWidth',1,'Color','b'); % Plot a vertical line at IVC. Just for reference not a particular reason.
line([CaEVO CaEVO],YLIM,'LineWidth',1,'Color','r'); % Plot a vertical line at EVO. Just for reference not a particular reason.
set(gca,'XTick',[-360:60:360],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title('All cycles in one plot.')
%% pV-diagram (example data)
V = CylinderVolume(Ca(:,iselect),Cyl);
f2 = figure(2);
set(f2,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(2,1,1)
plot(V/dm^3,p(:,iselect)/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(2,1,2)
loglog(V/dm^3,p(:,iselect)/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})




%% PV Diagram OME12point5 B7 (87,5%) - OME3 (12,5%) 4.5 bar 14 

iselect=200;

%load data for OME12point5 4.5 bar, 14
OME12point5_4point5bar_14        = fullfile('Data','20261201_0000008_OME12.5_1500RPM_IMEP4.5_SOI14_fdaq.txt'); 
dataIn_OME12point5_4point5bar_14          = table2array(readtable(OME12point5_4point5bar_14));
[Nrows_OME12point5_4point5bar_14,Ncols_OME12point5_OME_4point5bar_14]   = size(dataIn_OME12point5_4point5bar_14);                    % Determine size of array
NdatapointsperCycle_OME12point5_4point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_4point5bar_14         = Nrows_OME12point5_4point5bar_14/NdatapointsperCycle_OME12point5_4point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_4point5bar_14              = reshape(dataIn_OME12point5_4point5bar_14(:,1),[],Ncycles_OME12point5_4point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_4point5bar_14               = reshape(dataIn_OME12point5_4point5bar_14(:,2),[],Ncycles_OME12point5_4point5bar_14)*bara;



%To plot PV diagram
V_OME12point5_4point5bar_14 = CylinderVolume(Ca_OME12point5_4point5bar_14(:,iselect),Cyl);

Ca_plot = Ca_OME12point5_4point5bar_14(:,iselect);   %I believe all Ca plots are the same size so this can be generalised from 1 of the files

p_plot_4point5bar_14 = p_OME12point5_4point5bar_14(:,iselect)/bara;

V_plot_4point5bar_14 = V_OME12point5_4point5bar_14/dm^3;

idx = (Ca_plot >= -180) & (Ca_plot <= 180);  %Filter for the cycle. 



f3 = figure(3);
set(f3,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(3,1,1)
plot(V_plot_4point5bar_14(idx),p_plot_4point5bar_14(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(3,1,2)
loglog(V_plot_4point5bar_14(idx),p_plot_4point5bar_14(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})



%Work done 

W_OME12point5_4point5bar_14 = mean(trapz(V_OME12point5_4point5bar_14,p_OME12point5_4point5bar_14));   % work per cycle [J], mean of all cycles






%Load the slow data file 
OME12point5_4point5bar_14_slow        = fullfile('Data','20261201_0000008_OME12.5_1500RPM_IMEP4.5_SOI14_sdaq.txt'); 
dataIn_OME12point5_4point5bar_14_slow          = table2array(readtable(OME12point5_4point5bar_14_slow));
mflow_OME12point5_4point5bar_14               = dataIn_OME12point5_4point5bar_14_slow(:,1);
m_OME12point5_4point5bar_14 = mean(mflow_OME12point5_4point5bar_14)/1000 * 120/1500;   % fuel per cycle [kg] = mean flow [g/s] / 1000 x time per cycle (120/1500 s)

eta_OME12point5_4point5bar_14 = efficiency(m_OME12point5_4point5bar_14, LHV_blend, W_OME12point5_4point5bar_14);




%% PV diagram OME12point5 B7 (87,5%) - OME3 (12,5%) 3.0 bar 14 


%load data for OME12point5 3.0 bar, 14
OME12point5_3bar_14        = fullfile('Data','20261201_0000006_OME12.5_1500RPM_IMEP3_SOI14_fdaq.txt'); 
dataIn_OME12point5_3bar_14          = table2array(readtable(OME12point5_3bar_14));
[Nrows_OME12point5_3bar_14,Ncols_OME12point5_3bar_14]   = size(dataIn_OME12point5_3bar_14);                    % Determine size of array
NdatapointsperCycle_OME12point5_3bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_3bar_14         = Nrows_OME12point5_3bar_14/NdatapointsperCycle_OME12point5_3bar_14;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_3bar_14              = reshape(dataIn_OME12point5_3bar_14(:,1),[],Ncycles_OME12point5_3bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_3bar_14               = reshape(dataIn_OME12point5_3bar_14(:,2),[],Ncycles_OME12point5_3bar_14)*bara;

%To plot PV diagram
V_OME12point5_3bar_14 = CylinderVolume(Ca_OME12point5_3bar_14(:,iselect),Cyl);

p_plot_3bar_14 = p_OME12point5_3bar_14(:,iselect)/bara;

V_plot_3bar_14 = V_OME12point5_3bar_14/dm^3;

f4 = figure(4);
set(f4,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(4,1,1)
plot(V_plot_3bar_14(idx),p_plot_3bar_14(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(4,1,2)
loglog(V_plot_3bar_14(idx),p_plot_3bar_14(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})

%Work done 
W_OME12point5_3bar_14 = mean(trapz(V_OME12point5_3bar_14,p_OME12point5_3bar_14));   % work per cycle [J], mean of all cycles



%Load the slow data file 
OME12point5_3bar_14_slow        = fullfile('Data','20261201_0000006_OME12.5_1500RPM_IMEP3_SOI14_sdaq.txt'); 
dataIn_OME12point5_3bar_14_slow          = table2array(readtable(OME12point5_3bar_14_slow));
mflow_OME12point5_3bar_14               = dataIn_OME12point5_3bar_14_slow(:,1);
m_OME12point5_3bar_14 = mean(mflow_OME12point5_3bar_14)/1000 * 120/1500;   % fuel per cycle [kg] = mean flow [g/s] / 1000 x time per cycle (120/1500 s)

eta_OME12point5_3bar_14 = efficiency(m_OME12point5_3bar_14, LHV_blend, W_OME12point5_3bar_14);



%% PV diagram OME12point5 B7 (87,5%) - OME3 (12,5%) 3.0 bar 17 


%load data for OME12point5 3.0 bar, 17
OME12point5_3bar_17        = fullfile('Data','20261201_0000007_OME12.5_1500RPM_IMEP3_SOI17_fdaq.txt'); 
dataIn_OME12point5_3bar_17          = table2array(readtable(OME12point5_3bar_17));
[Nrows_OME12point5_3bar_17,Ncols_OME12point5_3bar_17]   = size(dataIn_OME12point5_3bar_17);                    % Determine size of array
NdatapointsperCycle_OME12point5_3bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_3bar_17         = Nrows_OME12point5_3bar_17/NdatapointsperCycle_OME12point5_3bar_17;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_3bar_17              = reshape(dataIn_OME12point5_3bar_17(:,1),[],Ncycles_OME12point5_3bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_3bar_17               = reshape(dataIn_OME12point5_3bar_17(:,2),[],Ncycles_OME12point5_3bar_17)*bara; %Pascals

%To plot PV diagram
V_OME12point5_3bar_17 = CylinderVolume(Ca_OME12point5_3bar_17(:,iselect),Cyl);

p_plot_3bar_17 = p_OME12point5_3bar_17(:,iselect)/bara;

V_plot_3bar_17 = V_OME12point5_3bar_17/dm^3;


f5 = figure(5);
set(f5,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(5,1,1)
plot(V_plot_3bar_17(idx),p_plot_3bar_17(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(5,1,2)
loglog(V_plot_3bar_17(idx),p_plot_3bar_17(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_OME12point5_3bar_17 = mean(trapz(V_OME12point5_3bar_17,p_OME12point5_3bar_17));   % work per cycle [J], mean of all cycles


%Load the slow data file 
OME12point5_3bar_17_slow        = fullfile('Data','20261201_0000007_OME12.5_1500RPM_IMEP3_SOI17_sdaq.txt'); 
dataIn_OME12point5_3bar_17_slow          = table2array(readtable(OME12point5_3bar_17_slow));
mflow_OME12point5_3bar_17               = dataIn_OME12point5_3bar_17_slow(:,1);
m_OME12point5_3bar_17 = mean(mflow_OME12point5_3bar_17)/1000 * 120/1500;   % fuel per cycle [kg] = mean flow [g/s] / 1000 x time per cycle (120/1500 s)

eta_OME12point5_3bar_17 = efficiency(m_OME12point5_3bar_17, LHV_blend, W_OME12point5_3bar_17);


%% PV diagram OME12point5 B7 (87,5%) - OME3 (12,5%) 1.5 bar 14 


%load data for OME12point5 1.5 bar, 14
OME12point5_1point5bar_14        = fullfile('Data','20261201_0000001_OME12.5_1500RPM_IMEP1.5_SOI14_fdaq.txt'); 
dataIn_OME12point5_1point5bar_14          = table2array(readtable(OME12point5_1point5bar_14));
[Nrows_OME12point5_1point5bar_14,Ncols_OME12point5_1point5bar_14]   = size(dataIn_OME12point5_1point5bar_14);                    % Determine size of array
NdatapointsperCycle_OME12point5_1point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_1point5bar_14         = Nrows_OME12point5_1point5bar_14/NdatapointsperCycle_OME12point5_1point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_1point5bar_14              = reshape(dataIn_OME12point5_1point5bar_14(:,1),[],Ncycles_OME12point5_1point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_1point5bar_14               = reshape(dataIn_OME12point5_1point5bar_14(:,2),[],Ncycles_OME12point5_1point5bar_14)*bara;

%To plot PV diagram
V_OME12point5_1point5bar_14 = CylinderVolume(Ca_OME12point5_1point5bar_14(:,iselect),Cyl);

p_plot_1point5bar_14 = p_OME12point5_1point5bar_14(:,iselect)/bara;

V_plot_1point5bar_14 = V_OME12point5_1point5bar_14/dm^3;


f7 = figure(7);
set(f7,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(7,1,1)
plot(V_plot_1point5bar_14(idx),p_plot_1point5bar_14(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(7,1,2)
loglog(V_plot_1point5bar_14(idx),p_plot_1point5bar_14(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_OME12point5_1point5bar_14 = mean(trapz(V_OME12point5_1point5bar_14,p_OME12point5_1point5bar_14));   % work per cycle [J], mean of all cycles



%Load the slow data file 
OME12point5_1point5bar_14_slow        = fullfile('Data','20261201_0000001_OME12.5_1500RPM_IMEP1.5_SOI14_sdaq.txt'); 
dataIn_OME12point5_1point5bar_14_slow          = table2array(readtable(OME12point5_1point5bar_14_slow));
mflow_OME12point5_1point5bar_14               = dataIn_OME12point5_1point5bar_14_slow(:,1);
m_OME12point5_1point5bar_14 = mean(mflow_OME12point5_1point5bar_14)/1000 * 120/1500;   % fuel per cycle [kg] = mean flow [g/s] / 1000 x time per cycle (120/1500 s)

eta_OME12point5_1point5bar_14 = efficiency(m_OME12point5_1point5bar_14, LHV_blend, W_OME12point5_1point5bar_14);



%% PV diagram OME12point5 B7 (87,5%) - OME3 (12,5%) 1.5 bar 17 


%load data for OME12point5 1.5 bar, 17
OME12point5_1point5bar_17        = fullfile('Data','20261201_0000003_OME12.5_1500RPM_IMEP1.5_SOI17_fdaq.txt'); 
dataIn_OME12point5_1point5bar_17          = table2array(readtable(OME12point5_1point5bar_17));
[Nrows_OME12point5_1point5bar_17,Ncols_OME12point5_1point5bar_17]   = size(dataIn_OME12point5_1point5bar_17);                    % Determine size of array
NdatapointsperCycle_OME12point5_1point5bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_1point5bar_17         = Nrows_OME12point5_1point5bar_17/NdatapointsperCycle_OME12point5_1point5bar_17;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_1point5bar_17              = reshape(dataIn_OME12point5_1point5bar_17(:,1),[],Ncycles_OME12point5_1point5bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_1point5bar_17               = reshape(dataIn_OME12point5_1point5bar_17(:,2),[],Ncycles_OME12point5_1point5bar_17)*bara;

%To plot PV diagram
V_OME12point5_1point5bar_17 = CylinderVolume(Ca_OME12point5_1point5bar_17(:,iselect),Cyl);

p_plot_1point5bar_17 = p_OME12point5_1point5bar_17(:,iselect)/bara;

V_plot_1point5bar_17 = V_OME12point5_1point5bar_17/dm^3;


f8 = figure(8);
set(f8,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(8,1,1)
plot(V_plot_1point5bar_17(idx),p_plot_1point5bar_17(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(8,1,2)
loglog(V_plot_1point5bar_17(idx),p_plot_1point5bar_17(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_OME12point5_1point5bar_17 = mean(trapz(V_OME12point5_1point5bar_17,p_OME12point5_1point5bar_17));   % work per cycle [J], mean of all cycles



%Load the slow data file 
OME12point5_1point5bar_17_slow        = fullfile('Data','20261201_0000003_OME12.5_1500RPM_IMEP1.5_SOI17_sdaq.txt'); 
dataIn_OME12point5_1point5bar_17_slow          = table2array(readtable(OME12point5_1point5bar_17_slow));
mflow_OME12point5_1point5bar_17               = dataIn_OME12point5_1point5bar_17_slow(:,1);
m_OME12point5_1point5bar_17 = mean(mflow_OME12point5_1point5bar_17)/1000 * 120/1500;   % fuel per cycle [kg] = mean flow [g/s] / 1000 x time per cycle (120/1500 s)

eta_OME12point5_1point5bar_17 = efficiency(m_OME12point5_1point5bar_17, LHV_blend, W_OME12point5_1point5bar_17);



%% PV diagram OME12point5 B7 (87,5%) - OME3 (12,5%) 1.5 bar 19


%load data for OME12point5 1.5 bar, 19
OME12point5_1point5bar_19        = fullfile('Data','20261201_0000004_OME12.5_1500RPM_IMEP1.5_SOI19_fdaq.txt'); 
dataIn_OME12point5_1point5bar_19          = table2array(readtable(OME12point5_1point5bar_19));
[Nrows_OME12point5_1point5bar_19,Ncols_OME12point5_1point5bar_19]   = size(dataIn_OME12point5_1point5bar_19);                    % Determine size of array
NdatapointsperCycle_OME12point5_1point5bar_19 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_1point5bar_19         = Nrows_OME12point5_1point5bar_19/NdatapointsperCycle_OME12point5_1point5bar_19;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_1point5bar_19              = reshape(dataIn_OME12point5_1point5bar_19(:,1),[],Ncycles_OME12point5_1point5bar_19); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_1point5bar_19               = reshape(dataIn_OME12point5_1point5bar_19(:,2),[],Ncycles_OME12point5_1point5bar_19)*bara;

%To plot PV diagram
V_OME12point5_1point5bar_19 = CylinderVolume(Ca_OME12point5_1point5bar_19(:,iselect),Cyl);

p_plot_1point5bar_19 = p_OME12point5_1point5bar_19(:,iselect)/bara;

V_plot_1point5bar_19 = V_OME12point5_1point5bar_19/dm^3;

f9 = figure(9);
set(f9,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(9,1,1)
plot(V_plot_1point5bar_19(idx),p_plot_1point5bar_19(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(9,1,2)
loglog(V_plot_1point5bar_19(idx),p_plot_1point5bar_19(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_OME12point5_1point5bar_19 = mean(trapz(V_OME12point5_1point5bar_19,p_OME12point5_1point5bar_19));   % work per cycle [J], mean of all cycles



%Load the slow data file 
OME12point5_1point5bar_19_slow        = fullfile('Data','20261201_0000004_OME12.5_1500RPM_IMEP1.5_SOI19_sdaq.txt'); 
dataIn_OME12point5_1point5bar_19_slow          = table2array(readtable(OME12point5_1point5bar_19_slow));
mflow_OME12point5_1point5bar_19               = dataIn_OME12point5_1point5bar_19_slow(:,1);
m_OME12point5_1point5bar_19 = mean(mflow_OME12point5_1point5bar_19)/1000 * 120/1500;   % fuel per cycle [kg] = mean flow [g/s] / 1000 x time per cycle (120/1500 s)

eta_OME12point5_1point5bar_19 = efficiency(m_OME12point5_1point5bar_19, LHV_blend, W_OME12point5_1point5bar_19);




%% PV diagram OME12point5 B7 (87,5%) - OME3 (12,5%) 1.5 bar 21 

%load data for OME12point5 1.5 bar, 21
OME12point5_1point5bar_21        = fullfile('Data','20261201_0000005_OME12.5_1500RPM_IMEP1.5_SOI21_fdaq.txt'); 
dataIn_OME12point5_1point5bar_21          = table2array(readtable(OME12point5_1point5bar_21));
[Nrows_OME12point5_1point5bar_21,Ncols_OME12point5_1point5bar_21]   = size(dataIn_OME12point5_1point5bar_21);                    % Determine size of array
NdatapointsperCycle_OME12point5_1point5bar_21 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_1point5bar_21         = Nrows_OME12point5_1point5bar_21/NdatapointsperCycle_OME12point5_1point5bar_21;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_1point5bar_21              = reshape(dataIn_OME12point5_1point5bar_21(:,1),[],Ncycles_OME12point5_1point5bar_21); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_1point5bar_21               = reshape(dataIn_OME12point5_1point5bar_21(:,2),[],Ncycles_OME12point5_1point5bar_21)*bara;

%To plot PV diagram
V_OME12point5_1point5bar_21 = CylinderVolume(Ca_OME12point5_1point5bar_21(:,iselect),Cyl);

p_plot_1point5bar_21 = p_OME12point5_1point5bar_21(:,iselect)/bara;

V_plot_1point5bar_21 = V_OME12point5_1point5bar_21/dm^3;


f10 = figure(10);
set(f10,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(10,1,1)
plot(V_plot_1point5bar_21(idx),p_plot_1point5bar_21(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(10,1,2)
loglog(V_plot_1point5bar_21(idx),p_plot_1point5bar_21(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_OME12point5_1point5bar_21 = mean(trapz(V_OME12point5_1point5bar_21,p_OME12point5_1point5bar_21));   % work per cycle [J], mean of all cycles



%Load the slow data file 
OME12point5_1point5bar_21_slow        = fullfile('Data','20261201_0000005_OME12.5_1500RPM_IMEP1.5_SOI21_sdaq.txt'); 
dataIn_OME12point5_1point5bar_21_slow          = table2array(readtable(OME12point5_1point5bar_21_slow));
mflow_OME12point5_1point5bar_21               = dataIn_OME12point5_1point5bar_21_slow(:,1);
m_OME12point5_1point5bar_21 = mean(mflow_OME12point5_1point5bar_21)/1000 * 120/1500;   % fuel per cycle [kg] = mean flow [g/s] / 1000 x time per cycle (120/1500 s)

eta_OME12point5_1point5bar_21 = efficiency(m_OME12point5_1point5bar_21, LHV_blend, W_OME12point5_1point5bar_21);



%% Crankshaft angle diagrams

%4.5 bar, 14

figure;
plot(Ca_OME12point5_4point5bar_14(:,iselect),p_OME12point5_4point5bar_14(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 4.5 bar 14');


%3.0 bar, 14

figure;
plot(Ca_OME12point5_3bar_14(:,iselect),p_OME12point5_3bar_14(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3 bar 14');

%3.0 bar, 16

figure;
plot(Ca_OME12point5_3bar_17(:,iselect),p_OME12point5_3bar_17(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3 bar 17');

%1.5 bar, 14

figure;
plot(Ca_OME12point5_1point5bar_14(:,iselect),p_OME12point5_1point5bar_14(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 14');


%1.5 bar, 17

figure;
plot(Ca_OME12point5_1point5bar_17(:,iselect),p_OME12point5_1point5bar_17(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 17');

%1.5 bar, 19

figure;
plot(Ca_OME12point5_1point5bar_19(:,iselect),p_OME12point5_1point5bar_19(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 19');

%1.5 bar, 21

figure;
plot(Ca_OME12point5_1point5bar_21(:,iselect),p_OME12point5_1point5bar_21(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 21');

%% Gas analyser readings
% Enter the average readings from the analyser during stable engine operation.

% 1 = OME12point5 4.5 bar, 14 SOI
% 2 = OME12point5 3.0 bar, 14 SOI
% 3 = OME12point5 3.0 bar, 17 SOI
% 4 = OME12point5 1.5 bar, 14 SOI
% 5 = OME12point5 1.5 bar, 17 SOI
% 6 = OME12point5 1.5 bar, 19 SOI
% 7 = OME12point5 1.5 bar, 21 SOI

lambda_measured = [3.052; 4.594; 4.594; 7.563; 8.236; 7.786; 7.75];           % Measured excess-air ratio [-]
CO2_measured_vol_pct = [4.57; 3.03; 3.04; 1.83; 1.69; 1.78; 1.79];              % Measured CO2 concentration [vol-%]
CO_measured_vol_pct = [0.02; 0.02; 0.01; 0.03; 0.02; 0.02; 0.02];              % Measured CO concentration [vol-%]
O2_measured_vol_pct = [13.83; 16.11; 16.08; 17.97; 18.17; 17.97; 17.98];       % Measured O2 concentration [vol-%]
HC_measured_ppm = [9; 11; 5; 11; 5; 10; 11];                          % Value shown on the HC display
NOx_measured_ppm = [429; 251; 360; 104; 146; 194; 224];                         % Measured NOx concentration [ppm]
lambda_measured(lambda_measured == 0) = NaN;                            % 0 = no lambda reading from the analyser
FSN_measured = [0.11; 0.07; 0.04; 0.11; 0.11; 0.09; 0.06];                      % Measured Soots

%% THEORETICAL EMISSION CALCULATIONS

mflow_all = {
    mflow_OME12point5_4point5bar_14
    mflow_OME12point5_3bar_14
    mflow_OME12point5_3bar_17
    mflow_OME12point5_1point5bar_14
    mflow_OME12point5_1point5bar_17
    mflow_OME12point5_1point5bar_19
    mflow_OME12point5_1point5bar_21
};

sdaq_all = {
    dataIn_OME12point5_4point5bar_14_slow
    dataIn_OME12point5_3bar_14_slow
    dataIn_OME12point5_3bar_17_slow
    dataIn_OME12point5_1point5bar_14_slow
    dataIn_OME12point5_1point5bar_17_slow
    dataIn_OME12point5_1point5bar_19_slow
    dataIn_OME12point5_1point5bar_21_slow
};

% Blend proportions and densities: see the fuel properties block at the top

u_NOx_B7 = 0.001586;
u_NOx_OME = 0.001596;

u_NOx_mix_approx = x_B7_mass*u_NOx_B7 + x_OME3_mass*u_NOx_OME;

% Resultvectors
mdot_fuel_g_s = NaN(7,1);
mdot_air_g_s = NaN(7,1);
mdot_exhaust_g_s = NaN(7,1);
mdot_NOx_mg_s = NaN(7,1);


% Atomic molar masses [g/mol]
M_C = 12.011;
M_H = 1.008;
M_O = 15.999;
M_O2 = 31.998;
M_N2 = 28.014;

% B7 elemental mass fractions
wC_B7 = 0.858;
wH_B7 = 0.136;
wO_B7 = 0.006;

% OME3 formula: C5H12O4
M_OME3 = 5*M_C + 12*M_H + 4*M_O;
wC_OME3 = 5*M_C / M_OME3;
wH_OME3 = 12*M_H / M_OME3;
wO_OME3 = 4*M_O / M_OME3;

% Elemental mass fractions of the blend
wC_mix = x_B7_mass*wC_B7 + x_OME3_mass*wC_OME3;
wH_mix = x_B7_mass*wH_B7 + x_OME3_mass*wH_OME3;
wO_mix = x_B7_mass*wO_B7 + x_OME3_mass*wO_OME3;

% Element amounts per kg of fuel [mol/kg]
nC = wC_mix * 1000 / M_C;
nH = wH_mix * 1000 / M_H;
nO = wO_mix * 1000 / M_O;

% Stoichiometric oxygen requirement [mol O2/kg fuel]
nO2_stoich = nC + nH/4 - nO/2;

% Stoichiometric air-fuel ratio [kg air/kg fuel]
AFRst_mix = nO2_stoich * (M_O2 + 3.76*M_N2) / 1000;

% Preallocate result vectors
CO2_theoretical_dry_vol_pct = NaN(7,1);
O2_theoretical_dry_vol_pct = NaN(7,1);

for i = 1:7

    mdot_fuel_g_s(i) = mean(mflow_all{i}, 'omitnan');   % average fuel mass flow [g/s]

    if ~isnan(lambda_measured(i))

        % Theoretical dry exhaust gas composition
        nO2_excess = (lambda_measured(i) - 1) * nO2_stoich;
        nN2 = 3.76 * lambda_measured(i) * nO2_stoich;

        nDry = nC + nO2_excess + nN2;

        CO2_theoretical_dry_vol_pct(i) = 100 * nC / nDry;
        O2_theoretical_dry_vol_pct(i) = 100 * nO2_excess / nDry;

        % Estimated air and exhaust mass flows [g/s]
        mdot_air_g_s(i) = lambda_measured(i) * AFRst_mix * mdot_fuel_g_s(i);
        mdot_exhaust_g_s(i) = mdot_air_g_s(i) + mdot_fuel_g_s(i);

        % Estimated NOx mass flow [mg/s]
        mdot_NOx_mg_s(i) = u_NOx_mix_approx * ...
                       NOx_measured_ppm(i) * mdot_exhaust_g_s(i);

    end
end

% Theoretical CO is assumed to be zero for complete combustion
CO_theoretical_vol_pct = zeros(7,1);

%% KPIs: IMEP, power, efficiency, BSFC, BSCO2, BSNOx
% All values come from the cylinder pressure, so they are indicated values.
% Rows are in the same order as the gas analyser readings above.

Load_bar = [4.5; 3; 3; 1.5; 1.5; 1.5; 1.5];   % set IMEP [bar]
SOI_deg  = [14; 14; 17; 14; 17; 19; 21];   % start of injection [deg bTDC]

W = [ W_OME12point5_4point5bar_14;
      W_OME12point5_3bar_14;
      W_OME12point5_3bar_17;
      W_OME12point5_1point5bar_14;
      W_OME12point5_1point5bar_17;
      W_OME12point5_1point5bar_19;
      W_OME12point5_1point5bar_21 ];   % work per cycle [J]

eta_pct = 100*[ eta_OME12point5_4point5bar_14;
      eta_OME12point5_3bar_14;
      eta_OME12point5_3bar_17;
      eta_OME12point5_1point5bar_14;
      eta_OME12point5_1point5bar_17;
      eta_OME12point5_1point5bar_19;
      eta_OME12point5_1point5bar_21 ];   % indicated efficiency [%]

Vd    = pi/4*Cyl.Bore^2*Cyl.Stroke;     % displacement volume [m3]
IMEP  = W/Vd/bara;                       % [bar], check: close to Load_bar
P_kW  = W*1500/120/1000;                 % indicated power [kW] (1 cycle = 2 revolutions)
BSFC  = mdot_fuel_g_s ./ P_kW * 3600;    % [g/kWh]

% CO2 by carbon balance: all carbon in the fuel leaves as CO2 (CO and HC are tiny).
BSCO2 = BSFC * wC_blend * 44.01/12.011; % [g/kWh]

%% Soot / eBC and exploratory CO2-equivalent calculation

nExp = numel(FSN_measured);
FSN = FSN_measured(:);

% Check that FSN readings and SlowDAQ files have matching lengths
if numel(sdaq_all) ~= nExp
    error('The number of SlowDAQ files must match the number of FSN readings.');
end

% SlowDAQ column averages
fuelFlow_SDAQ_g_s = NaN(nExp,1);
airFlow_SDAQ_g_s  = NaN(nExp,1);
T_exhaust_C       = NaN(nExp,1);

for k = 1:nExp
    fuelFlow_SDAQ_g_s(k) = mean(sdaq_all{k}(:,1), 'omitnan');
    T_exhaust_C(k)       = mean(sdaq_all{k}(:,3), 'omitnan');
    airFlow_SDAQ_g_s(k)  = mean(sdaq_all{k}(:,5), 'omitnan');
end

% Exhaust mass flow estimated from measured air and fuel flows
mdot_exhaust_soot_g_s = fuelFlow_SDAQ_g_s + airFlow_SDAQ_g_s;

% Exhaust pressure was not measured.
% Atmospheric absolute pressure is assumed as a first estimate.
p_exhaust_abs_Pa = 101325;
M_exhaust_kg_mol = 0.029; % approximate exhaust-gas molar mass
R_univ = 8.314;           % universal gas constant [J/(mol K)]

T_exhaust_K = T_exhaust_C + 273.15;

% Calculate only where all required values are valid
validSoot = isfinite(FSN) & ...
            isfinite(T_exhaust_K) & ...
            isfinite(mdot_exhaust_soot_g_s) & ...
            isfinite(P_kW(:)) & ...
            FSN >= 0 & ...
            T_exhaust_K > 0 & ...
            mdot_exhaust_soot_g_s > 0 & ...
            P_kW(:) > 0;

rho_exhaust_kg_m3 = NaN(nExp,1);
Vdot_exhaust_m3_s = NaN(nExp,1);
eBC_mg_m3 = NaN(nExp,1);
mdot_eBC_mg_s = NaN(nExp,1);

rho_exhaust_kg_m3(validSoot) = ...
    p_exhaust_abs_Pa * M_exhaust_kg_mol ./ ...
    (R_univ .* T_exhaust_K(validSoot));

Vdot_exhaust_m3_s(validSoot) = ...
    (mdot_exhaust_soot_g_s(validSoot) ./ 1000) ./ ...
    rho_exhaust_kg_m3(validSoot);

% Convert FSN to estimated equivalent black carbon concentration [mg/m^3]
eBC_mg_m3(validSoot) = ...
    (5.32 / 0.405) .* FSN(validSoot) .* ...
    exp(0.3062 .* FSN(validSoot));

% Estimated eBC mass flow [mg/s]
mdot_eBC_mg_s(validSoot) = ...
    eBC_mg_m3(validSoot) .* Vdot_exhaust_m3_s(validSoot);

% Exploratory CO2-equivalent emission rates [g CO2-eq/s]
% Literature-based GWP100 values for black carbon: central 900, range 100--1700
GWP100_low = 100;
GWP100_central = 900;
GWP100_high = 1700;

CO2eq_soot_low_g_s = mdot_eBC_mg_s ./ 1000 .* GWP100_low;
CO2eq_soot_central_g_s = mdot_eBC_mg_s ./ 1000 .* GWP100_central;
CO2eq_soot_high_g_s = mdot_eBC_mg_s ./ 1000 .* GWP100_high;

% Normalize by the indicated engine power already calculated in this script
IS_CO2eq_soot_low_g_kWh = ...
    CO2eq_soot_low_g_s .* 3600 ./ P_kW(:);

IS_CO2eq_soot_central_g_kWh = ...
    CO2eq_soot_central_g_s .* 3600 ./ P_kW(:);

IS_CO2eq_soot_high_g_kWh = ...
    CO2eq_soot_high_g_s .* 3600 ./ P_kW(:);


% NOx: lambda route from the loop above where lambda was measured.
% Where lambda is missing (NaN), a carbon balance: mol exhaust per kg fuel follows from the
% fuel carbon and the measured CO2 fraction. NOx counted as NO2 (46.0055 g/mol, minutes meeting 7).
NOx_method = repmat({'lambda'}, 7, 1);
noLambda   = isnan(lambda_measured);
NOx_g_per_kg_fuel = NOx_measured_ppm*1e-6 .* (wC_blend*1000/12.011) ./ (CO2_measured_vol_pct/100) * 46.0055;
mdot_NOx_mg_s(noLambda) = NOx_g_per_kg_fuel(noLambda) .* mdot_fuel_g_s(noLambda);   % (g/kg)(g/s) = mg/s
NOx_method(noLambda) = {'carbon balance (no lambda)'};
BSNOx = mdot_NOx_mg_s/1000 ./ P_kW * 3600;   % [g/kWh]

% Fuel flow check: drift = last quarter vs first quarter of the sdaq fuel flow.
% Above 15 % the fuel meter was not steady, so eta, BSFC and BSCO2 of that point are flagged.
drift_pct = NaN(7,1);
for k = 1:7
    mf = mflow_all{k};
    q  = floor(numel(mf)/4);
    drift_pct(k) = 100*(mean(mf(end-q+1:end)) - mean(mf(1:q))) / mean(mf);
end
fuelFlag = abs(drift_pct) > 15;

fprintf('\nOME12.5 KPIs (indicated)\n');
fprintf(' load SOI   IMEP   P[kW]  eta[%%]  BSFC  BSCO2  BSNOx  NOx method\n');
for k = 1:7
    flagText = '';
    if fuelFlag(k), flagText = sprintf('  <-- fuel flow drift %+.0f %%: eta/BSFC/BSCO2 not reliable', drift_pct(k)); end
    fprintf('%5.1f %3d  %5.2f  %5.2f  %5.1f  %5.0f  %5.0f  %5.1f  %s%s\n', Load_bar(k), SOI_deg(k), ...
        IMEP(k), P_kW(k), eta_pct(k), BSFC(k), BSCO2(k), BSNOx(k), NOx_method{k}, flagText);
end

KPI_table = table(Load_bar, SOI_deg, IMEP, P_kW, mdot_fuel_g_s, drift_pct, fuelFlag, eta_pct, BSFC, BSCO2, BSNOx, NOx_method, ...
    'VariableNames', {'Load_bar','SOI_deg','IMEP_bar','P_ind_kW','Fuel_g_s','Fuel_drift_pct','Fuel_flag', ...
    'Eta_ind_pct','BSFC_g_kWh','BSCO2_g_kWh','BSNOx_g_kWh','NOx_method'});
writetable(KPI_table, 'KPI_OME12.5.xlsx');

%% Emission overview table

Experiment = (1:7)';

% Differences in percentage points
CO2_difference_percentage_points = ...
    CO2_measured_vol_pct - CO2_theoretical_dry_vol_pct;

CO_difference_percentage_points = ...
    CO_measured_vol_pct - CO_theoretical_vol_pct;

O2_difference_percentage_points = ...
    O2_measured_vol_pct - O2_theoretical_dry_vol_pct;

% Convert mass flow vectors to column vectors
mdot_fuel_g_s = mdot_fuel_g_s(:);
mdot_air_g_s = mdot_air_g_s(:);
mdot_exhaust_g_s = mdot_exhaust_g_s(:);
mdot_NOx_mg_s = mdot_NOx_mg_s(:);

% Create emission overview table
EmissieTabel = table( ...
    Experiment, ...
    lambda_measured, ...
    CO2_theoretical_dry_vol_pct, ...
    CO2_measured_vol_pct, ...
    CO2_difference_percentage_points, ...
    CO_theoretical_vol_pct, ...
    CO_measured_vol_pct, ...
    CO_difference_percentage_points, ...
    O2_theoretical_dry_vol_pct, ...
    O2_measured_vol_pct, ...
    O2_difference_percentage_points, ...
    HC_measured_ppm, ...
    NOx_measured_ppm, ...
    mdot_fuel_g_s, ...
    mdot_air_g_s, ...
    mdot_exhaust_g_s, ...
    mdot_NOx_mg_s, ...
    'VariableNames', { ...
    'Experiment', ...
    'Lambda', ...
    'CO2_Theoretical_vol_pct', ...
    'CO2_Measured_vol_pct', ...
    'CO2_Difference_percentage_points', ...
    'CO_Theoretical_vol_pct', ...
    'CO_Measured_vol_pct', ...
    'CO_Difference_percentage_points', ...
    'O2_Theoretical_vol_pct', ...
    'O2_Measured_vol_pct', ...
    'O2_Difference_percentage_points', ...
    'HC_Measured_ppm', ...
    'NOx_Measured_ppm', ...
    'Fuel_Mass_Flow_g_s', ...
    'Air_Mass_Flow_g_s', ...
    'Exhaust_Mass_Flow_g_s', ...
    'NOx_Mass_Flow_mg_s'});

disp(EmissieTabel);

SootTable = table( ...
    (1:nExp)', FSN, T_exhaust_C, ...
    IS_CO2eq_soot_low_g_kWh, ...
    IS_CO2eq_soot_central_g_kWh, ...
    IS_CO2eq_soot_high_g_kWh, ...
    'VariableNames', { ...
    'Experiment', 'FSN', 'ExhaustTemp_C', ...
    'IS_CO2eqLow_g_kWh', ...
    'IS_CO2eqCentral_g_kWh', ...
    'IS_CO2eqHigh_g_kWh'});

disp(SootTable)
writetable(SootTable, 'Soot_Overview_OME12.5.xlsx');

%% EXPORT TABLE TO EXCEL

writetable(EmissieTabel, 'Emission_Overview_OME.xlsx');

%% Efficiency function
function eta = efficiency(m_fuel, QLHV, W) %Work in j and LHV in j/kg, m_fuel in kg
    
    Q_in = m_fuel*QLHV;
    
    eta = W/Q_in;   % efficiency [-]

end

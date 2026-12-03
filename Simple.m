%% Info
% Toerental: 1500 RPM
% SOA van 4.2º voor TDC
% Resolutie van 0.2º CA
% Data voor 69 cycles (maximale van de Smetec, de OGO gensets kunnen in principe “onbeperkt” aan)
% 
%% init
clear all; clc;close all;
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
rpm     = 1500;   % engine speed [rev/min], needed for fuel per cycle
%% Load NASA maybe you need it at some point?
% Global (for the Nasa database in case you wish to use it).
global Runiv
Runiv = 8.314;
[SpS,El]        = myload('Nasa\NasaThermalDatabase.mat',{'Diesel','O2','N2','CO2','H2O'});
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




%% Diesel 4.5 bar 14 

%load data for diesel 4.5 bar, 14
Diesel_4point5bar_14        = fullfile('Data','20261124_0000017_group41_diesel_4.5_14_fdaq.txt'); 
dataIn_diesel_4point5bar_14          = table2array(readtable(Diesel_4point5bar_14));
[Nrows_diesel_4point5bar_14,Ncols_diesel_4point5bar_14]   = size(dataIn_diesel_4point5bar_14);                    % Determine size of array
NdatapointsperCycle_diesel_4point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_4point5bar_14         = Nrows_diesel_4point5bar_14/NdatapointsperCycle_diesel_4point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_diesel_4point5bar_14              = reshape(dataIn_diesel_4point5bar_14(:,1),[],Ncycles_diesel_4point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_4point5bar_14               = reshape(dataIn_diesel_4point5bar_14(:,2),[],Ncycles_diesel_4point5bar_14)*bara;

% Average all cycles and peg the pressure to the intake pressure (sdaq column 4)
Ca_diesel_4point5bar_14_mean = Ca_diesel_4point5bar_14(:,1);
p_diesel_4point5bar_14_mean  = mean(p_diesel_4point5bar_14, 2);
slowData_diesel_4point5bar_14 = table2array(readtable(strrep(Diesel_4point5bar_14, '_fdaq', '_sdaq')));
p_intake_diesel_4point5bar_14 = mean(slowData_diesel_4point5bar_14(21:end, 4))*bara;          % skip the first 20 samples
pegWindow_diesel_4point5bar_14 = Ca_diesel_4point5bar_14_mean >= -185 & Ca_diesel_4point5bar_14_mean <= -175;
p_diesel_4point5bar_14_mean  = p_diesel_4point5bar_14_mean + (p_intake_diesel_4point5bar_14 - mean(p_diesel_4point5bar_14_mean(pegWindow_diesel_4point5bar_14)));

%To plot PV diagram
V_diesel_4point5bar_14 = CylinderVolume(Ca_diesel_4point5bar_14_mean,Cyl);

f3 = figure(3);
set(f3,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(3,1,1)
plot(V_diesel_4point5bar_14/dm^3,p_diesel_4point5bar_14_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(3,1,2)
loglog(V_diesel_4point5bar_14/dm^3,p_diesel_4point5bar_14_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})



%Work done 
W_diesel_4point5bar_14 = trapz(V_diesel_4point5bar_14,p_diesel_4point5bar_14_mean); %Work per cycle [J] (p in Pa, V in m^3)



%Load the slow data file 
Diesel_4point5bar_14_slow        = fullfile('Data','20261124_0000017_group41_diesel_4.5_14_sdaq.txt'); 
dataIn_diesel_4point5bar_14_slow          = table2array(readtable(Diesel_4point5bar_14_slow));
mflow_diesel_4point5bar_14               = dataIn_diesel_4point5bar_14_slow(:,1);
m_diesel_4point5bar_14 = mean(mflow_diesel_4point5bar_14(21:end))/1000/(rpm/120); %Fuel per cycle [kg] (flow in g/s, rpm/120 cycles per second)

eta_diesel_4point5bar_14 = efficiency(m_diesel_4point5bar_14, 42.5e6, W_diesel_4point5bar_14);




%% PV diagram Diesel 3.0 bar 14 


%load data for diesel 3.0 bar, 14
Diesel_3bar_14        = fullfile('Data','20261124_0000018_group41_diesel_3.0_14_fdaq.txt'); 
dataIn_diesel_3bar_14          = table2array(readtable(Diesel_3bar_14));
[Nrows_diesel_3bar_14,Ncols_diesel_3bar_14]   = size(dataIn_diesel_3bar_14);                    % Determine size of array
NdatapointsperCycle_diesel_3bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_3bar_14         = Nrows_diesel_3bar_14/NdatapointsperCycle_diesel_3bar_14;       % This must be an integer. If not checkwhat is going on
Ca_diesel_3bar_14              = reshape(dataIn_diesel_3bar_14(:,1),[],Ncycles_diesel_3bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_3bar_14               = reshape(dataIn_diesel_3bar_14(:,2),[],Ncycles_diesel_3bar_14)*bara;

% Average all cycles and peg the pressure to the intake pressure (sdaq column 4)
Ca_diesel_3bar_14_mean = Ca_diesel_3bar_14(:,1);
p_diesel_3bar_14_mean  = mean(p_diesel_3bar_14, 2);
slowData_diesel_3bar_14 = table2array(readtable(strrep(Diesel_3bar_14, '_fdaq', '_sdaq')));
p_intake_diesel_3bar_14 = mean(slowData_diesel_3bar_14(21:end, 4))*bara;          % skip the first 20 samples
pegWindow_diesel_3bar_14 = Ca_diesel_3bar_14_mean >= -185 & Ca_diesel_3bar_14_mean <= -175;
p_diesel_3bar_14_mean  = p_diesel_3bar_14_mean + (p_intake_diesel_3bar_14 - mean(p_diesel_3bar_14_mean(pegWindow_diesel_3bar_14)));

%To plot PV diagram
V_diesel_3bar_14 = CylinderVolume(Ca_diesel_3bar_14_mean,Cyl);
f4 = figure(4);
set(f4,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(4,1,1)
plot(V_diesel_3bar_14/dm^3,p_diesel_3bar_14_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(4,1,2)
loglog(V_diesel_3bar_14/dm^3,p_diesel_3bar_14_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})

%Work done 
W_diesel_3bar_14 = trapz(V_diesel_3bar_14,p_diesel_3bar_14_mean); %Work per cycle [J] (p in Pa, V in m^3)



%Load the slow data file 
Diesel_3bar_14_slow        = fullfile('Data','20261124_0000018_group41_diesel_3.0_14_sdaq.txt'); 
dataIn_diesel_3bar_14_slow          = table2array(readtable(Diesel_3bar_14_slow));
mflow_diesel_3bar_14               = dataIn_diesel_3bar_14_slow(:,1);
m_diesel_3bar_14 = mean(mflow_diesel_3bar_14(21:end))/1000/(rpm/120); %Fuel per cycle [kg] (flow in g/s, rpm/120 cycles per second)

eta_diesel_3bar_14 = efficiency(m_diesel_3bar_14, 42.5e6, W_diesel_3bar_14);



%% PV diagram Diesel 3.0 bar 16 


%load data for diesel 3.0 bar, 16
Diesel_3bar_16        = fullfile('Data','20261124_0000019_group41_diesel_3.0_16_fdaq.txt'); 
dataIn_diesel_3bar_16          = table2array(readtable(Diesel_3bar_16));
[Nrows_diesel_3bar_16,Ncols_diesel_3bar_16]   = size(dataIn_diesel_3bar_16);                    % Determine size of array
NdatapointsperCycle_diesel_3bar_16 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_3bar_16         = Nrows_diesel_3bar_16/NdatapointsperCycle_diesel_3bar_16;       % This must be an integer. If not checkwhat is going on
Ca_diesel_3bar_16              = reshape(dataIn_diesel_3bar_16(:,1),[],Ncycles_diesel_3bar_16); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_3bar_16               = reshape(dataIn_diesel_3bar_16(:,2),[],Ncycles_diesel_3bar_16)*bara;

% Average all cycles and peg the pressure to the intake pressure (sdaq column 4)
Ca_diesel_3bar_16_mean = Ca_diesel_3bar_16(:,1);
p_diesel_3bar_16_mean  = mean(p_diesel_3bar_16, 2);
slowData_diesel_3bar_16 = table2array(readtable(strrep(Diesel_3bar_16, '_fdaq', '_sdaq')));
p_intake_diesel_3bar_16 = mean(slowData_diesel_3bar_16(21:end, 4))*bara;          % skip the first 20 samples
pegWindow_diesel_3bar_16 = Ca_diesel_3bar_16_mean >= -185 & Ca_diesel_3bar_16_mean <= -175;
p_diesel_3bar_16_mean  = p_diesel_3bar_16_mean + (p_intake_diesel_3bar_16 - mean(p_diesel_3bar_16_mean(pegWindow_diesel_3bar_16)));

%To plot PV diagram
V_diesel_3bar_16 = CylinderVolume(Ca_diesel_3bar_16_mean,Cyl);
f5 = figure(5);
set(f5,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(5,1,1)
plot(V_diesel_3bar_16/dm^3,p_diesel_3bar_16_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(5,1,2)
loglog(V_diesel_3bar_16/dm^3,p_diesel_3bar_16_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_diesel_3bar_16 = trapz(V_diesel_3bar_16,p_diesel_3bar_16_mean); %Work per cycle [J] (p in Pa, V in m^3)



%Load the slow data file 
Diesel_3bar_16_slow        = fullfile('Data','20261124_0000019_group41_diesel_3.0_16_sdaq.txt'); 
dataIn_diesel_3bar_16_slow          = table2array(readtable(Diesel_3bar_16_slow));
mflow_diesel_3bar_16               = dataIn_diesel_3bar_16_slow(:,1);
m_diesel_3bar_16 = mean(mflow_diesel_3bar_16(21:end))/1000/(rpm/120); %Fuel per cycle [kg] (flow in g/s, rpm/120 cycles per second)

eta_diesel_3bar_16 = efficiency(m_diesel_3bar_16, 42.5e6, W_diesel_3bar_16);



%% PV diagram Diesel 3.0 bar 18 


%load data for diesel 3.0 bar, 18
Diesel_3bar_18        = fullfile('Data','20261124_0000020_group41_diesel_3.0_18_fdaq.txt'); 
dataIn_diesel_3bar_18          = table2array(readtable(Diesel_3bar_18));
[Nrows_diesel_3bar_18,Ncols_diesel_3bar_18]   = size(dataIn_diesel_3bar_18);                    % Determine size of array
NdatapointsperCycle_diesel_3bar_18 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_3bar_18         = Nrows_diesel_3bar_18/NdatapointsperCycle_diesel_3bar_18;       % This must be an integer. If not checkwhat is going on
Ca_diesel_3bar_18              = reshape(dataIn_diesel_3bar_18(:,1),[],Ncycles_diesel_3bar_18); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_3bar_18               = reshape(dataIn_diesel_3bar_18(:,2),[],Ncycles_diesel_3bar_18)*bara;

% Average all cycles and peg the pressure to the intake pressure (sdaq column 4)
Ca_diesel_3bar_18_mean = Ca_diesel_3bar_18(:,1);
p_diesel_3bar_18_mean  = mean(p_diesel_3bar_18, 2);
slowData_diesel_3bar_18 = table2array(readtable(strrep(Diesel_3bar_18, '_fdaq', '_sdaq')));
p_intake_diesel_3bar_18 = mean(slowData_diesel_3bar_18(21:end, 4))*bara;          % skip the first 20 samples
pegWindow_diesel_3bar_18 = Ca_diesel_3bar_18_mean >= -185 & Ca_diesel_3bar_18_mean <= -175;
p_diesel_3bar_18_mean  = p_diesel_3bar_18_mean + (p_intake_diesel_3bar_18 - mean(p_diesel_3bar_18_mean(pegWindow_diesel_3bar_18)));

%To plot PV diagram
V_diesel_3bar_18 = CylinderVolume(Ca_diesel_3bar_18_mean,Cyl);
f6 = figure(6);
set(f6,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(6,1,1)
plot(V_diesel_3bar_18/dm^3,p_diesel_3bar_18_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(6,1,2)
loglog(V_diesel_3bar_18/dm^3,p_diesel_3bar_18_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_diesel_3bar_18 = trapz(V_diesel_3bar_18,p_diesel_3bar_18_mean); %Work per cycle [J] (p in Pa, V in m^3)



%Load the slow data file 
Diesel_3bar_18_slow        = fullfile('Data','20261124_0000020_group41_diesel_3.0_18_sdaq.txt'); 
dataIn_diesel_3bar_18_slow          = table2array(readtable(Diesel_3bar_18_slow));
mflow_diesel_3bar_18               = dataIn_diesel_3bar_18_slow(:,1);
m_diesel_3bar_18 = mean(mflow_diesel_3bar_18(21:end))/1000/(rpm/120); %Fuel per cycle [kg] (flow in g/s, rpm/120 cycles per second)

eta_diesel_3bar_18 = efficiency(m_diesel_3bar_18, 42.5e6, W_diesel_3bar_18);



%% PV diagram Diesel 1.5 bar 14 


%load data for diesel 1.5 bar, 14
Diesel_1point5bar_14        = fullfile('Data','20261124_0000021_group41_diesel_1.5_14_fdaq.txt'); 
dataIn_diesel_1point5bar_14          = table2array(readtable(Diesel_1point5bar_14));
[Nrows_diesel_1point5bar_14,Ncols_diesel_1point5bar_14]   = size(dataIn_diesel_1point5bar_14);                    % Determine size of array
NdatapointsperCycle_diesel_1point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_1point5bar_14         = Nrows_diesel_1point5bar_14/NdatapointsperCycle_diesel_1point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_diesel_1point5bar_14              = reshape(dataIn_diesel_1point5bar_14(:,1),[],Ncycles_diesel_1point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_1point5bar_14               = reshape(dataIn_diesel_1point5bar_14(:,2),[],Ncycles_diesel_1point5bar_14)*bara;

% Average all cycles and peg the pressure to the intake pressure (sdaq column 4)
Ca_diesel_1point5bar_14_mean = Ca_diesel_1point5bar_14(:,1);
p_diesel_1point5bar_14_mean  = mean(p_diesel_1point5bar_14, 2);
slowData_diesel_1point5bar_14 = table2array(readtable(strrep(Diesel_1point5bar_14, '_fdaq', '_sdaq')));
p_intake_diesel_1point5bar_14 = mean(slowData_diesel_1point5bar_14(21:end, 4))*bara;          % skip the first 20 samples
pegWindow_diesel_1point5bar_14 = Ca_diesel_1point5bar_14_mean >= -185 & Ca_diesel_1point5bar_14_mean <= -175;
p_diesel_1point5bar_14_mean  = p_diesel_1point5bar_14_mean + (p_intake_diesel_1point5bar_14 - mean(p_diesel_1point5bar_14_mean(pegWindow_diesel_1point5bar_14)));

%To plot PV diagram
V_diesel_1point5bar_14 = CylinderVolume(Ca_diesel_1point5bar_14_mean,Cyl);
f7 = figure(7);
set(f7,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(7,1,1)
plot(V_diesel_1point5bar_14/dm^3,p_diesel_1point5bar_14_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(7,1,2)
loglog(V_diesel_1point5bar_14/dm^3,p_diesel_1point5bar_14_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_diesel_1point5bar_14 = trapz(V_diesel_1point5bar_14,p_diesel_1point5bar_14_mean); %Work per cycle [J] (p in Pa, V in m^3)



%Load the slow data file 
Diesel_1point5bar_14_slow        = fullfile('Data','20261124_0000021_group41_diesel_1.5_14_sdaq.txt'); 
dataIn_diesel_1point5bar_14_slow          = table2array(readtable(Diesel_1point5bar_14_slow));
mflow_diesel_1point5bar_14               = dataIn_diesel_1point5bar_14_slow(:,1);
m_diesel_1point5bar_14 = mean(mflow_diesel_1point5bar_14(21:end))/1000/(rpm/120); %Fuel per cycle [kg] (flow in g/s, rpm/120 cycles per second)

eta_diesel_1point5bar_14 = efficiency(m_diesel_1point5bar_14, 42.5e6, W_diesel_1point5bar_14);



%% PV diagram Diesel 1.5 bar 17 


%load data for diesel 1.5 bar, 17
Diesel_1point5bar_17        = fullfile('Data','20261124_0000022_group41_diesel_1.5_17_fdaq.txt'); 
dataIn_diesel_1point5bar_17          = table2array(readtable(Diesel_1point5bar_17));
[Nrows_diesel_1point5bar_17,Ncols_diesel_1point5bar_17]   = size(dataIn_diesel_1point5bar_17);                    % Determine size of array
NdatapointsperCycle_diesel_1point5bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_1point5bar_17         = Nrows_diesel_1point5bar_17/NdatapointsperCycle_diesel_1point5bar_17;       % This must be an integer. If not checkwhat is going on
Ca_diesel_1point5bar_17              = reshape(dataIn_diesel_1point5bar_17(:,1),[],Ncycles_diesel_1point5bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_1point5bar_17               = reshape(dataIn_diesel_1point5bar_17(:,2),[],Ncycles_diesel_1point5bar_17)*bara;

% Average all cycles and peg the pressure to the intake pressure (sdaq column 4)
Ca_diesel_1point5bar_17_mean = Ca_diesel_1point5bar_17(:,1);
p_diesel_1point5bar_17_mean  = mean(p_diesel_1point5bar_17, 2);
slowData_diesel_1point5bar_17 = table2array(readtable(strrep(Diesel_1point5bar_17, '_fdaq', '_sdaq')));
p_intake_diesel_1point5bar_17 = mean(slowData_diesel_1point5bar_17(21:end, 4))*bara;          % skip the first 20 samples
pegWindow_diesel_1point5bar_17 = Ca_diesel_1point5bar_17_mean >= -185 & Ca_diesel_1point5bar_17_mean <= -175;
p_diesel_1point5bar_17_mean  = p_diesel_1point5bar_17_mean + (p_intake_diesel_1point5bar_17 - mean(p_diesel_1point5bar_17_mean(pegWindow_diesel_1point5bar_17)));

%To plot PV diagram
V_diesel_1point5bar_17 = CylinderVolume(Ca_diesel_1point5bar_17_mean,Cyl);
f8 = figure(8);
set(f8,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(8,1,1)
plot(V_diesel_1point5bar_17/dm^3,p_diesel_1point5bar_17_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(8,1,2)
loglog(V_diesel_1point5bar_17/dm^3,p_diesel_1point5bar_17_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_diesel_1point5bar_17 = trapz(V_diesel_1point5bar_17,p_diesel_1point5bar_17_mean); %Work per cycle [J] (p in Pa, V in m^3)



%Load the slow data file 
Diesel_1point5bar_17_slow        = fullfile('Data','20261124_0000022_group41_diesel_1.5_17_sdaq.txt'); 
dataIn_diesel_1point5bar_17_slow          = table2array(readtable(Diesel_1point5bar_17_slow));
mflow_diesel_1point5bar_17               = dataIn_diesel_1point5bar_17_slow(:,1);
m_diesel_1point5bar_17 = mean(mflow_diesel_1point5bar_17(21:end))/1000/(rpm/120); %Fuel per cycle [kg] (flow in g/s, rpm/120 cycles per second)

eta_diesel_1point5bar_17 = efficiency(m_diesel_1point5bar_17, 42.5e6, W_diesel_1point5bar_17);



%% PV diagram Diesel 1.5 bar 19


%load data for diesel 1.5 bar, 19
Diesel_1point5bar_19        = fullfile('Data','20261124_0000023_group41_diesel_1.5_19_fdaq.txt'); 
dataIn_diesel_1point5bar_19          = table2array(readtable(Diesel_1point5bar_19));
[Nrows_diesel_1point5bar_19,Ncols_diesel_1point5bar_19]   = size(dataIn_diesel_1point5bar_19);                    % Determine size of array
NdatapointsperCycle_diesel_1point5bar_19 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_1point5bar_19         = Nrows_diesel_1point5bar_19/NdatapointsperCycle_diesel_1point5bar_19;       % This must be an integer. If not checkwhat is going on
Ca_diesel_1point5bar_19              = reshape(dataIn_diesel_1point5bar_19(:,1),[],Ncycles_diesel_1point5bar_19); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_1point5bar_19               = reshape(dataIn_diesel_1point5bar_19(:,2),[],Ncycles_diesel_1point5bar_19)*bara;

% Average all cycles and peg the pressure to the intake pressure (sdaq column 4)
Ca_diesel_1point5bar_19_mean = Ca_diesel_1point5bar_19(:,1);
p_diesel_1point5bar_19_mean  = mean(p_diesel_1point5bar_19, 2);
slowData_diesel_1point5bar_19 = table2array(readtable(strrep(Diesel_1point5bar_19, '_fdaq', '_sdaq')));
p_intake_diesel_1point5bar_19 = mean(slowData_diesel_1point5bar_19(21:end, 4))*bara;          % skip the first 20 samples
pegWindow_diesel_1point5bar_19 = Ca_diesel_1point5bar_19_mean >= -185 & Ca_diesel_1point5bar_19_mean <= -175;
p_diesel_1point5bar_19_mean  = p_diesel_1point5bar_19_mean + (p_intake_diesel_1point5bar_19 - mean(p_diesel_1point5bar_19_mean(pegWindow_diesel_1point5bar_19)));

%To plot PV diagram
V_diesel_1point5bar_19 = CylinderVolume(Ca_diesel_1point5bar_19_mean,Cyl);
f9 = figure(9);
set(f9,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(9,1,1)
plot(V_diesel_1point5bar_19/dm^3,p_diesel_1point5bar_19_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(9,1,2)
loglog(V_diesel_1point5bar_19/dm^3,p_diesel_1point5bar_19_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_diesel_1point5bar_19 = trapz(V_diesel_1point5bar_19,p_diesel_1point5bar_19_mean); %Work per cycle [J] (p in Pa, V in m^3)



%Load the slow data file 
Diesel_1point5bar_19_slow        = fullfile('Data','20261124_0000023_group41_diesel_1.5_19_sdaq.txt'); 
dataIn_diesel_1point5bar_19_slow          = table2array(readtable(Diesel_1point5bar_19_slow));
mflow_diesel_1point5bar_19               = dataIn_diesel_1point5bar_19_slow(:,1);
m_diesel_1point5bar_19 = mean(mflow_diesel_1point5bar_19(21:end))/1000/(rpm/120); %Fuel per cycle [kg] (flow in g/s, rpm/120 cycles per second)

eta_diesel_1point5bar_19 = efficiency(m_diesel_1point5bar_19, 42.5e6, W_diesel_1point5bar_19);




%% PV diagram Diesel 1.5 bar 21 

%load data for diesel 1.5 bar, 21
Diesel_1point5bar_21        = fullfile('Data','20261124_0000024_group41_diesel_1.5_21_fdaq.txt'); 
dataIn_diesel_1point5bar_21          = table2array(readtable(Diesel_1point5bar_21));
[Nrows_diesel_1point5bar_21,Ncols_diesel_1point5bar_21]   = size(dataIn_diesel_1point5bar_21);                    % Determine size of array
NdatapointsperCycle_diesel_1point5bar_21 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_1point5bar_21         = Nrows_diesel_1point5bar_21/NdatapointsperCycle_diesel_1point5bar_21;       % This must be an integer. If not checkwhat is going on
Ca_diesel_1point5bar_21              = reshape(dataIn_diesel_1point5bar_21(:,1),[],Ncycles_diesel_1point5bar_21); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_1point5bar_21               = reshape(dataIn_diesel_1point5bar_21(:,2),[],Ncycles_diesel_1point5bar_21)*bara;

% Average all cycles and peg the pressure to the intake pressure (sdaq column 4)
Ca_diesel_1point5bar_21_mean = Ca_diesel_1point5bar_21(:,1);
p_diesel_1point5bar_21_mean  = mean(p_diesel_1point5bar_21, 2);
slowData_diesel_1point5bar_21 = table2array(readtable(strrep(Diesel_1point5bar_21, '_fdaq', '_sdaq')));
p_intake_diesel_1point5bar_21 = mean(slowData_diesel_1point5bar_21(21:end, 4))*bara;          % skip the first 20 samples
pegWindow_diesel_1point5bar_21 = Ca_diesel_1point5bar_21_mean >= -185 & Ca_diesel_1point5bar_21_mean <= -175;
p_diesel_1point5bar_21_mean  = p_diesel_1point5bar_21_mean + (p_intake_diesel_1point5bar_21 - mean(p_diesel_1point5bar_21_mean(pegWindow_diesel_1point5bar_21)));

%To plot PV diagram
V_diesel_1point5bar_21 = CylinderVolume(Ca_diesel_1point5bar_21_mean,Cyl);
f10 = figure(10);
set(f10,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(10,1,1)
plot(V_diesel_1point5bar_21/dm^3,p_diesel_1point5bar_21_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(10,1,2)
loglog(V_diesel_1point5bar_21/dm^3,p_diesel_1point5bar_21_mean/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_diesel_1point5bar_21 = trapz(V_diesel_1point5bar_21,p_diesel_1point5bar_21_mean); %Work per cycle [J] (p in Pa, V in m^3)



%Load the slow data file 
Diesel_1point5bar_21_slow        = fullfile('Data','20261124_0000024_group41_diesel_1.5_21_sdaq.txt'); 
dataIn_diesel_1point5bar_21_slow          = table2array(readtable(Diesel_1point5bar_21_slow));
mflow_diesel_1point5bar_21               = dataIn_diesel_1point5bar_21_slow(:,1);
m_diesel_1point5bar_21 = mean(mflow_diesel_1point5bar_21(21:end))/1000/(rpm/120); %Fuel per cycle [kg] (flow in g/s, rpm/120 cycles per second)

eta_diesel_1point5bar_21 = efficiency(m_diesel_1point5bar_21, 42.5e6, W_diesel_1point5bar_21);


%% Outputs


fprintf("Work done: \n");
fprintf("4.5 bar, 14 CA: " + W_diesel_4point5bar_14 + "\n");
fprintf("3.0 bar, 14 CA: " + W_diesel_3bar_14 + "\n");
fprintf("3.0 bar, 16 CA: " + W_diesel_3bar_16 + "\n");
fprintf("3.0 bar, 18 CA: " + W_diesel_3bar_18 + "\n");
fprintf("1.5 bar, 14 CA: " + W_diesel_1point5bar_14 + "\n");
fprintf("1.5 bar, 17 CA: " + W_diesel_1point5bar_17 + "\n");
fprintf("1.5 bar, 19 CA: " + W_diesel_1point5bar_19 + "\n");
fprintf("1.5 bar, 21 CA: " + W_diesel_1point5bar_21 + "\n");

fprintf("Efficiencies: \n");
fprintf("4.5 bar, 14 CA: " + eta_diesel_4point5bar_14 + "\n");
fprintf("3.0 bar, 14 CA: " + eta_diesel_3bar_14 + "\n");
fprintf("3.0 bar, 16 CA: " + eta_diesel_3bar_16 + "\n");
fprintf("3.0 bar, 18 CA: " + eta_diesel_3bar_18 + "\n");
fprintf("1.5 bar, 14 CA: " + eta_diesel_1point5bar_14 + "\n");
fprintf("1.5 bar, 17 CA: " + eta_diesel_1point5bar_17 + "\n");
fprintf("1.5 bar, 19 CA: " + eta_diesel_1point5bar_19 + "\n");
fprintf("1.5 bar, 21 CA: " + eta_diesel_1point5bar_21 + "\n");







%% Crankshaft angle diagrams

%4.5 bar, 14

figure;
plot(Ca_diesel_4point5bar_14_mean,p_diesel_4point5bar_14_mean/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 4.5 bar 14');


%3.0 bar, 14

figure;
plot(Ca_diesel_3bar_14_mean,p_diesel_3bar_14_mean/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3 bar 14');

%3.0 bar, 16

figure;
plot(Ca_diesel_3bar_16_mean,p_diesel_3bar_16_mean/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3 bar 16');


%3.0 bar, 18

figure;
plot(Ca_diesel_3bar_18_mean,p_diesel_3bar_18_mean/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3 bar 18');


%1.5 bar, 14

figure;
plot(Ca_diesel_1point5bar_14_mean,p_diesel_1point5bar_14_mean/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 14');


%1.5 bar, 17

figure;
plot(Ca_diesel_1point5bar_17_mean,p_diesel_1point5bar_17_mean/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 17');

%1.5 bar, 19

figure;
plot(Ca_diesel_1point5bar_19_mean,p_diesel_1point5bar_19_mean/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 19');

%1.5 bar, 21

figure;
plot(Ca_diesel_1point5bar_21_mean,p_diesel_1point5bar_21_mean/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 21');

%% Efficiency function
function eta = efficiency(m_fuel, QLHV, W) %Work in J, and LHV in J/kg, m_fuel in kg
    
    Q_in = m_fuel*QLHV;
    
    eta=abs(W/Q_in); %efficiency

end 


%% Info
% Toerental: 1500 RPM
% SOA van 4.2º voor TDC
% Resolutie van 0.2º CA
% Data voor 69 cycles (maximale van de Smetec, de OGO gensets kunnen in principe "onbeperkt" aan)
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




%% V-power 4.5 bar 14 

iselect=200;

%load data for V-power 4.5 bar, 14
V_power_4point5bar_14        = fullfile('Data','20261211_0000006_V-Power_1500RPM_14A_4.5P_fdaq.txt'); 
dataIn_V_power_4point5bar_14          = table2array(readtable(V_power_4point5bar_14));
[Nrows_V_power_4point5bar_14,Ncols_V_power_4point5bar_14]   = size(dataIn_V_power_4point5bar_14);                    % Determine size of array
NdatapointsperCycle_V_power_4point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_V_power_4point5bar_14         = Nrows_V_power_4point5bar_14/NdatapointsperCycle_V_power_4point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_V_power_4point5bar_14              = reshape(dataIn_V_power_4point5bar_14(:,1),[],Ncycles_V_power_4point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_V_power_4point5bar_14               = reshape(dataIn_V_power_4point5bar_14(:,2),[],Ncycles_V_power_4point5bar_14)*bara;


%To plot PV diagram
V_V_power_4point5bar_14 = CylinderVolume(Ca_V_power_4point5bar_14(:,iselect),Cyl);

Ca_plot = Ca_V_power_4point5bar_14(:,iselect);   %I believe all Ca plots are the same size so this can be generalised from 1 of the files

p_plot_4point5bar_14 = p_V_power_4point5bar_14(:,iselect)/bara;

V_plot_4point5bar_14 = V_V_power_4point5bar_14/dm^3;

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

W_V_power_4point5bar_14 = mean(trapz(V_V_power_4point5bar_14,p_V_power_4point5bar_14(:,iselect)));  %trapz function is integrating area under graph, *100 for joules and *2 for 720 degrees, *200 for 200 cycles


%Load the slow data file 
V_power_4point5bar_14_slow        = fullfile('Data','20261211_0000006_V-Power_1500RPM_14A_4.5P_sdaq.txt'); 
dataIn_V_power_4point5bar_14_slow          = table2array(readtable(V_power_4point5bar_14_slow));
mflow_V_power_4point5bar_14               = dataIn_V_power_4point5bar_14_slow(:,1);
m_V_power_4point5bar_14 = mean(mflow_V_power_4point5bar_14)/1000*120/1500;

eta_V_power_4point5bar_14 = efficiency(m_V_power_4point5bar_14, 42.5e6, W_V_power_4point5bar_14);




%% PV diagram V-power 3.0 bar 14 


%load data for V-power 3.0 bar, 14
V_power_3bar_14        = fullfile('Data','20261211_0000004_V-Power_1500RPM_14A_3.0P_fdaq.txt'); 
dataIn_V_power_3bar_14          = table2array(readtable(V_power_3bar_14));
[Nrows_V_power_3bar_14,Ncols_V_power_3bar_14]   = size(dataIn_V_power_3bar_14);                    % Determine size of array
NdatapointsperCycle_V_power_3bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_V_power_3bar_14         = Nrows_V_power_3bar_14/NdatapointsperCycle_V_power_3bar_14;       % This must be an integer. If not checkwhat is going on
Ca_V_power_3bar_14              = reshape(dataIn_V_power_3bar_14(:,1),[],Ncycles_V_power_3bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_V_power_3bar_14               = reshape(dataIn_V_power_3bar_14(:,2),[],Ncycles_V_power_3bar_14)*bara;

%To plot PV diagram
V_V_power_3bar_14 = CylinderVolume(Ca_V_power_3bar_14(:,iselect),Cyl);

p_plot_3bar_14 = p_V_power_3bar_14(:,iselect)/bara;

V_plot_3bar_14 = V_V_power_3bar_14/dm^3;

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
W_V_power_3bar_14 = mean(trapz(V_V_power_3bar_14,p_V_power_3bar_14(:,iselect))); %Basically integration, units in J



%Load the slow data file 
V_power_3bar_14_slow        = fullfile('Data','20261211_0000004_V-Power_1500RPM_14A_3.0P_sdaq.txt'); 
dataIn_V_power_3bar_14_slow          = table2array(readtable(V_power_3bar_14_slow));
mflow_V_power_3bar_14               = dataIn_V_power_3bar_14_slow(:,1);
m_V_power_3bar_14 = mean(mflow_V_power_3bar_14)/1000*120/1500;

eta_V_power_3bar_14 = efficiency(m_V_power_3bar_14, 42.5e6, W_V_power_3bar_14);



%% PV diagram V-power 3.0 bar 17 


%load data for V-power 3.0 bar, 17
V_power_3bar_17        = fullfile('Data','20261211_0000005_V-Power_1500RPM_17A_3.0P_fdaq.txt'); 
dataIn_V_power_3bar_17          = table2array(readtable(V_power_3bar_17));
[Nrows_V_power_3bar_17,Ncols_V_power_3bar_17]   = size(dataIn_V_power_3bar_17);                    % Determine size of array
NdatapointsperCycle_V_power_3bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_V_power_3bar_17         = Nrows_V_power_3bar_17/NdatapointsperCycle_V_power_3bar_17;       % This must be an integer. If not checkwhat is going on
Ca_V_power_3bar_17              = reshape(dataIn_V_power_3bar_17(:,1),[],Ncycles_V_power_3bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_V_power_3bar_17               = reshape(dataIn_V_power_3bar_17(:,2),[],Ncycles_V_power_3bar_17)*bara; %Pascals

%To plot PV diagram
V_V_power_3bar_17 = CylinderVolume(Ca_V_power_3bar_17(:,iselect),Cyl);

p_plot_3bar_16 = p_V_power_3bar_17(:,iselect)/bara;

V_plot_3bar_16 = V_V_power_3bar_17/dm^3;


f5 = figure(5);
set(f5,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(5,1,1)
plot(V_plot_3bar_16(idx),p_plot_3bar_16(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(5,1,2)
loglog(V_plot_3bar_16(idx),p_plot_3bar_16(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_V_power_3bar_17 = mean(trapz(V_V_power_3bar_17,p_V_power_3bar_17(:,iselect))); %Basically integration, in Joules units I think


%Load the slow data file 
V_power_3bar_17_slow        = fullfile('Data','20261211_0000005_V-Power_1500RPM_17A_3.0P_sdaq.txt'); 
dataIn_V_power_3bar_17_slow          = table2array(readtable(V_power_3bar_17_slow));
mflow_V_power_3bar_17               = dataIn_V_power_3bar_17_slow(:,1);
m_V_power_3bar_17 = mean(mflow_V_power_3bar_17)/1000*120/1500;

eta_V_power_3bar_17 = efficiency(m_V_power_3bar_17, 42.5e6, W_V_power_3bar_17);



%% PV diagram V-power 3.0 bar 18 


%load data for V-power 3.0 bar, 18
V_power_3bar_18        = fullfile('Data','20261211_0000007_V-Power_1500RPM_18A_3.0P_fdaq.txt'); 
dataIn_V_power_3bar_18          = table2array(readtable(V_power_3bar_18));
[Nrows_V_power_3bar_18,Ncols_V_power_3bar_18]   = size(dataIn_V_power_3bar_18);                    % Determine size of array
NdatapointsperCycle_V_power_3bar_18 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_V_power_3bar_18         = Nrows_V_power_3bar_18/NdatapointsperCycle_V_power_3bar_18;       % This must be an integer. If not checkwhat is going on
Ca_V_power_3bar_18              = reshape(dataIn_V_power_3bar_18(:,1),[],Ncycles_V_power_3bar_18); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_V_power_3bar_18               = reshape(dataIn_V_power_3bar_18(:,2),[],Ncycles_V_power_3bar_18)*bara;

%To plot PV diagram
V_V_power_3bar_18 = CylinderVolume(Ca_V_power_3bar_18(:,iselect),Cyl);


p_plot_3bar_18 = p_V_power_3bar_18(:,iselect)/bara;

V_plot_3bar_18 = V_V_power_3bar_18/dm^3;


f6 = figure(6);
set(f6,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(6,1,1)
plot(V_plot_3bar_18(idx),p_plot_3bar_18(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(6,1,2)
loglog(V_plot_3bar_18(idx),p_plot_3bar_18(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_V_power_3bar_18 = mean(trapz(V_V_power_3bar_18,p_V_power_3bar_18(:,iselect))); %Basically integration, in Joules units I think



%Load the slow data file 
V_power_3bar_18_slow        = fullfile('Data','20261211_0000007_V-Power_1500RPM_18A_3.0P_sdaq.txt'); 
dataIn_V_power_3bar_18_slow          = table2array(readtable(V_power_3bar_18_slow));
mflow_V_power_3bar_18               = dataIn_V_power_3bar_18_slow(:,1);
m_V_power_3bar_18 = mean(mflow_V_power_3bar_18)/1000*120/1500;

eta_V_power_3bar_18 = efficiency(m_V_power_3bar_18, 42.5e6, W_V_power_3bar_18);



%% PV diagram V-power 1.5 bar 14 


%load data for V-power 1.5 bar, 14
V_power_1point5bar_14        = fullfile('Data','20261211_0000000_V-Power_1500RPM_14A_1.5P_fdaq.txt'); 
dataIn_V_power_1point5bar_14          = table2array(readtable(V_power_1point5bar_14));
[Nrows_V_power_1point5bar_14,Ncols_V_power_1point5bar_14]   = size(dataIn_V_power_1point5bar_14);                    % Determine size of array
NdatapointsperCycle_V_power_1point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_V_power_1point5bar_14         = Nrows_V_power_1point5bar_14/NdatapointsperCycle_V_power_1point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_V_power_1point5bar_14              = reshape(dataIn_V_power_1point5bar_14(:,1),[],Ncycles_V_power_1point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_V_power_1point5bar_14               = reshape(dataIn_V_power_1point5bar_14(:,2),[],Ncycles_V_power_1point5bar_14)*bara;

%To plot PV diagram
V_V_power_1point5bar_14 = CylinderVolume(Ca_V_power_1point5bar_14(:,iselect),Cyl);

p_plot_1point5bar_14 = p_V_power_1point5bar_14(:,iselect)/bara;

V_plot_1point5bar_14 = V_V_power_1point5bar_14/dm^3;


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
W_V_power_1point5bar_14 = mean(trapz(V_V_power_1point5bar_14,p_V_power_1point5bar_14(:,iselect))); %Basically integration, in Joules units I think



%Load the slow data file 
V_power_1point5bar_14_slow        = fullfile('Data','20261211_0000000_V-Power_1500RPM_14A_1.5P_sdaq.txt'); 
dataIn_V_power_1point5bar_14_slow          = table2array(readtable(V_power_1point5bar_14_slow));
mflow_V_power_1point5bar_14               = dataIn_V_power_1point5bar_14_slow(:,1);
m_V_power_1point5bar_14 = mean(mflow_V_power_1point5bar_14)/1000*120/1500;

eta_V_power_1point5bar_14 = efficiency(m_V_power_1point5bar_14, 42.5e6, W_V_power_1point5bar_14);



%% PV diagram V-power 1.5 bar 17 


%load data for V-power 1.5 bar, 17
V_power_1point5bar_17        = fullfile('Data','20261211_0000001_V-Power_1500RPM_17A_1.5P_fdaq.txt'); 
dataIn_V_power_1point5bar_17          = table2array(readtable(V_power_1point5bar_17));
[Nrows_V_power_1point5bar_17,Ncols_V_power_1point5bar_17]   = size(dataIn_V_power_1point5bar_17);                    % Determine size of array
NdatapointsperCycle_V_power_1point5bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_V_power_1point5bar_17         = Nrows_V_power_1point5bar_17/NdatapointsperCycle_V_power_1point5bar_17;       % This must be an integer. If not checkwhat is going on
Ca_V_power_1point5bar_17              = reshape(dataIn_V_power_1point5bar_17(:,1),[],Ncycles_V_power_1point5bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_V_power_1point5bar_17               = reshape(dataIn_V_power_1point5bar_17(:,2),[],Ncycles_V_power_1point5bar_17)*bara;

%To plot PV diagram
V_V_power_1point5bar_17 = CylinderVolume(Ca_V_power_1point5bar_17(:,iselect),Cyl);

p_plot_1point5bar_17 = p_V_power_1point5bar_17(:,iselect)/bara;

V_plot_1point5bar_17 = V_V_power_1point5bar_17/dm^3;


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
W_V_power_1point5bar_17 = mean(trapz(V_V_power_1point5bar_17,p_V_power_1point5bar_17(:,iselect))); %Basically integration, in Joules units I think



%Load the slow data file 
V_power_1point5bar_17_slow        = fullfile('Data','20261211_0000001_V-Power_1500RPM_17A_1.5P_sdaq.txt'); 
dataIn_V_power_1point5bar_17_slow          = table2array(readtable(V_power_1point5bar_17_slow));
mflow_V_power_1point5bar_17               = dataIn_V_power_1point5bar_17_slow(:,1);
m_V_power_1point5bar_17 = mean(mflow_V_power_1point5bar_17)/1000*120/1500;

eta_V_power_1point5bar_17 = efficiency(m_V_power_1point5bar_17, 42.5e6, W_V_power_1point5bar_17);



%% PV diagram V-power 1.5 bar 19


%load data for V-power 1.5 bar, 19
V_power_1point5bar_19        = fullfile('Data','20261211_0000002_V-Power_1500RPM_19A_1.5P_fdaq.txt'); 
dataIn_V_power_1point5bar_19          = table2array(readtable(V_power_1point5bar_19));
[Nrows_V_power_1point5bar_19,Ncols_V_power_1point5bar_19]   = size(dataIn_V_power_1point5bar_19);                    % Determine size of array
NdatapointsperCycle_V_power_1point5bar_19 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_V_power_1point5bar_19         = Nrows_V_power_1point5bar_19/NdatapointsperCycle_V_power_1point5bar_19;       % This must be an integer. If not checkwhat is going on
Ca_V_power_1point5bar_19              = reshape(dataIn_V_power_1point5bar_19(:,1),[],Ncycles_V_power_1point5bar_19); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_V_power_1point5bar_19               = reshape(dataIn_V_power_1point5bar_19(:,2),[],Ncycles_V_power_1point5bar_19)*bara;

%To plot PV diagram
V_V_power_1point5bar_19 = CylinderVolume(Ca_V_power_1point5bar_19(:,iselect),Cyl);

p_plot_1point5bar_19 = p_V_power_1point5bar_19(:,iselect)/bara;

V_plot_1point5bar_19 = V_V_power_1point5bar_19/dm^3;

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
W_V_power_1point5bar_19 = mean(trapz(V_V_power_1point5bar_19,p_V_power_1point5bar_19(:,iselect))); %Basically integration, in Joules units I think



%Load the slow data file 
V_power_1point5bar_19_slow        = fullfile('Data','20261211_0000002_V-Power_1500RPM_19A_1.5P_sdaq.txt'); 
dataIn_V_power_1point5bar_19_slow          = table2array(readtable(V_power_1point5bar_19_slow));
mflow_V_power_1point5bar_19               = dataIn_V_power_1point5bar_19_slow(:,1);
m_V_power_1point5bar_19 = mean(mflow_V_power_1point5bar_19)/1000*120/1500;

eta_V_power_1point5bar_19 = efficiency(m_V_power_1point5bar_19, 42.5e6, W_V_power_1point5bar_19);




%% PV diagram V-power 1.5 bar 21 

%load data for V-power 1.5 bar, 21
V_power_1point5bar_21        = fullfile('Data','20261211_0000003_V-Power_1500RPM_21A_1.5P_fdaq.txt'); 
dataIn_V_power_1point5bar_21          = table2array(readtable(V_power_1point5bar_21));
[Nrows_V_power_1point5bar_21,Ncols_V_power_1point5bar_21]   = size(dataIn_V_power_1point5bar_21);                    % Determine size of array
NdatapointsperCycle_V_power_1point5bar_21 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_V_power_1point5bar_21         = Nrows_V_power_1point5bar_21/NdatapointsperCycle_V_power_1point5bar_21;       % This must be an integer. If not checkwhat is going on
Ca_V_power_1point5bar_21              = reshape(dataIn_V_power_1point5bar_21(:,1),[],Ncycles_V_power_1point5bar_21); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_V_power_1point5bar_21               = reshape(dataIn_V_power_1point5bar_21(:,2),[],Ncycles_V_power_1point5bar_21)*bara;

%To plot PV diagram
V_V_power_1point5bar_21 = CylinderVolume(Ca_V_power_1point5bar_21(:,iselect),Cyl);

p_plot_1point5bar_21 = p_V_power_1point5bar_21(:,iselect)/bara;

V_plot_1point5bar_21 = V_V_power_1point5bar_21/dm^3;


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
W_V_power_1point5bar_21 = mean(trapz(V_V_power_1point5bar_21,p_V_power_1point5bar_21(:,iselect))); %Basically integration, in Joules units I think



%Load the slow data file 
V_power_1point5bar_21_slow        = fullfile('Data','20261211_0000003_V-Power_1500RPM_21A_1.5P_sdaq.txt'); 
dataIn_V_power_1point5bar_21_slow          = table2array(readtable(V_power_1point5bar_21_slow));
mflow_V_power_1point5bar_21               = dataIn_V_power_1point5bar_21_slow(:,1);
m_V_power_1point5bar_21 = mean(mflow_V_power_1point5bar_21)/1000*120/1500;

eta_V_power_1point5bar_21 = efficiency(m_V_power_1point5bar_21, 42.5e6, W_V_power_1point5bar_21);



%% Work done and efficiency outputs: 

fprintf("Work done: \n");
fprintf("4.5 bar, 14 CA: " + W_V_power_4point5bar_14 + "\n");
fprintf("3.0 bar, 14 CA: " + W_V_power_3bar_14 + "\n");
fprintf("3.0 bar, 17 CA: " + W_V_power_3bar_17 + "\n");
fprintf("3.0 bar, 18 CA: " + W_V_power_3bar_18 + "\n");
fprintf("1.5 bar, 14 CA: " + W_V_power_1point5bar_14 + "\n");
fprintf("1.5 bar, 17 CA: " + W_V_power_1point5bar_17 + "\n");
fprintf("1.5 bar, 19 CA: " + W_V_power_1point5bar_19 + "\n");
fprintf("1.5 bar, 21 CA: " + W_V_power_1point5bar_21 + "\n");

fprintf("Efficiencies: \n");
fprintf("4.5 bar, 14 CA: " + eta_V_power_4point5bar_14 + "\n");
fprintf("3.0 bar, 14 CA: " + eta_V_power_3bar_14 + "\n");
fprintf("3.0 bar, 17 CA: " + eta_V_power_3bar_17 + "\n");
fprintf("3.0 bar, 18 CA: " + eta_V_power_3bar_18 + "\n");
fprintf("1.5 bar, 14 CA: " + eta_V_power_1point5bar_14 + "\n");
fprintf("1.5 bar, 17 CA: " + eta_V_power_1point5bar_17 + "\n");
fprintf("1.5 bar, 19 CA: " + eta_V_power_1point5bar_19 + "\n");
fprintf("1.5 bar, 21 CA: " + eta_V_power_1point5bar_21 + "\n");




%% Crankshaft angle diagrams

%4.5 bar, 14

figure;
plot(Ca_V_power_4point5bar_14(:,iselect),p_V_power_4point5bar_14(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 4.5 bar 14');


%3.0 bar, 14

figure;
plot(Ca_V_power_3bar_14(:,iselect),p_V_power_3bar_14(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3 bar 14');

%3.0 bar, 17

figure;
plot(Ca_V_power_3bar_17(:,iselect),p_V_power_3bar_17(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3 bar 16');


%3.0 bar, 18

figure;
plot(Ca_V_power_3bar_18(:,iselect),p_V_power_3bar_18(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3 bar 18');


%1.5 bar, 14

figure;
plot(Ca_V_power_1point5bar_14(:,iselect),p_V_power_1point5bar_14(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 14');


%1.5 bar, 17

figure;
plot(Ca_V_power_1point5bar_17(:,iselect),p_V_power_1point5bar_17(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 17');

%1.5 bar, 19

figure;
plot(Ca_V_power_1point5bar_19(:,iselect),p_V_power_1point5bar_19(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 19');

%1.5 bar, 21

figure;
plot(Ca_V_power_1point5bar_21(:,iselect),p_V_power_1point5bar_21(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 21');

%% Gas analyser readings
% Enter the average readings from the analyser during stable engine operation.

% 1 = Diesel 4.5 bar, 14 SOI
% 2 = Diesel 3.0 bar, 14 SOI
% 3 = Diesel 3.0 bar, 17 SOI
% 4 = Diesel 3.0 bar, 18 SOI
% 5 = Diesel 1.5 bar, 14 SOI
% 6 = Diesel 1.5 bar, 17 SOI
% 7 = Diesel 1.5 bar, 19 SOI
% 8 = Diesel 1.5 bar, 21 SOI

lambda_measured = [2.81; 4.251; 4.318; 4.112; 7.542; 7.61; 7.351; 7.365];           % Measured excess-air ratio [-]
CO2_measured_vol_pct = [5.11; 3.28,; 3.19; 3.36; 1.88; 1.88; 1.86; 1.88];              % Measured CO concentration [vol-%]
CO_measured_vol_pct = [0.02; 0.02; 0.02; 0.02; 0.02; 0.03; 0.03; 0.03];              % Measured CO2 concentration [vol-%]
O2_measured_vol_pct = [13.48; 15.78; 15.77; 15.7; 17.89; 18; 17.89; 17.92];       % Measured O2 concentration [vol-%]
HC_measured_ppm = [0.12; 0.1; 0.13; 0.12; 0.11; 0.14; 0.15; 0.15];                          % Value shown on the HC display
NOx_measured_ppm = [558; 322; 442; 459; 137; 172; 228; 273];                         % Measured NOx concentration [ppm]

%% THEORETICAL EMISSION CALCULATIONS

mflow_all = {
    mflow_V_power_4point5bar_14
    mflow_V_power_3bar_14
    mflow_V_power_3bar_17
    mflow_V_power_3bar_18
    mflow_V_power_1point5bar_14
    mflow_V_power_1point5bar_17
    mflow_V_power_1point5bar_19
    mflow_V_power_1point5bar_21
};

%% Fuel composition assumption
% Approximation: use the B7 elemental composition for V-Power.
% Replace these fractions if V-Power-specific composition data are available.
wC = 0.858;       % Carbon mass fraction [-]
wH = 0.136;       % Hydrogen mass fraction [-]
wO = 0.006;       % Oxygen mass fraction [-]

% Molar masses [g/mol]
M_C  = 12.011;
M_H  = 1.008;
M_O  = 15.999;
M_O2 = 31.998;
M_N2 = 28.014;

% Element amounts in one kg of fuel [mol/kg fuel]
nC = wC * 1000 / M_C;
nH = wH * 1000 / M_H;
nO = wO * 1000 / M_O;

% Stoichiometric oxygen requirement [mol O2/kg fuel]
nO2_stoich = nC + nH/4 - nO/2;

% Stoichiometric air-fuel ratio [kg air/kg fuel]
AFRst_V_power = nO2_stoich * (M_O2 + 3.76*M_N2) / 1000;

%% NOx ppm-to-mass-flow conversion assumption
% Assumes NOx is reported as NO2-equivalent ppmv and average exhaust
% molar mass is approximately 29 g/mol.
M_NOx_as_NO2 = 46.0055;  % [g/mol]
M_exhaust_avg = 29.0;    % [g/mol], approximate
u_NOx_mg_per_ppm_g = 1e-3 * M_NOx_as_NO2 / M_exhaust_avg;

% Calculate theoretical CO2 and O2 for each experiment
CO2_theoretical_dry_vol_pct = NaN(8,1);
O2_theoretical_dry_vol_pct = NaN(8,1);

for i = 1:8

    if ~isnan(lambda_measured(i))

        % Theoretical dry exhaust gas composition
        nO2_excess = (lambda_measured(i) - 1) * nO2_stoich;
        nN2 = 3.76 * lambda_measured(i) * nO2_stoich;

        nDry = nC + nO2_excess + nN2;

        CO2_theoretical_dry_vol_pct(i) = 100 * nC / nDry;
        O2_theoretical_dry_vol_pct(i) = 100 * nO2_excess / nDry;

        % Calculate average fuel mass flow (g/s)
        mdot_fuel_g_s(i) = mean(mflow_all{i}, 'omitnan');

        % Calculate air mass flow (g/s)
        mdot_air_g_s(i) = lambda_measured(i) * ...
                          AFRst_V_power * mdot_fuel_g_s(i);

        % Calculate exhaust gas mass flow (g/s)
        mdot_exhaust_g_s(i) = mdot_air_g_s(i) + ...
                              mdot_fuel_g_s(i);

        % Calculate NOx mass flow (mg/s)
        mdot_NOx_mg_s(i) = u_NOx_mg_per_ppm_g * ...
                           NOx_measured_ppm(i) * ...
                           mdot_exhaust_g_s(i);

    end
end

% Theoretical CO is assumed to be zero for complete combustion
CO_theoretical_vol_pct = zeros(8,1);

%% Preallocate result vectors
mdot_fuel_g_s = mdot_fuel_g_s(:);
mdot_air_g_s = mdot_air_g_s(:);
mdot_exhaust_g_s = mdot_exhaust_g_s(:);
mdot_NOx_mg_s = mdot_NOx_mg_s(:);
Experiment = (1:8)';


%% Differences between measured and theoretical concentrations [percentage points]
CO2_difference_percentage_points = ...
    CO2_measured_vol_pct - CO2_theoretical_dry_vol_pct;

CO_difference_percentage_points = ...
    CO_measured_vol_pct - CO_theoretical_vol_pct;

O2_difference_percentage_points = ...
    O2_measured_vol_pct - O2_theoretical_dry_vol_pct;

%% Keep output vectors as columns
mdot_fuel_g_s    = mdot_fuel_g_s(:);
mdot_air_g_s     = mdot_air_g_s(:);
mdot_exhaust_g_s = mdot_exhaust_g_s(:);
mdot_NOx_mg_s    = mdot_NOx_mg_s(:);


 %% BSCO2 and BSNOx


W=[ W_V_power_4point5bar_14;
    W_V_power_3bar_14;
    W_V_power_3bar_17;
    W_V_power_3bar_18;
    W_V_power_1point5bar_14;
    W_V_power_1point5bar_17;
    W_V_power_1point5bar_19;
    W_V_power_1point5bar_21];  %Work done is average per cycle. 

P_kW  = W*1500/120/1000;                 % indicated power [kW] (1 cycle = 2 revolutions)
BSFC  = mdot_fuel_g_s ./ P_kW * 3600    % [g/kWh]
BSCO2 = BSFC*wC*44.01/12.01       %[g/kWh]

BSNOx = mdot_NOx_mg_s/1000 ./ P_kW * 3600   % [g/kWh]

FSN = 0.15;

% Empirical AVL correlation: estimated eBC concentration [mg/m^3]
eBC_mg_m3 = (5.32 / 0.405) * FSN * exp(0.3062 * FSN);

% Requires exhaust volumetric flow at matching conditions [m^3/s]
mdot_eBC_mg_s = eBC_mg_m3 * Vdot_exhaust_m3_s;

% Illustrative only: Bond et al. (2013) central GWP100 estimate
GWP100_eBC = 900;
mdot_eBC_g_s = mdot_eBC_mg_s / 1000;
mdot_CO2e_g_s = mdot_eBC_g_s * GWP100_eBC;



%% Create emission overview table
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

%% EXPORT TABLE TO EXCEL

writetable(EmissieTabel, 'Emission_Overview.xlsx');

%% Efficiency function
function eta = efficiency(m_fuel, QLHV, W) %Work in j and LHV in j/kg, m_fuel in kg
    
    Q_in = m_fuel*QLHV;
    
    eta=W/Q_in; %efficiency

end
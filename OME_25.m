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




%% PV Diagram OME25 B7 (75%) - OME3 (25%) 4.5 bar 14 

iselect=200;

%load data for OME25 4.5 bar, 14
OME25_4point5bar_14        = fullfile('Data','20261204_0000008_OME25_1500RPM_IMEP2_4.5P_14A_fdaq.txt'); 
dataIn_OME25_4point5bar_14          = table2array(readtable(OME25_4point5bar_14));
[Nrows_OME25_4point5bar_14,Ncols_OME25_OME_4point5bar_14]   = size(dataIn_OME25_4point5bar_14);                    % Determine size of array
NdatapointsperCycle_OME25_4point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_4point5bar_14         = Nrows_OME25_4point5bar_14/NdatapointsperCycle_OME25_4point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_OME25_4point5bar_14              = reshape(dataIn_OME25_4point5bar_14(:,1),[],Ncycles_OME25_4point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_4point5bar_14               = reshape(dataIn_OME25_4point5bar_14(:,2),[],Ncycles_OME25_4point5bar_14)*bara;



%To plot PV diagram
V_OME25_4point5bar_14 = CylinderVolume(Ca_OME25_4point5bar_14(:,iselect),Cyl);

Ca_plot = Ca_OME25_4point5bar_14(:,iselect);   %I believe all Ca plots are the same size so this can be generalised from 1 of the files

p_plot_4point5bar_14 = p_OME25_4point5bar_14(:,iselect)/bara;

V_plot_4point5bar_14 = V_OME25_4point5bar_14/dm^3;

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

W_OME25_4point5bar_14 = trapz(V_OME25_4point5bar_14,p_OME25_4point5bar_14(:,iselect))*200;  %trapz function is integrating area under graph, *100 for joules and *2 for 720 degrees, *200 for 200 cycles


%Load the slow data file 
OME25_4point5bar_14_slow        = fullfile('Data','20261204_0000008_OME25_1500RPM_IMEP2_4.5P_14A_sdaq.txt'); 
dataIn_OME25_4point5bar_14_slow          = table2array(readtable(OME25_4point5bar_14_slow));
mflow_OME25_4point5bar_14               = dataIn_OME25_4point5bar_14_slow(:,1);
m_OME25_4point5bar_14 = sum(mflow_OME25_4point5bar_14)*0.08/1000;

eta_OME25_4point5bar_14 = efficiency(m_OME25_4point5bar_14, 42.5e6, W_OME25_4point5bar_14);

%% PV Diagram OME25 B7 (75%) - OME3 (25%) 4.5 bar 17 

iselect=200;

%load data for OME25 4.5 bar, 17
OME25_4point5bar_17        = fullfile('Data','20261204_0000009_OME25_1500RPM_IMEP2_4.5P_17A_fdaq.txt'); 
dataIn_OME25_4point5bar_17          = table2array(readtable(OME25_4point5bar_17));
[Nrows_OME25_4point5bar_17,Ncols_OME25_OME_4point5bar_17]   = size(dataIn_OME25_4point5bar_17);                    % Determine size of array
NdatapointsperCycle_OME25_4point5bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_4point5bar_17         = Nrows_OME25_4point5bar_17/NdatapointsperCycle_OME25_4point5bar_17;       % This must be an integer. If not checkwhat is going on
Ca_OME25_4point5bar_17              = reshape(dataIn_OME25_4point5bar_17(:,1),[],Ncycles_OME25_4point5bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_4point5bar_17               = reshape(dataIn_OME25_4point5bar_17(:,2),[],Ncycles_OME25_4point5bar_17)*bara;



%To plot PV diagram
V_OME25_4point5bar_17 = CylinderVolume(Ca_OME25_4point5bar_17(:,iselect),Cyl);

p_plot_4point5bar_17 = p_OME25_4point5bar_17(:,iselect)/bara;

V_plot_4point5bar_17 = V_OME25_4point5bar_17/dm^3;




f4 = figure(4);
set(f4,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(3,1,1)
plot(V_plot_4point5bar_17(idx),p_plot_4point5bar_17(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(3,1,2)
loglog(V_plot_4point5bar_17(idx),p_plot_4point5bar_17(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})



%Work done 

W_OME25_4point5bar_17 = trapz(V_OME25_4point5bar_17,p_OME25_4point5bar_17(:,iselect))*200;  %trapz function is integrating area under graph, *100 for joules and *2 for 720 degrees, *200 for 200 cycles


%Load the slow data file 
OME25_4point5bar_17_slow        = fullfile('Data','20261204_0000009_OME25_1500RPM_IMEP2_4.5P_17A_sdaq.txt'); 
dataIn_OME25_4point5bar_17_slow          = table2array(readtable(OME25_4point5bar_17_slow));
mflow_OME25_4point5bar_17               = dataIn_OME25_4point5bar_17_slow(:,1);
m_OME25_4point5bar_17 = sum(mflow_OME25_4point5bar_17)*0.08/1000;

eta_OME25_4point5bar_17 = efficiency(m_OME25_4point5bar_17, 42.5e6, W_OME25_4point5bar_17);


%% PV diagram OME25 B7 (75%) - OME3 (25%) 3.0 bar 14 


%load data for OME25 3.0 bar, 14
OME25_3bar_14        = fullfile('Data','20261204_0000004_OME25_1500RPM_IMEP2_3.0P_14A_fdaq.txt'); 
dataIn_OME25_3bar_14          = table2array(readtable(OME25_3bar_14));
[Nrows_OME25_3bar_14,Ncols_OME25_3bar_14]   = size(dataIn_OME25_3bar_14);                    % Determine size of array
NdatapointsperCycle_OME25_3bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_3bar_14         = Nrows_OME25_3bar_14/NdatapointsperCycle_OME25_3bar_14;       % This must be an integer. If not checkwhat is going on
Ca_OME25_3bar_14              = reshape(dataIn_OME25_3bar_14(:,1),[],Ncycles_OME25_3bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_3bar_14               = reshape(dataIn_OME25_3bar_14(:,2),[],Ncycles_OME25_3bar_14)*bara;

%To plot PV diagram
V_OME25_3bar_14 = CylinderVolume(Ca_OME25_3bar_14(:,iselect),Cyl);

p_plot_3bar_14 = p_OME25_3bar_14(:,iselect)/bara;

V_plot_3bar_14 = V_OME25_3bar_14/dm^3;

f5 = figure(5);
set(f5,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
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
W_OME25_3bar_14 = trapz(V_OME25_3bar_14,p_OME25_3bar_14(:,iselect))*200; %Basically integration, units in J



%Load the slow data file 
OME25_3bar_14_slow        = fullfile('Data','20261204_0000004_OME25_1500RPM_IMEP2_3.0P_14A_sdaq.txt'); 
dataIn_OME25_3bar_14_slow          = table2array(readtable(OME25_3bar_14_slow));
mflow_OME25_3bar_14               = dataIn_OME25_3bar_14_slow(:,1);
m_OME25_3bar_14 = sum(mflow_OME25_3bar_14)*0.08/1000;

eta_OME25_3bar_14 = efficiency(m_OME25_3bar_14, 42.5e6, W_OME25_3bar_14);



%% PV diagram OME25 B7 (75%) - OME3 (25%) 3.0 bar 17 


%load data for OME25 3.0 bar, 17
OME25_3bar_17        = fullfile('Data','20261204_0000005_OME25_1500RPM_IMEP2_3.0P_17A_fdaq.txt'); 
dataIn_OME25_3bar_17          = table2array(readtable(OME25_3bar_17));
[Nrows_OME25_3bar_17,Ncols_OME25_3bar_17]   = size(dataIn_OME25_3bar_17);                    % Determine size of array
NdatapointsperCycle_OME25_3bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_3bar_17         = Nrows_OME25_3bar_17/NdatapointsperCycle_OME25_3bar_17;       % This must be an integer. If not checkwhat is going on
Ca_OME25_3bar_17              = reshape(dataIn_OME25_3bar_17(:,1),[],Ncycles_OME25_3bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_3bar_17               = reshape(dataIn_OME25_3bar_17(:,2),[],Ncycles_OME25_3bar_17)*bara; %Pascals

%To plot PV diagram
V_OME25_3bar_17 = CylinderVolume(Ca_OME25_3bar_17(:,iselect),Cyl);

p_plot_3bar_17 = p_OME25_3bar_17(:,iselect)/bara;

V_plot_3bar_17 = V_OME25_3bar_17/dm^3;


f6 = figure(6);
set(f6,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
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
W_OME25_3bar_17 = trapz(V_OME25_3bar_17,p_OME25_3bar_17(:,iselect))*200; %Basically integration, in Joules units I think


%Load the slow data file 
OME25_3bar_17_slow        = fullfile('Data','20261204_0000005_OME25_1500RPM_IMEP2_3.0P_17A_sdaq.txt'); 
dataIn_OME25_3bar_17_slow          = table2array(readtable(OME25_3bar_17_slow));
mflow_OME25_3bar_17               = dataIn_OME25_3bar_17_slow(:,1);
m_OME25_3bar_17 = sum(mflow_OME25_3bar_17)*0.08/1000;

eta_OME25_3bar_17 = efficiency(m_OME25_3bar_17, 42.5e6, W_OME25_3bar_17);

%% PV diagram OME25 B7 (75%) - OME3 (25%) 3.0 bar 19 


%load data for OME25 3.0 bar, 19
OME25_3bar_19        = fullfile('Data','20261204_0000006_OME25_1500RPM_IMEP2_3.0P_19A_fdaq.txt'); 
dataIn_OME25_3bar_19          = table2array(readtable(OME25_3bar_19));
[Nrows_OME25_3bar_19,Ncols_OME25_3bar_19]   = size(dataIn_OME25_3bar_19);                    % Determine size of array
NdatapointsperCycle_OME25_3bar_19 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_3bar_19         = Nrows_OME25_3bar_19/NdatapointsperCycle_OME25_3bar_19;       % This must be an integer. If not checkwhat is going on
Ca_OME25_3bar_19              = reshape(dataIn_OME25_3bar_19(:,1),[],Ncycles_OME25_3bar_19); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_3bar_19               = reshape(dataIn_OME25_3bar_19(:,2),[],Ncycles_OME25_3bar_19)*bara; %Pascals

%To plot PV diagram
V_OME25_3bar_19 = CylinderVolume(Ca_OME25_3bar_19(:,iselect),Cyl);

p_plot_3bar_19 = p_OME25_3bar_19(:,iselect)/bara;

V_plot_3bar_19 = V_OME25_3bar_19/dm^3;


f7 = figure(7);
set(f7,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(5,1,1)
plot(V_plot_3bar_19(idx),p_plot_3bar_19(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(5,1,2)
loglog(V_plot_3bar_19(idx),p_plot_3bar_19(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_OME25_3bar_19 = trapz(V_OME25_3bar_19,p_OME25_3bar_19(:,iselect))*200; %Basically integration, in Joules units I think


%Load the slow data file 
OME25_3bar_19_slow        = fullfile('Data','20261204_0000006_OME25_1500RPM_IMEP2_3.0P_19A_sdaq.txt'); 
dataIn_OME25_3bar_19_slow          = table2array(readtable(OME25_3bar_19_slow));
mflow_OME25_3bar_19               = dataIn_OME25_3bar_19_slow(:,1);
m_OME25_3bar_19 = sum(mflow_OME25_3bar_19)*0.08/1000;

eta_OME25_3bar_19 = efficiency(m_OME25_3bar_19, 42.5e6, W_OME25_3bar_19);

%% PV diagram OME25 B7 (75%) - OME3 (25%) 3.0 bar 21 


%load data for OME25 3.0 bar, 21
OME25_3bar_21        = fullfile('Data','20261204_0000007_OME25_1500RPM_IMEP2_3.0P_21A_fdaq.txt'); 
dataIn_OME25_3bar_21          = table2array(readtable(OME25_3bar_21));
[Nrows_OME25_3bar_21,Ncols_OME25_3bar_21]   = size(dataIn_OME25_3bar_21);                    % Determine size of array
NdatapointsperCycle_OME25_3bar_21 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_3bar_21         = Nrows_OME25_3bar_21/NdatapointsperCycle_OME25_3bar_21;       % This must be an integer. If not checkwhat is going on
Ca_OME25_3bar_21              = reshape(dataIn_OME25_3bar_21(:,1),[],Ncycles_OME25_3bar_21); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_3bar_21               = reshape(dataIn_OME25_3bar_21(:,2),[],Ncycles_OME25_3bar_21)*bara; %Pascals

%To plot PV diagram
V_OME25_3bar_21 = CylinderVolume(Ca_OME25_3bar_21(:,iselect),Cyl);

p_plot_3bar_21 = p_OME25_3bar_21(:,iselect)/bara;

V_plot_3bar_21 = V_OME25_3bar_21/dm^3;


f8 = figure(8);
set(f8,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(5,1,1)
plot(V_plot_3bar_21(idx),p_plot_3bar_21(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(5,1,2)
loglog(V_plot_3bar_21(idx),p_plot_3bar_21(idx));
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_OME25_3bar_21 = trapz(V_OME25_3bar_21,p_OME25_3bar_21(:,iselect))*200; %Basically integration, in Joules units I think


%Load the slow data file 
OME25_3bar_21_slow        = fullfile('Data','20261204_0000007_OME25_1500RPM_IMEP2_3.0P_21A_sdaq.txt'); 
dataIn_OME25_3bar_21_slow          = table2array(readtable(OME25_3bar_21_slow));
mflow_OME25_3bar_21               = dataIn_OME25_3bar_21_slow(:,1);
m_OME25_3bar_21 = sum(mflow_OME25_3bar_21)*0.08/1000;

eta_OME25_3bar_21 = efficiency(m_OME25_3bar_21, 42.5e6, W_OME25_3bar_21);

%% PV diagram OME25 B7 (75%) - OME3 (25%) 1.5 bar 14 


%load data for OME25 1.5 bar, 14
OME25_1point5bar_14        = fullfile('Data','20261204_0000000_OME25_1500RPM_IMEP2_1.5P_14A_fdaq.txt'); 
dataIn_OME25_1point5bar_14          = table2array(readtable(OME25_1point5bar_14));
[Nrows_OME25_1point5bar_14,Ncols_OME25_1point5bar_14]   = size(dataIn_OME25_1point5bar_14);                    % Determine size of array
NdatapointsperCycle_OME25_1point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_1point5bar_14         = Nrows_OME25_1point5bar_14/NdatapointsperCycle_OME25_1point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_OME25_1point5bar_14              = reshape(dataIn_OME25_1point5bar_14(:,1),[],Ncycles_OME25_1point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_1point5bar_14               = reshape(dataIn_OME25_1point5bar_14(:,2),[],Ncycles_OME25_1point5bar_14)*bara;

%To plot PV diagram
V_OME25_1point5bar_14 = CylinderVolume(Ca_OME25_1point5bar_14(:,iselect),Cyl);

p_plot_1point5bar_14 = p_OME25_1point5bar_14(:,iselect)/bara;

V_plot_1point5bar_14 = V_OME25_1point5bar_14/dm^3;


f9 = figure(9);
set(f9,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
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
W_OME25_1point5bar_14 = trapz(V_OME25_1point5bar_14,p_OME25_1point5bar_14(:,iselect))*200; %Basically integration, in Joules units I think



%Load the slow data file 
OME25_1point5bar_14_slow        = fullfile('Data','20261204_0000000_OME25_1500RPM_IMEP2_1.5P_14A_sdaq.txt'); 
dataIn_OME25_1point5bar_14_slow          = table2array(readtable(OME25_1point5bar_14_slow));
mflow_OME25_1point5bar_14               = dataIn_OME25_1point5bar_14_slow(:,1);
m_OME25_1point5bar_14 = sum(mflow_OME25_1point5bar_14)*0.08/1000;

eta_OME25_1point5bar_14 = efficiency(m_OME25_1point5bar_14, 42.5e6, W_OME25_1point5bar_14);



%% PV diagram OME25 B7 (75%) - OME3 (25%) 1.5 bar 17 


%load data for OME25 1.5 bar, 17
OME25_1point5bar_17        = fullfile('Data','20261204_0000001_OME25_1500RPM_IMEP2_1.5P_17A_fdaq.txt'); 
dataIn_OME25_1point5bar_17          = table2array(readtable(OME25_1point5bar_17));
[Nrows_OME25_1point5bar_17,Ncols_OME25_1point5bar_17]   = size(dataIn_OME25_1point5bar_17);                    % Determine size of array
NdatapointsperCycle_OME25_1point5bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_1point5bar_17         = Nrows_OME25_1point5bar_17/NdatapointsperCycle_OME25_1point5bar_17;       % This must be an integer. If not checkwhat is going on
Ca_OME25_1point5bar_17              = reshape(dataIn_OME25_1point5bar_17(:,1),[],Ncycles_OME25_1point5bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_1point5bar_17               = reshape(dataIn_OME25_1point5bar_17(:,2),[],Ncycles_OME25_1point5bar_17)*bara;

%To plot PV diagram
V_OME25_1point5bar_17 = CylinderVolume(Ca_OME25_1point5bar_17(:,iselect),Cyl);

p_plot_1point5bar_17 = p_OME25_1point5bar_17(:,iselect)/bara;

V_plot_1point5bar_17 = V_OME25_1point5bar_17/dm^3;


f10 = figure(10);
set(f10,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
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
W_OME25_1point5bar_17 = trapz(V_OME25_1point5bar_17,p_OME25_1point5bar_17(:,iselect))*200; %Basically integration, in Joules units I think



%Load the slow data file 
OME25_1point5bar_17_slow        = fullfile('Data','20261204_0000001_OME25_1500RPM_IMEP2_1.5P_17A_sdaq.txt'); 
dataIn_OME25_1point5bar_17_slow          = table2array(readtable(OME25_1point5bar_17_slow));
mflow_OME25_1point5bar_17               = dataIn_OME25_1point5bar_17_slow(:,1);
m_OME25_1point5bar_17 = sum(mflow_OME25_1point5bar_17)*0.08/1000;

eta_OME25_1point5bar_17 = efficiency(m_OME25_1point5bar_17, 42.5e6, W_OME25_1point5bar_17);



%% PV diagram OME25 B7 (75%) - OME3 (25%) 1.5 bar 19


%load data for OME25 1.5 bar, 19
OME25_1point5bar_19        = fullfile('Data','20261204_0000002_OME25_1500RPM_IMEP2_1.5P_19A_fdaq.txt'); 
dataIn_OME25_1point5bar_19          = table2array(readtable(OME25_1point5bar_19));
[Nrows_OME25_1point5bar_19,Ncols_OME25_1point5bar_19]   = size(dataIn_OME25_1point5bar_19);                    % Determine size of array
NdatapointsperCycle_OME25_1point5bar_19 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_1point5bar_19         = Nrows_OME25_1point5bar_19/NdatapointsperCycle_OME25_1point5bar_19;       % This must be an integer. If not checkwhat is going on
Ca_OME25_1point5bar_19              = reshape(dataIn_OME25_1point5bar_19(:,1),[],Ncycles_OME25_1point5bar_19); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_1point5bar_19               = reshape(dataIn_OME25_1point5bar_19(:,2),[],Ncycles_OME25_1point5bar_19)*bara;

%To plot PV diagram
V_OME25_1point5bar_19 = CylinderVolume(Ca_OME25_1point5bar_19(:,iselect),Cyl);

p_plot_1point5bar_19 = p_OME25_1point5bar_19(:,iselect)/bara;

V_plot_1point5bar_19 = V_OME25_1point5bar_19/dm^3;

f11 = figure(11);
set(f11,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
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
W_OME25_1point5bar_19 = trapz(V_OME25_1point5bar_19,p_OME25_1point5bar_19(:,iselect))*200; %Basically integration, in Joules units I think



%Load the slow data file 
OME25_1point5bar_19_slow        = fullfile('Data','20261204_0000002_OME25_1500RPM_IMEP2_1.5P_19A_sdaq.txt'); 
dataIn_OME25_1point5bar_19_slow          = table2array(readtable(OME25_1point5bar_19_slow));
mflow_OME25_1point5bar_19               = dataIn_OME25_1point5bar_19_slow(:,1);
m_OME25_1point5bar_19 = (sum(mflow_OME25_1point5bar_19))*0.08/1000;

eta_OME25_1point5bar_19 = efficiency(m_OME25_1point5bar_19, 42.5e6, W_OME25_1point5bar_19);


%% PV diagram OME25 B7 (75%) - OME3 (25%) 1.5 bar 21 

%load data for OME25 1.5 bar, 21
OME25_1point5bar_21        = fullfile('Data','20261204_0000003_OME25_1500RPM_IMEP2_1.5P_21A_fdaq.txt'); 
dataIn_OME25_1point5bar_21          = table2array(readtable(OME25_1point5bar_21));
[Nrows_OME25_1point5bar_21,Ncols_OME25_1point5bar_21]   = size(dataIn_OME25_1point5bar_21);                    % Determine size of array
NdatapointsperCycle_OME25_1point5bar_21 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_1point5bar_21         = Nrows_OME25_1point5bar_21/NdatapointsperCycle_OME25_1point5bar_21;       % This must be an integer. If not checkwhat is going on
Ca_OME25_1point5bar_21              = reshape(dataIn_OME25_1point5bar_21(:,1),[],Ncycles_OME25_1point5bar_21); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_1point5bar_21               = reshape(dataIn_OME25_1point5bar_21(:,2),[],Ncycles_OME25_1point5bar_21)*bara;

%To plot PV diagram
V_OME25_1point5bar_21 = CylinderVolume(Ca_OME25_1point5bar_19(:,iselect),Cyl);

p_plot_1point5bar_21 = p_OME25_1point5bar_21(:,iselect)/bara;

V_plot_1point5bar_21 = V_OME25_1point5bar_21/dm^3;


f12 = figure(12);
set(f12,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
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
W_OME25_1point5bar_21 = trapz(V_OME25_1point5bar_21,p_OME25_1point5bar_21(:,iselect))*200; %Basically integration, in Joules units I think



%Load the slow data file 
OME25_1point5bar_21_slow        = fullfile('Data','20261204_0000003_OME25_1500RPM_IMEP2_1.5P_21A_sdaq.txt'); 
dataIn_OME25_1point5bar_21_slow          = table2array(readtable(OME25_1point5bar_21_slow));
mflow_OME25_1point5bar_21               = dataIn_OME25_1point5bar_21_slow(:,1);
m_OME25_1point5bar_21 = (sum(mflow_OME25_1point5bar_21))*0.08/1000; %divide by 1000 for kg per second, %times 0.08 for total time. 

eta_OME25_1point5bar_21 = efficiency(m_OME25_1point5bar_21, 42.5e6, W_OME25_1point5bar_21);



%% Work done and efficiency outputs: 

fprintf("Work done: \n");
fprintf("4.5 bar, 14 CA: " + W_OME25_4point5bar_14 + "\n");
fprintf("4.5 bar, 17 CA: " + W_OME25_4point5bar_17 + "\n");
fprintf("3.0 bar, 14 CA: " + W_OME25_3bar_14 + "\n");
fprintf("3.0 bar, 17 CA: " + W_OME25_3bar_17 + "\n");
fprintf("3.0 bar, 19 CA: " + W_OME25_3bar_19 + "\n");
fprintf("3.0 bar, 21 CA: " + W_OME25_3bar_21 + "\n");
fprintf("1.5 bar, 14 CA: " + W_OME25_1point5bar_14 + "\n");
fprintf("1.5 bar, 17 CA: " + W_OME25_1point5bar_17 + "\n");
fprintf("1.5 bar, 19 CA: " + W_OME25_1point5bar_19 + "\n");
fprintf("1.5 bar, 21 CA: " + W_OME25_1point5bar_21 + "\n");

fprintf("Efficiencies: \n");
fprintf("4.5 bar, 14 CA: " + eta_OME25_4point5bar_14 + "\n");
fprintf("4.5 bar, 17 CA: " + eta_OME25_4point5bar_17 + "\n");
fprintf("3.0 bar, 14 CA: " + eta_OME25_3bar_14 + "\n");
fprintf("3.0 bar, 17 CA: " + eta_OME25_3bar_17 + "\n");
fprintf("3.0 bar, 19 CA: " + eta_OME25_3bar_19 + "\n");
fprintf("3.0 bar, 21 CA: " + eta_OME25_3bar_21 + "\n");
fprintf("1.5 bar, 14 CA: " + eta_OME25_1point5bar_14 + "\n");
fprintf("1.5 bar, 17 CA: " + eta_OME25_1point5bar_17 + "\n");
fprintf("1.5 bar, 19 CA: " + eta_OME25_1point5bar_19 + "\n");
fprintf("1.5 bar, 21 CA: " + eta_OME25_1point5bar_21 + "\n");




%% Crankshaft angle diagrams

%4.5 bar, 14

figure;
plot(Ca_OME25_4point5bar_14(:,iselect),p_OME25_4point5bar_14(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 4.5 bar 14');

%4.5 bar, 17

figure;
plot(Ca_OME25_4point5bar_17(:,iselect),p_OME25_4point5bar_17(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 4.5 bar 17');

%3.0 bar, 14

figure;
plot(Ca_OME25_3bar_14(:,iselect),p_OME25_3bar_14(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3 bar 14');

%3.0 bar, 17

figure;
plot(Ca_OME25_3bar_17(:,iselect),p_OME25_3bar_17(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3 bar 17');

%3.0 bar, 19

figure;
plot(Ca_OME25_3bar_19(:,iselect),p_OME25_3bar_19(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3 bar 19');

%3.0 bar, 21

figure;
plot(Ca_OME25_3bar_21(:,iselect),p_OME25_3bar_21(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3 bar 21');

%1.5 bar, 14

figure;
plot(Ca_OME25_1point5bar_14(:,iselect),p_OME25_1point5bar_14(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 14');


%1.5 bar, 17

figure;
plot(Ca_OME25_1point5bar_17(:,iselect),p_OME25_1point5bar_17(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 17');

%1.5 bar, 19

figure;
plot(Ca_OME25_1point5bar_19(:,iselect),p_OME25_1point5bar_19(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 19');

%1.5 bar, 21

figure;
plot(Ca_OME25_1point5bar_21(:,iselect),p_OME25_1point5bar_21(:,iselect)/bara);
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 21');

%% Gas analyser readings
% Enter the average readings from the analyser during stable engine operation.

% 1 = OME25 4.5 bar, 14 SOI
% 2 = OME25 4.5 bar, 17 SOI
% 3 = OME25 3.0 bar, 14 SOI
% 4 = OME25 3.0 bar, 17 SOI
% 5 = OME25 3.0 bar, 14 SOI
% 6 = OME25 3.0 bar, 17 SOI
% 7 = OME25 1.5 bar, 14 SOI
% 8 = OME25 1.5 bar, 17 SOI
% 9 = OME25 1.5 bar, 19 SOI
% 10 = OME25 1.5 bar, 21 SOI

lambda_measured = [4.035; 4.049; 6.085; 6.015; 6.017; 5.884; 9.830; 0; 0; 0];           % Measured excess-air ratio [-]
CO2_measured_vol_pct = [3.57; 3.56; 2.34; 2.38; 2.38; 2.43; 1.45; 1.43; 1.37; 1.35];              % Measured CO concentration [vol-%]
CO_measured_vol_pct = [0.01; 0.01; 0.02; 0.01; 0.01; 0.01; 0.01; 0.01; 0.01; 0.01];              % Measured CO2 concentration [vol-%]
O2_measured_vol_pct = [15.94; 15.95; 17.62; 17.59; 17.6; 17.49; 18.93; 18.91; 18.99; 18.94];       % Measured O2 concentration [vol-%]
HC_measured_ppm = [6; 6; 6; 6; 6; 6; 5; 6; 6; 6];                          % Value shown on the HC display
NOx_measured_ppm = [302; 384; 160; 216; 259; 331; 64; 83; 100; 122];                         % Measured NOx concentration [ppm]

%% THEORETICAL EMISSION CALCULATIONS

mflow_all = {
    mflow_OME25_4point5bar_14
    mflow_OME25_4point5bar_17
    mflow_OME25_3bar_14
    mflow_OME25_3bar_17
    mflow_OME25_3bar_19
    mflow_OME25_3bar_21
    mflow_OME25_1point5bar_14
    mflow_OME25_1point5bar_17
    mflow_OME25_1point5bar_19
    mflow_OME25_1point5bar_21
};

% Blend proportions by volume
x_B7_vol = 0.75;
x_OME3_vol = 0.25;

% Densities at the same reference temperature [kg/m^3] of 15 degrees celsius during mixing. 
rho_B7 = 835;
rho_OME3 = 1035;

% Convert volume fractions to mass fractions
x_B7_mass = x_B7_vol * rho_B7 / ...
    (x_B7_vol * rho_B7 + x_OME3_vol * rho_OME3);

x_OME3_mass = x_OME3_vol * rho_OME3 / ...
    (x_B7_vol * rho_B7 + x_OME3_vol * rho_OME3);

u_NOx_B7 = 0.001586;
u_NOx_OME = 0.001596;

u_NOx_mix_approx = x_B7_mass*u_NOx_B7 + x_OME3_mass*u_NOx_OME;

% Resultvectors
mdot_fuel_g_s = NaN(10,1);
mdot_air_g_s = NaN(10,1);
mdot_exhaust_g_s = NaN(10,1);
mdot_NOx_mg_s = NaN(10,1);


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
CO2_theoretical_dry_vol_pct = NaN(10,1);
O2_theoretical_dry_vol_pct = NaN(10,1);

for i = 1:10

    if ~isnan(lambda_measured(i))

        % Theoretical dry exhaust gas composition
        nO2_excess = (lambda_measured(i) - 1) * nO2_stoich;
        nN2 = 3.76 * lambda_measured(i) * nO2_stoich;

        nDry = nC + nO2_excess + nN2;

        CO2_theoretical_dry_vol_pct(i) = 100 * nC / nDry;
        O2_theoretical_dry_vol_pct(i) = 100 * nO2_excess / nDry;

        % Average fuel mass flow [g/s]
        mdot_fuel_g_s(i) = mean(mflow_all{i}, 'omitnan');

        % Estimated air and exhaust mass flows [g/s]
        mdot_air_g_s(i) = lambda_measured(i) * AFRst_mix * mdot_fuel_g_s(i);
        mdot_exhaust_g_s(i) = mdot_air_g_s(i) + mdot_fuel_g_s(i);

        % Estimated NOx mass flow [mg/s]
        mdot_NOx_mg_s(i) = u_NOx_mix_approx * ...
                       NOx_measured_ppm(i) * mdot_exhaust_g_s(i);

    end
end

% Theoretical CO is assumed to be zero for complete combustion
CO_theoretical_vol_pct = zeros(10,1);

 %% BSCO2 and BSNOx

X_NOx = 1 - CO2_measured_vol_pct - O2_measured_vol_pct;

M_exhaust=CO2_measured_vol_pct*44.01 + O2_measured_vol_pct*32.00 + X_NOx*28.01; %Based on NO2 

w_CO2 = 44.01*CO2_measured_vol_pct/M_exhaust;

w_CO2 = w_CO2(:,1)

% Convert CO2 mass fraction and fuel flow to CO2 mass flow
m_CO2 = w_CO2 .* mdot_exhaust_g_s

% CO2 mass emitted during 200 cycles (g)
m_CO2 = m_CO2 * 0.08 * 200



W=[ W_OME25_4point5bar_14;
    W_OME25_4point5bar_17;
    W_OME25_3bar_14;
    W_OME25_3bar_17;
    W_OME25_3bar_19;
    W_OME25_3bar_21
    W_OME25_1point5bar_14;
    W_OME25_1point5bar_17;
    W_OME25_1point5bar_19;
    W_OME25_1point5bar_21];  %Work done is for 200 cycles. 

m_NOx=mdot_NOx_mg_s*0.08*200/1000 %total mass of NOx used (g) (200 cycles). 

BSNOx = m_NOx/W;

BSNOx = BSNOx(:,1)


BSCO2 = m_CO2/W; 

BSCO2 = BSCO2(:,1)





%% Emission overview table

Experiment = (1:10)';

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

%% EXPORT TABLE TO EXCEL

writetable(EmissieTabel, 'Emission_Overview_OME25.xlsx');

%% Efficiency function
function eta = efficiency(m_fuel, QLHV, W) %Work in j and LHV in j/kg, m_fuel in kg
    
    Q_in = m_fuel*QLHV;
    
    eta=abs(W/Q_in); %efficiency

end

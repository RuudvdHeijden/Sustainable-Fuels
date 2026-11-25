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
Ca_diesel_4point5bar_14              = reshape(dataIn(:,1),[],Ncycles_diesel_4point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_4point5bar_14               = reshape(dataIn(:,2),[],Ncycles_diesel_4point5bar_14)*bara;

%To plot PV diagram
V_diesel_4point5bar_14 = CylinderVolume(Ca_diesel_4point5bar_14(:,iselect),Cyl);
f3 = figure(3);
set(f3,'Position',[ 200 400 600 800]);              % Just a size I like. Your choice
subplot(3,1,1)
plot(V_diesel_4point5bar_14/dm^3,p_diesel_4point5bar_14(:,iselect)/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0 0.8]);ylim([0.5 50]);                      % Matter of taste
set(gca,'XTick',[0:0.1:0.8],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})
subplot(3,1,2)
loglog(V_diesel_4point5bar_14/dm^3,p_diesel_4point5bar_14(:,iselect)/bara);
xlabel('V [dm^3]');ylabel('p [bar]');               % Always add axis labels
xlim([0.02 0.8]);ylim([0 50]);                      % Matter of taste
set(gca,'XTick',[0.02 0.05 0.1 0.2 0.5 0.8],...
    'YTick',[0.5 1 2 5 10 20 50],'XGrid','on','YGrid','on');        % I like specific axis labels. Matter of taste
title({'pV-diagram'})


%Work done 
W_diesel_4point5bar_14 = trapz(V_diesel_4point5bar_14,p_diesel_4point5bar_14(:,iselect))*100; %Basically integration, in Joules units I think

disp(W_diesel_4point5bar_14);


%Load the slow data file 
Diesel_4point5bar_14_slow        = fullfile('Data','20261124_0000017_group41_diesel_4.5_14_sdaq.txt'); 
dataIn_diesel_4point5bar_14_slow          = table2array(readtable(Diesel_4point5bar_14_slow));
mflow_diesel_4point5bar_14               = dataIn_diesel_4point5bar_14_slow(:,1);
m_diesel_4point5bar_14 = sum(mflow_diesel_4point5bar_14)*1000;

eta_diesel_4point5bar_14 = efficiency(m_diesel_4point5bar_14, 42.5e6, W_diesel_4point5bar_14);

disp(eta_diesel_4point5bar_14);


%% PV diagrams for 3.0 bar

% PV diagram Diesel 14 

% PV diagram Diesel 16 

% PV diagram Diesel 18 

%% PV diagram Diesel for 1.5 bar 

% PV diagram Diesel 14  

% PV diagram Diesel 17  

% PV diagram Diesel 19  

% PV diagram Diesel 21 


%% Efficiency function
function eta = efficiency(m_fuel, QLHV, W) %Work and LHV in joules, m_fuel in kg
    
    Q_in = m_fuel*QLHV;
    
    eta=abs(W/Q_in); %efficiency

end 


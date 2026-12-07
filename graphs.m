clear all; clc;close all;

%% Units
mm      = 1e-3;dm=0.1;
bara    = 1e5;
MJ      = 1e6;
kWhr    = 1000*3600;
volperc = 0.01; % Emissions are in volume percentages
ppm     = 1e-6; % Some are in ppm (also a volume- not a mass-fraction)
g       = 1e-3;
s       = 1;
iselect = 200;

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

%% Open data files and put them in the right format
Diesel_4point5bar_14  = fullfile('Data','20261124_0000017_group41_diesel_4.5_14_fdaq.txt'); 
Diesel_3bar_14        = fullfile('Data','20261124_0000018_group41_diesel_3.0_14_fdaq.txt'); 
Diesel_3bar_16        = fullfile('Data','20261124_0000019_group41_diesel_3.0_16_fdaq.txt'); 
Diesel_3bar_18        = fullfile('Data','20261124_0000020_group41_diesel_3.0_18_fdaq.txt'); 
Diesel_1point5bar_14        = fullfile('Data','20261124_0000021_group41_diesel_1.5_14_fdaq.txt'); 
Diesel_1point5bar_17        = fullfile('Data','20261124_0000022_group41_diesel_1.5_17_fdaq.txt'); 
Diesel_1point5bar_19        = fullfile('Data','20261124_0000023_group41_diesel_1.5_19_fdaq.txt'); 
Diesel_1point5bar_21        = fullfile('Data','20261124_0000024_group41_diesel_1.5_21_fdaq.txt'); 


HVO_4point5bar_14        = fullfile('Data','20261127_0000008_HVO_1500RPM_IMEP2_4,5P_14a_fdaq.txt'); 
HVO_4point5bar_17        = fullfile('Data','20261127_0000009_HVO_1500RPM_IMEP2_4,5P_17a_fdaq.txt'); 
HVO_4point5bar_19        = fullfile('Data','20261127_0000010_HVO_1500RPM_IMEP2_4,5P_19a_fdaq.txt'); 
HVO_3bar_14        = fullfile('Data','20261127_0000004_HVO_1500RPM_IMEP2_3.0P_14a_fdaq.txt'); 
HVO_3bar_17        = fullfile('Data','20261127_0000005_HVO_1500RPM_IMEP2_3.0P_17a_fdaq.txt'); 
HVO_3bar_19        = fullfile('Data','20261127_0000006_HVO_1500RPM_IMEP2_3.0P_19A_fdaq.txt'); 
HVO_3bar_21        = fullfile('Data','20261127_0000007_HVO_1500RPM_IMEP2_3.0P_21a_fdaq.txt'); 
HVO_1point5bar_14        = fullfile('Data','20261127_0000000_HVO_1500RPM_IMEP2_1.5P_14a_fdaq.txt'); 
HVO_1point5bar_17        = fullfile('Data','20261127_0000001_HVO_1500RPM_IMEP2_1.5P_17a_fdaq.txt'); 
HVO_1point5bar_19        = fullfile('Data','20261127_0000002_HVO_1500RPM_IMEP2_1.5P_19a_fdaq.txt'); 
HVO_1point5bar_21        = fullfile('Data','20261127_0000003_HVO_1500RPM_IMEP2_1.5P_21a_fdaq.txt'); 


OME12point5_4point5bar_14        = fullfile('Data','20261201_0000008_OME12.5_1500RPM_IMEP4.5_SOI14_fdaq.txt'); 
OME12point5_3bar_14        = fullfile('Data','20261201_0000006_OME12.5_1500RPM_IMEP3_SOI14_fdaq.txt'); 
OME12point5_3bar_17        = fullfile('Data','20261201_0000007_OME12.5_1500RPM_IMEP3_SOI17_fdaq.txt'); 
OME12point5_1point5bar_14        = fullfile('Data','20261201_0000001_OME12.5_1500RPM_IMEP1.5_SOI14_fdaq.txt'); 
OME12point5_1point5bar_17        = fullfile('Data','20261201_0000003_OME12.5_1500RPM_IMEP1.5_SOI17_fdaq.txt'); 
OME12point5_1point5bar_19        = fullfile('Data','20261201_0000004_OME12.5_1500RPM_IMEP1.5_SOI19_fdaq.txt'); 
OME12point5_1point5bar_21        = fullfile('Data','20261201_0000005_OME12.5_1500RPM_IMEP1.5_SOI21_fdaq.txt'); 


OME25_4point5bar_14        = fullfile('Data','20261204_0000008_OME25_1500RPM_IMEP2_4.5P_14A_fdaq.txt'); 
OME25_4point5bar_17        = fullfile('Data','20261204_0000009_OME25_1500RPM_IMEP2_4.5P_17A_fdaq.txt'); 
OME25_3bar_14        = fullfile('Data','20261204_0000004_OME25_1500RPM_IMEP2_3.0P_14A_fdaq.txt'); 
OME25_3bar_17        = fullfile('Data','20261204_0000005_OME25_1500RPM_IMEP2_3.0P_17A_fdaq.txt'); 
OME25_3bar_19        = fullfile('Data','20261204_0000006_OME25_1500RPM_IMEP2_3.0P_19A_fdaq.txt'); 
OME25_3bar_21        = fullfile('Data','20261204_0000007_OME25_1500RPM_IMEP2_3.0P_21A_fdaq.txt'); 
OME25_1point5bar_14        = fullfile('Data','20261204_0000000_OME25_1500RPM_IMEP2_1.5P_14A_fdaq.txt'); 
OME25_1point5bar_17        = fullfile('Data','20261204_0000001_OME25_1500RPM_IMEP2_1.5P_17A_fdaq.txt'); 
OME25_1point5bar_19        = fullfile('Data','20261204_0000002_OME25_1500RPM_IMEP2_1.5P_19A_fdaq.txt'); 
OME25_1point5bar_21        = fullfile('Data','20261204_0000003_OME25_1500RPM_IMEP2_1.5P_21A_fdaq.txt'); 


dataIn_diesel_4point5bar_14          = table2array(readtable(Diesel_4point5bar_14));
[Nrows_diesel_4point5bar_14,Ncols_diesel_4point5bar_14]   = size(dataIn_diesel_4point5bar_14);                    % Determine size of array
NdatapointsperCycle_diesel_4point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_4point5bar_14         = Nrows_diesel_4point5bar_14/NdatapointsperCycle_diesel_4point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_diesel_4point5bar_14              = reshape(dataIn_diesel_4point5bar_14(:,1),[],Ncycles_diesel_4point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_4point5bar_14               = reshape(dataIn_diesel_4point5bar_14(:,2),[],Ncycles_diesel_4point5bar_14)*bara;
V_diesel_4point5bar_14 = CylinderVolume(Ca_diesel_4point5bar_14(:,iselect),Cyl);


dataIn_diesel_3bar_14          = table2array(readtable(Diesel_3bar_14));
[Nrows_diesel_3bar_14,Ncols_diesel_3bar_14]   = size(dataIn_diesel_3bar_14);                    % Determine size of array
NdatapointsperCycle_diesel_3bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_3bar_14         = Nrows_diesel_3bar_14/NdatapointsperCycle_diesel_3bar_14;       % This must be an integer. If not checkwhat is going on
Ca_diesel_3bar_14              = reshape(dataIn_diesel_3bar_14(:,1),[],Ncycles_diesel_3bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_3bar_14               = reshape(dataIn_diesel_3bar_14(:,2),[],Ncycles_diesel_3bar_14)*bara;
V_diesel_3bar_14 = CylinderVolume(Ca_diesel_3bar_14(:,iselect),Cyl);


dataIn_diesel_3bar_16          = table2array(readtable(Diesel_3bar_16));
[Nrows_diesel_3bar_16,Ncols_diesel_3bar_16]   = size(dataIn_diesel_3bar_16);                    % Determine size of array
NdatapointsperCycle_diesel_3bar_16 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_3bar_16         = Nrows_diesel_3bar_16/NdatapointsperCycle_diesel_3bar_16;       % This must be an integer. If not checkwhat is going on
Ca_diesel_3bar_16              = reshape(dataIn_diesel_3bar_16(:,1),[],Ncycles_diesel_3bar_16); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_3bar_16               = reshape(dataIn_diesel_3bar_16(:,2),[],Ncycles_diesel_3bar_16)*bara; %Pascals
V_diesel_3bar_16 = CylinderVolume(Ca_diesel_3bar_16(:,iselect),Cyl);


dataIn_diesel_3bar_18          = table2array(readtable(Diesel_3bar_18));
[Nrows_diesel_3bar_18,Ncols_diesel_3bar_18]   = size(dataIn_diesel_3bar_18);                    % Determine size of array
NdatapointsperCycle_diesel_3bar_18 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_3bar_18         = Nrows_diesel_3bar_18/NdatapointsperCycle_diesel_3bar_18;       % This must be an integer. If not checkwhat is going on
Ca_diesel_3bar_18              = reshape(dataIn_diesel_3bar_18(:,1),[],Ncycles_diesel_3bar_18); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_3bar_18               = reshape(dataIn_diesel_3bar_18(:,2),[],Ncycles_diesel_3bar_18)*bara;
V_diesel_3bar_18 = CylinderVolume(Ca_diesel_3bar_18(:,iselect),Cyl);


dataIn_diesel_1point5bar_14          = table2array(readtable(Diesel_1point5bar_14));
[Nrows_diesel_1point5bar_14,Ncols_diesel_1point5bar_14]   = size(dataIn_diesel_1point5bar_14);                    % Determine size of array
NdatapointsperCycle_diesel_1point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_1point5bar_14         = Nrows_diesel_1point5bar_14/NdatapointsperCycle_diesel_1point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_diesel_1point5bar_14              = reshape(dataIn_diesel_1point5bar_14(:,1),[],Ncycles_diesel_1point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_1point5bar_14               = reshape(dataIn_diesel_1point5bar_14(:,2),[],Ncycles_diesel_1point5bar_14)*bara;
V_diesel_1point5bar_14 = CylinderVolume(Ca_diesel_1point5bar_14(:,iselect),Cyl);


dataIn_diesel_1point5bar_17          = table2array(readtable(Diesel_1point5bar_17));
[Nrows_diesel_1point5bar_17,Ncols_diesel_1point5bar_17]   = size(dataIn_diesel_1point5bar_17);                    % Determine size of array
NdatapointsperCycle_diesel_1point5bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_1point5bar_17         = Nrows_diesel_1point5bar_17/NdatapointsperCycle_diesel_1point5bar_17;       % This must be an integer. If not checkwhat is going on
Ca_diesel_1point5bar_17              = reshape(dataIn_diesel_1point5bar_17(:,1),[],Ncycles_diesel_1point5bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_1point5bar_17               = reshape(dataIn_diesel_1point5bar_17(:,2),[],Ncycles_diesel_1point5bar_17)*bara;
V_diesel_1point5bar_17 = CylinderVolume(Ca_diesel_1point5bar_17(:,iselect),Cyl);

dataIn_diesel_1point5bar_19          = table2array(readtable(Diesel_1point5bar_19));
[Nrows_diesel_1point5bar_19,Ncols_diesel_1point5bar_19]   = size(dataIn_diesel_1point5bar_19);                    % Determine size of array
NdatapointsperCycle_diesel_1point5bar_19 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_1point5bar_19         = Nrows_diesel_1point5bar_19/NdatapointsperCycle_diesel_1point5bar_19;       % This must be an integer. If not checkwhat is going on
Ca_diesel_1point5bar_19              = reshape(dataIn_diesel_1point5bar_19(:,1),[],Ncycles_diesel_1point5bar_19); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_1point5bar_19               = reshape(dataIn_diesel_1point5bar_19(:,2),[],Ncycles_diesel_1point5bar_19)*bara;
V_diesel_1point5bar_19 = CylinderVolume(Ca_diesel_1point5bar_19(:,iselect),Cyl);


dataIn_diesel_1point5bar_21          = table2array(readtable(Diesel_1point5bar_21));
[Nrows_diesel_1point5bar_21,Ncols_diesel_1point5bar_21]   = size(dataIn_diesel_1point5bar_21);                    % Determine size of array
NdatapointsperCycle_diesel_1point5bar_21 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_diesel_1point5bar_21         = Nrows_diesel_1point5bar_21/NdatapointsperCycle_diesel_1point5bar_21;       % This must be an integer. If not checkwhat is going on
Ca_diesel_1point5bar_21              = reshape(dataIn_diesel_1point5bar_21(:,1),[],Ncycles_diesel_1point5bar_21); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_diesel_1point5bar_21               = reshape(dataIn_diesel_1point5bar_21(:,2),[],Ncycles_diesel_1point5bar_21)*bara;
V_diesel_1point5bar_21 = CylinderVolume(Ca_diesel_1point5bar_19(:,iselect),Cyl);


dataIn_HVO_4point5bar_14          = table2array(readtable(HVO_4point5bar_14));
[Nrows_HVO_4point5bar_14,Ncols_HVO_4point5bar_14]   = size(dataIn_HVO_4point5bar_14);                    % Determine size of array
NdatapointsperCycle_HVO_4point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_HVO_4point5bar_14         = Nrows_HVO_4point5bar_14/NdatapointsperCycle_HVO_4point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_HVO_4point5bar_14              = reshape(dataIn_HVO_4point5bar_14(:,1),[],Ncycles_HVO_4point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_HVO_4point5bar_14               = reshape(dataIn_HVO_4point5bar_14(:,2),[],Ncycles_HVO_4point5bar_14)*bara;
V_HVO_4point5bar_14 = CylinderVolume(Ca_HVO_4point5bar_14(:,iselect),Cyl);


dataIn_HVO_4point5bar_17          = table2array(readtable(HVO_4point5bar_17));
[Nrows_HVO_4point5bar_17,Ncols_HVO_4point5bar_17]   = size(dataIn_HVO_4point5bar_17);                    % Determine size of array
NdatapointsperCycle_HVO_4point5bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_HVO_4point5bar_17         = Nrows_HVO_4point5bar_17/NdatapointsperCycle_HVO_4point5bar_17;       % This must be an integer. If not checkwhat is going on
Ca_HVO_4point5bar_17              = reshape(dataIn_HVO_4point5bar_17(:,1),[],Ncycles_HVO_4point5bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_HVO_4point5bar_17               = reshape(dataIn_HVO_4point5bar_17(:,2),[],Ncycles_HVO_4point5bar_17)*bara;
V_HVO_4point5bar_17 = CylinderVolume(Ca_HVO_4point5bar_17(:,iselect),Cyl);

dataIn_HVO_4point5bar_19          = table2array(readtable(HVO_4point5bar_19));
[Nrows_HVO_4point5bar_19,Ncols_HVO_4point5bar_19]   = size(dataIn_HVO_4point5bar_19);                    % Determine size of array
NdatapointsperCycle_HVO_4point5bar_19 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_HVO_4point5bar_19         = Nrows_HVO_4point5bar_19/NdatapointsperCycle_HVO_4point5bar_19;       % This must be an integer. If not checkwhat is going on
Ca_HVO_4point5bar_19              = reshape(dataIn_HVO_4point5bar_19(:,1),[],Ncycles_HVO_4point5bar_19); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_HVO_4point5bar_19               = reshape(dataIn_HVO_4point5bar_19(:,2),[],Ncycles_HVO_4point5bar_19)*bara;
V_HVO_4point5bar_19 = CylinderVolume(Ca_HVO_4point5bar_19(:,iselect),Cyl);


dataIn_HVO_3bar_14          = table2array(readtable(HVO_3bar_14));
[Nrows_HVO_3bar_14,Ncols_HVO_3bar_14]   = size(dataIn_HVO_3bar_14);                    % Determine size of array
NdatapointsperCycle_HVO_3bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_HVO_3bar_14         = Nrows_HVO_3bar_14/NdatapointsperCycle_HVO_3bar_14;       % This must be an integer. If not checkwhat is going on
Ca_HVO_3bar_14              = reshape(dataIn_HVO_3bar_14(:,1),[],Ncycles_HVO_3bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_HVO_3bar_14               = reshape(dataIn_HVO_3bar_14(:,2),[],Ncycles_HVO_3bar_14)*bara;
V_HVO_3bar_14 = CylinderVolume(Ca_HVO_3bar_14(:,iselect),Cyl);


dataIn_HVO_3bar_17          = table2array(readtable(HVO_3bar_17));
[Nrows_HVO_3bar_17,Ncols_HVO_3bar_17]   = size(dataIn_HVO_3bar_17);                    % Determine size of array
NdatapointsperCycle_HVO_3bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_HVO_3bar_17         = Nrows_HVO_3bar_17/NdatapointsperCycle_HVO_3bar_17;       % This must be an integer. If not checkwhat is going on
Ca_HVO_3bar_17              = reshape(dataIn_HVO_3bar_17(:,1),[],Ncycles_HVO_3bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_HVO_3bar_17               = reshape(dataIn_HVO_3bar_17(:,2),[],Ncycles_HVO_3bar_17)*bara;
V_HVO_3bar_17 = CylinderVolume(Ca_HVO_3bar_17(:,iselect),Cyl);



dataIn_HVO_3bar_19          = table2array(readtable(HVO_3bar_19));
[Nrows_HVO_3bar_19,Ncols_HVO_3bar_19]   = size(dataIn_HVO_3bar_19);                    % Determine size of array
NdatapointsperCycle_HVO_3bar_19 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_HVO_3bar_19         = Nrows_HVO_3bar_19/NdatapointsperCycle_HVO_3bar_19;       % This must be an integer. If not checkwhat is going on
Ca_HVO_3bar_19              = reshape(dataIn_HVO_3bar_19(:,1),[],Ncycles_HVO_3bar_19); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_HVO_3bar_19               = reshape(dataIn_HVO_3bar_19(:,2),[],Ncycles_HVO_3bar_19)*bara;
V_HVO_3bar_19 = CylinderVolume(Ca_HVO_3bar_19(:,iselect),Cyl);


dataIn_HVO_3bar_21          = table2array(readtable(HVO_3bar_21));
[Nrows_HVO_3bar_21,Ncols_HVO_3bar_21]   = size(dataIn_HVO_3bar_21);                    % Determine size of array
NdatapointsperCycle_HVO_3bar_21 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_HVO_3bar_21         = Nrows_HVO_3bar_21/NdatapointsperCycle_HVO_3bar_21;       % This must be an integer. If not checkwhat is going on
Ca_HVO_3bar_21              = reshape(dataIn_HVO_3bar_21(:,1),[],Ncycles_HVO_3bar_21); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_HVO_3bar_21               = reshape(dataIn_HVO_3bar_21(:,2),[],Ncycles_HVO_3bar_21)*bara;
V_HVO_3bar_21 = CylinderVolume(Ca_HVO_3bar_21(:,iselect),Cyl);


dataIn_HVO_1point5bar_14          = table2array(readtable(HVO_1point5bar_14));
[Nrows_HVO_1point5bar_14,Ncols_HVO_1point5bar_14]   = size(dataIn_HVO_1point5bar_14);                    % Determine size of array
NdatapointsperCycle_HVO_1point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_HVO_1point5bar_14         = Nrows_HVO_1point5bar_14/NdatapointsperCycle_HVO_1point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_HVO_1point5bar_14              = reshape(dataIn_HVO_1point5bar_14(:,1),[],Ncycles_HVO_1point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_HVO_1point5bar_14               = reshape(dataIn_HVO_1point5bar_14(:,2),[],Ncycles_HVO_1point5bar_14)*bara;
V_HVO_1point5bar_14 = CylinderVolume(Ca_HVO_1point5bar_14(:,iselect),Cyl);


dataIn_HVO_1point5bar_17          = table2array(readtable(HVO_1point5bar_17));
[Nrows_HVO_1point5bar_17,Ncols_HVO_1point5bar_17]   = size(dataIn_HVO_1point5bar_17);                    % Determine size of array
NdatapointsperCycle_HVO_1point5bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_HVO_1point5bar_17         = Nrows_HVO_1point5bar_17/NdatapointsperCycle_HVO_1point5bar_17;       % This must be an integer. If not checkwhat is going on
Ca_HVO_1point5bar_17              = reshape(dataIn_HVO_1point5bar_17(:,1),[],Ncycles_HVO_1point5bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_HVO_1point5bar_17               = reshape(dataIn_HVO_1point5bar_17(:,2),[],Ncycles_HVO_1point5bar_17)*bara;
V_HVO_1point5bar_17 = CylinderVolume(Ca_HVO_1point5bar_17(:,iselect),Cyl);

dataIn_HVO_1point5bar_19          = table2array(readtable(HVO_1point5bar_19));
[Nrows_HVO_1point5bar_19,Ncols_HVO_1point5bar_19]   = size(dataIn_HVO_1point5bar_19);                    % Determine size of array
NdatapointsperCycle_HVO_1point5bar_19 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_HVO_1point5bar_19         = Nrows_HVO_1point5bar_19/NdatapointsperCycle_HVO_1point5bar_19;       % This must be an integer. If not checkwhat is going on
Ca_HVO_1point5bar_19              = reshape(dataIn_HVO_1point5bar_19(:,1),[],Ncycles_HVO_1point5bar_19); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_HVO_1point5bar_19              = reshape(dataIn_HVO_1point5bar_19(:,2),[],Ncycles_HVO_1point5bar_19)*bara;
V_HVO_1point5bar_19 = CylinderVolume(Ca_HVO_1point5bar_19(:,iselect),Cyl);



dataIn_HVO_1point5bar_21          = table2array(readtable(HVO_1point5bar_21));
[Nrows_HVO_1point5bar_21,Ncols_HVO_1point5bar_21]   = size(dataIn_HVO_1point5bar_21);                    % Determine size of array
NdatapointsperCycle_HVO_1point5bar_21 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_HVO_1point5bar_21         = Nrows_HVO_1point5bar_21/NdatapointsperCycle_HVO_1point5bar_21;       % This must be an integer. If not checkwhat is going on
Ca_HVO_1point5bar_21              = reshape(dataIn_HVO_1point5bar_21(:,1),[],Ncycles_HVO_1point5bar_21); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_HVO_1point5bar_21               = reshape(dataIn_HVO_1point5bar_21(:,2),[],Ncycles_HVO_1point5bar_21)*bara;
V_HVO_1point5bar_21 = CylinderVolume(Ca_HVO_1point5bar_17(:,iselect),Cyl);


dataIn_OME12point5_4point5bar_14          = table2array(readtable(OME12point5_4point5bar_14));
[Nrows_OME12point5_4point5bar_14,Ncols_OME12point5_OME_4point5bar_14]   = size(dataIn_OME12point5_4point5bar_14);                    % Determine size of array
NdatapointsperCycle_OME12point5_4point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_4point5bar_14         = Nrows_OME12point5_4point5bar_14/NdatapointsperCycle_OME12point5_4point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_4point5bar_14              = reshape(dataIn_OME12point5_4point5bar_14(:,1),[],Ncycles_OME12point5_4point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_4point5bar_14               = reshape(dataIn_OME12point5_4point5bar_14(:,2),[],Ncycles_OME12point5_4point5bar_14)*bara;
V_OME12point5_4point5bar_14 = CylinderVolume(Ca_OME12point5_4point5bar_14(:,iselect),Cyl);


dataIn_OME12point5_3bar_14          = table2array(readtable(OME12point5_3bar_14));
[Nrows_OME12point5_3bar_14,Ncols_OME12point5_3bar_14]   = size(dataIn_OME12point5_3bar_14);                    % Determine size of array
NdatapointsperCycle_OME12point5_3bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_3bar_14         = Nrows_OME12point5_3bar_14/NdatapointsperCycle_OME12point5_3bar_14;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_3bar_14              = reshape(dataIn_OME12point5_3bar_14(:,1),[],Ncycles_OME12point5_3bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_3bar_14               = reshape(dataIn_OME12point5_3bar_14(:,2),[],Ncycles_OME12point5_3bar_14)*bara;
V_OME12point5_3bar_14 = CylinderVolume(Ca_OME12point5_3bar_14(:,iselect),Cyl);


dataIn_OME12point5_3bar_17          = table2array(readtable(OME12point5_3bar_17));
[Nrows_OME12point5_3bar_17,Ncols_OME12point5_3bar_17]   = size(dataIn_OME12point5_3bar_17);                    % Determine size of array
NdatapointsperCycle_OME12point5_3bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_3bar_17         = Nrows_OME12point5_3bar_17/NdatapointsperCycle_OME12point5_3bar_17;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_3bar_17              = reshape(dataIn_OME12point5_3bar_17(:,1),[],Ncycles_OME12point5_3bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_3bar_17               = reshape(dataIn_OME12point5_3bar_17(:,2),[],Ncycles_OME12point5_3bar_17)*bara; %Pascals
V_OME12point5_3bar_17 = CylinderVolume(Ca_OME12point5_3bar_17(:,iselect),Cyl);


dataIn_OME12point5_1point5bar_14          = table2array(readtable(OME12point5_1point5bar_14));
[Nrows_OME12point5_1point5bar_14,Ncols_OME12point5_1point5bar_14]   = size(dataIn_OME12point5_1point5bar_14);                    % Determine size of array
NdatapointsperCycle_OME12point5_1point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_1point5bar_14         = Nrows_OME12point5_1point5bar_14/NdatapointsperCycle_OME12point5_1point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_1point5bar_14              = reshape(dataIn_OME12point5_1point5bar_14(:,1),[],Ncycles_OME12point5_1point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_1point5bar_14               = reshape(dataIn_OME12point5_1point5bar_14(:,2),[],Ncycles_OME12point5_1point5bar_14)*bara;
V_OME12point5_1point5bar_14 = CylinderVolume(Ca_OME12point5_1point5bar_14(:,iselect),Cyl);


dataIn_OME12point5_1point5bar_17          = table2array(readtable(OME12point5_1point5bar_17));
[Nrows_OME12point5_1point5bar_17,Ncols_OME12point5_1point5bar_17]   = size(dataIn_OME12point5_1point5bar_17);                    % Determine size of array
NdatapointsperCycle_OME12point5_1point5bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_1point5bar_17         = Nrows_OME12point5_1point5bar_17/NdatapointsperCycle_OME12point5_1point5bar_17;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_1point5bar_17              = reshape(dataIn_OME12point5_1point5bar_17(:,1),[],Ncycles_OME12point5_1point5bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_1point5bar_17               = reshape(dataIn_OME12point5_1point5bar_17(:,2),[],Ncycles_OME12point5_1point5bar_17)*bara;
V_OME12point5_1point5bar_17 = CylinderVolume(Ca_OME12point5_1point5bar_17(:,iselect),Cyl);


dataIn_OME12point5_1point5bar_19          = table2array(readtable(OME12point5_1point5bar_19));
[Nrows_OME12point5_1point5bar_19,Ncols_OME12point5_1point5bar_19]   = size(dataIn_OME12point5_1point5bar_19);                    % Determine size of array
NdatapointsperCycle_OME12point5_1point5bar_19 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_1point5bar_19         = Nrows_OME12point5_1point5bar_19/NdatapointsperCycle_OME12point5_1point5bar_19;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_1point5bar_19              = reshape(dataIn_OME12point5_1point5bar_19(:,1),[],Ncycles_OME12point5_1point5bar_19); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_1point5bar_19               = reshape(dataIn_OME12point5_1point5bar_19(:,2),[],Ncycles_OME12point5_1point5bar_19)*bara;
V_OME12point5_1point5bar_19 = CylinderVolume(Ca_OME12point5_1point5bar_19(:,iselect),Cyl);


dataIn_OME12point5_1point5bar_21          = table2array(readtable(OME12point5_1point5bar_21));
[Nrows_OME12point5_1point5bar_21,Ncols_OME12point5_1point5bar_21]   = size(dataIn_OME12point5_1point5bar_21);                    % Determine size of array
NdatapointsperCycle_OME12point5_1point5bar_21 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME12point5_1point5bar_21         = Nrows_OME12point5_1point5bar_21/NdatapointsperCycle_OME12point5_1point5bar_21;       % This must be an integer. If not checkwhat is going on
Ca_OME12point5_1point5bar_21              = reshape(dataIn_OME12point5_1point5bar_21(:,1),[],Ncycles_OME12point5_1point5bar_21); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME12point5_1point5bar_21               = reshape(dataIn_OME12point5_1point5bar_21(:,2),[],Ncycles_OME12point5_1point5bar_21)*bara;
V_OME12point5_1point5bar_21 = CylinderVolume(Ca_OME12point5_1point5bar_19(:,iselect),Cyl);


dataIn_OME25_4point5bar_14          = table2array(readtable(OME25_4point5bar_14));
[Nrows_OME25_4point5bar_14,Ncols_OME25_OME_4point5bar_14]   = size(dataIn_OME25_4point5bar_14);                    % Determine size of array
NdatapointsperCycle_OME25_4point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_4point5bar_14         = Nrows_OME25_4point5bar_14/NdatapointsperCycle_OME25_4point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_OME25_4point5bar_14              = reshape(dataIn_OME25_4point5bar_14(:,1),[],Ncycles_OME25_4point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_4point5bar_14               = reshape(dataIn_OME25_4point5bar_14(:,2),[],Ncycles_OME25_4point5bar_14)*bara;
V_OME25_4point5bar_14 = CylinderVolume(Ca_OME25_4point5bar_14(:,iselect),Cyl);


dataIn_OME25_4point5bar_17          = table2array(readtable(OME25_4point5bar_17));
[Nrows_OME25_4point5bar_17,Ncols_OME25_OME_4point5bar_17]   = size(dataIn_OME25_4point5bar_17);                    % Determine size of array
NdatapointsperCycle_OME25_4point5bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_4point5bar_17         = Nrows_OME25_4point5bar_17/NdatapointsperCycle_OME25_4point5bar_17;       % This must be an integer. If not checkwhat is going on
Ca_OME25_4point5bar_17              = reshape(dataIn_OME25_4point5bar_17(:,1),[],Ncycles_OME25_4point5bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_4point5bar_17               = reshape(dataIn_OME25_4point5bar_17(:,2),[],Ncycles_OME25_4point5bar_17)*bara;
V_OME25_4point5bar_17 = CylinderVolume(Ca_OME25_4point5bar_17(:,iselect),Cyl);


dataIn_OME25_3bar_14          = table2array(readtable(OME25_3bar_14));
[Nrows_OME25_3bar_14,Ncols_OME25_3bar_14]   = size(dataIn_OME25_3bar_14);                    % Determine size of array
NdatapointsperCycle_OME25_3bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_3bar_14         = Nrows_OME25_3bar_14/NdatapointsperCycle_OME25_3bar_14;       % This must be an integer. If not checkwhat is going on
Ca_OME25_3bar_14              = reshape(dataIn_OME25_3bar_14(:,1),[],Ncycles_OME25_3bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_3bar_14               = reshape(dataIn_OME25_3bar_14(:,2),[],Ncycles_OME25_3bar_14)*bara;
V_OME25_3bar_14 = CylinderVolume(Ca_OME25_3bar_14(:,iselect),Cyl);


dataIn_OME25_3bar_17          = table2array(readtable(OME25_3bar_17));
[Nrows_OME25_3bar_17,Ncols_OME25_3bar_17]   = size(dataIn_OME25_3bar_17);                    % Determine size of array
NdatapointsperCycle_OME25_3bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_3bar_17         = Nrows_OME25_3bar_17/NdatapointsperCycle_OME25_3bar_17;       % This must be an integer. If not checkwhat is going on
Ca_OME25_3bar_17              = reshape(dataIn_OME25_3bar_17(:,1),[],Ncycles_OME25_3bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_3bar_17               = reshape(dataIn_OME25_3bar_17(:,2),[],Ncycles_OME25_3bar_17)*bara; %Pascals
V_OME25_3bar_17 = CylinderVolume(Ca_OME25_3bar_17(:,iselect),Cyl);


dataIn_OME25_3bar_19          = table2array(readtable(OME25_3bar_19));
[Nrows_OME25_3bar_19,Ncols_OME25_3bar_19]   = size(dataIn_OME25_3bar_19);                    % Determine size of array
NdatapointsperCycle_OME25_3bar_19 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_3bar_19         = Nrows_OME25_3bar_19/NdatapointsperCycle_OME25_3bar_19;       % This must be an integer. If not checkwhat is going on
Ca_OME25_3bar_19              = reshape(dataIn_OME25_3bar_19(:,1),[],Ncycles_OME25_3bar_19); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_3bar_19               = reshape(dataIn_OME25_3bar_19(:,2),[],Ncycles_OME25_3bar_19)*bara; %Pascals
V_OME25_3bar_19 = CylinderVolume(Ca_OME25_3bar_19(:,iselect),Cyl);


dataIn_OME25_3bar_21          = table2array(readtable(OME25_3bar_21));
[Nrows_OME25_3bar_21,Ncols_OME25_3bar_21]   = size(dataIn_OME25_3bar_21);                    % Determine size of array
NdatapointsperCycle_OME25_3bar_21 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_3bar_21         = Nrows_OME25_3bar_21/NdatapointsperCycle_OME25_3bar_21;       % This must be an integer. If not checkwhat is going on
Ca_OME25_3bar_21              = reshape(dataIn_OME25_3bar_21(:,1),[],Ncycles_OME25_3bar_21); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_3bar_21               = reshape(dataIn_OME25_3bar_21(:,2),[],Ncycles_OME25_3bar_21)*bara; %Pascals
V_OME25_3bar_21 = CylinderVolume(Ca_OME25_3bar_21(:,iselect),Cyl);


dataIn_OME25_1point5bar_14          = table2array(readtable(OME25_1point5bar_14));
[Nrows_OME25_1point5bar_14,Ncols_OME25_1point5bar_14]   = size(dataIn_OME25_1point5bar_14);                    % Determine size of array
NdatapointsperCycle_OME25_1point5bar_14 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_1point5bar_14         = Nrows_OME25_1point5bar_14/NdatapointsperCycle_OME25_1point5bar_14;       % This must be an integer. If not checkwhat is going on
Ca_OME25_1point5bar_14              = reshape(dataIn_OME25_1point5bar_14(:,1),[],Ncycles_OME25_1point5bar_14); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_1point5bar_14               = reshape(dataIn_OME25_1point5bar_14(:,2),[],Ncycles_OME25_1point5bar_14)*bara;
V_OME25_1point5bar_14 = CylinderVolume(Ca_OME25_1point5bar_14(:,iselect),Cyl);


dataIn_OME25_1point5bar_17          = table2array(readtable(OME25_1point5bar_17));
[Nrows_OME25_1point5bar_17,Ncols_OME25_1point5bar_17]   = size(dataIn_OME25_1point5bar_17);                    % Determine size of array
NdatapointsperCycle_OME25_1point5bar_17 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_1point5bar_17         = Nrows_OME25_1point5bar_17/NdatapointsperCycle_OME25_1point5bar_17;       % This must be an integer. If not checkwhat is going on
Ca_OME25_1point5bar_17              = reshape(dataIn_OME25_1point5bar_17(:,1),[],Ncycles_OME25_1point5bar_17); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_1point5bar_17               = reshape(dataIn_OME25_1point5bar_17(:,2),[],Ncycles_OME25_1point5bar_17)*bara;
V_OME25_1point5bar_17 = CylinderVolume(Ca_OME25_1point5bar_17(:,iselect),Cyl);


dataIn_OME25_1point5bar_19          = table2array(readtable(OME25_1point5bar_19));
[Nrows_OME25_1point5bar_19,Ncols_OME25_1point5bar_19]   = size(dataIn_OME25_1point5bar_19);                    % Determine size of array
NdatapointsperCycle_OME25_1point5bar_19 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_1point5bar_19         = Nrows_OME25_1point5bar_19/NdatapointsperCycle_OME25_1point5bar_19;       % This must be an integer. If not checkwhat is going on
Ca_OME25_1point5bar_19              = reshape(dataIn_OME25_1point5bar_19(:,1),[],Ncycles_OME25_1point5bar_19); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_1point5bar_19               = reshape(dataIn_OME25_1point5bar_19(:,2),[],Ncycles_OME25_1point5bar_19)*bara;
V_OME25_1point5bar_19 = CylinderVolume(Ca_OME25_1point5bar_19(:,iselect),Cyl);


dataIn_OME25_1point5bar_21          = table2array(readtable(OME25_1point5bar_21));
[Nrows_OME25_1point5bar_21,Ncols_OME25_1point5bar_21]   = size(dataIn_OME25_1point5bar_21);                    % Determine size of array
NdatapointsperCycle_OME25_1point5bar_21 = 720/0.2;                     % Nrows is a multitude of NdatapointsperCycle
Ncycles_OME25_1point5bar_21         = Nrows_OME25_1point5bar_21/NdatapointsperCycle_OME25_1point5bar_21;       % This must be an integer. If not checkwhat is going on
Ca_OME25_1point5bar_21              = reshape(dataIn_OME25_1point5bar_21(:,1),[],Ncycles_OME25_1point5bar_21); % Both p and Ca are now matrices of size (NCa,Ncycles)
p_OME25_1point5bar_21               = reshape(dataIn_OME25_1point5bar_21(:,2),[],Ncycles_OME25_1point5bar_21)*bara;
V_OME25_1point5bar_21 = CylinderVolume(Ca_OME25_1point5bar_19(:,iselect),Cyl);



set(0,'DefaultFigureVisible','on');



%% CA diagrams

%CA 4.5 bar 14

figure;
plot(Ca_diesel_4point5bar_14(:,iselect),p_diesel_4point5bar_14(:,iselect)/bara, "DisplayName", "Diesel");
hold on
plot(Ca_HVO_4point5bar_14(:,iselect),p_HVO_4point5bar_14(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(Ca_OME12point5_4point5bar_14(:,iselect),p_OME12point5_4point5bar_14(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(Ca_OME25_4point5bar_14(:,iselect),p_OME25_4point5bar_14(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 4.5 bar 14');
legend 



%CA 4.5 bar 17

figure;
plot(Ca_HVO_4point5bar_17(:,iselect),p_HVO_4point5bar_17(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(Ca_OME25_4point5bar_17(:,iselect),p_OME25_4point5bar_17(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 4.5 bar 17');
legend 



%CA 4.5 bar 19


figure;
plot(Ca_HVO_4point5bar_19(:,iselect),p_HVO_4point5bar_19(:,iselect)/bara, "DisplayName", "HVO");
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 4.5 bar 19');
legend 



%CA 3.0 bar 14


figure;
plot(Ca_diesel_3bar_14(:,iselect),p_diesel_3bar_14(:,iselect)/bara, "DisplayName", "Diesel");
hold on
plot(Ca_HVO_3bar_14(:,iselect),p_HVO_3bar_14(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(Ca_OME12point5_3bar_14(:,iselect),p_OME12point5_3bar_14(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(Ca_OME25_3bar_14(:,iselect),p_OME25_3bar_14(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3.0 bar 14');
legend 


%CA 3.0 bar 17

figure;
plot(Ca_HVO_3bar_17(:,iselect),p_HVO_3bar_17(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(Ca_OME12point5_3bar_17(:,iselect),p_OME12point5_3bar_17(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(Ca_OME25_3bar_17(:,iselect),p_OME25_3bar_17(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3.0 bar 17');
legend 



%CA 3.0 bar 19


figure;
plot(Ca_HVO_3bar_19(:,iselect),p_HVO_3bar_19(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(Ca_OME25_3bar_19(:,iselect),p_OME25_3bar_19(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3.0 bar 19');
legend 


%CA 3.0 bar 21

figure;
plot(Ca_HVO_3bar_21(:,iselect),p_HVO_3bar_21(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(Ca_OME25_3bar_21(:,iselect),p_OME25_3bar_21(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 3.0 bar 21');
legend 



%CA 1.5 bar 14


figure;
plot(Ca_diesel_1point5bar_14(:,iselect),p_diesel_1point5bar_14(:,iselect)/bara, "DisplayName", "Diesel");
hold on
plot(Ca_HVO_1point5bar_14(:,iselect),p_HVO_1point5bar_14(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(Ca_OME12point5_1point5bar_14(:,iselect),p_OME12point5_1point5bar_14(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(Ca_OME25_1point5bar_14(:,iselect),p_OME25_1point5bar_14(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 14');
legend 



%CA 1.5 bar 17

figure;
plot(Ca_diesel_1point5bar_17(:,iselect),p_diesel_1point5bar_17(:,iselect)/bara, "DisplayName", "Diesel");
hold on
plot(Ca_HVO_1point5bar_17(:,iselect),p_HVO_1point5bar_17(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(Ca_OME12point5_1point5bar_17(:,iselect),p_OME12point5_1point5bar_17(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(Ca_OME25_1point5bar_17(:,iselect),p_OME25_1point5bar_17(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 17');
legend 



%CA 1.5 bar 19

figure;
plot(Ca_diesel_1point5bar_19(:,iselect),p_diesel_1point5bar_19(:,iselect)/bara, "DisplayName", "Diesel");
hold on
plot(Ca_HVO_1point5bar_19(:,iselect),p_HVO_1point5bar_19(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(Ca_OME12point5_1point5bar_19(:,iselect),p_OME12point5_1point5bar_19(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(Ca_OME25_1point5bar_19(:,iselect),p_OME25_1point5bar_19(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 19');
legend 



%CA 1.5 bar 21

figure;
plot(Ca_diesel_1point5bar_21(:,iselect),p_diesel_1point5bar_21(:,iselect)/bara, "DisplayName", "Diesel");
hold on
plot(Ca_HVO_1point5bar_21(:,iselect),p_HVO_1point5bar_21(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(Ca_OME12point5_1point5bar_21(:,iselect),p_OME12point5_1point5bar_21(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(Ca_OME25_1point5bar_21(:,iselect),p_OME25_1point5bar_21(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Crank angle [deg]'); ylabel('Pressure [bar]');
grid on; title('Crankshaft angle 1.5 bar 21');
legend 



%% PV diagrams

%PV 4.5 bar 14
figure;
plot(V_diesel_4point5bar_14/dm^3, p_diesel_4point5bar_14(:,iselect)/bara, "DisplayName", "Diesel");
hold on
plot(V_HVO_4point5bar_14/dm^3, p_HVO_4point5bar_14(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(V_OME12point5_4point5bar_14/dm^3, p_OME12point5_4point5bar_14(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(V_OME25_4point5bar_14/dm^3, p_OME25_4point5bar_14(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Volume [dm^3]'); ylabel('Pressure [bar]');
grid on; title('PV diagram 4.5 bar 14');
legend


%PV 4.5 bar 17

figure;
plot(V_HVO_4point5bar_17/dm^3, p_HVO_4point5bar_17(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(V_OME25_4point5bar_17/dm^3, p_OME25_4point5bar_17(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Volume [dm^3]'); ylabel('Pressure [bar]');
grid on; title('PV diagram 4.5 bar 17');
legend




%PV 4.5 bar 19


figure;
plot(V_HVO_4point5bar_19/dm^3, p_HVO_4point5bar_19(:,iselect)/bara, "DisplayName", "HVO");
hold on
xlabel('Volume [dm^3]'); ylabel('Pressure [bar]');
grid on; title('PV diagram 4.5 bar 19');
legend



%PV 3.0 bar 14
figure;
plot(V_diesel_3bar_14/dm^3, p_diesel_3bar_14(:,iselect)/bara, "DisplayName", "Diesel");
hold on
plot(V_HVO_3bar_14/dm^3, p_HVO_3bar_14(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(V_OME12point5_3bar_14/dm^3, p_OME12point5_3bar_14(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(V_OME25_3bar_14/dm^3, p_OME25_3bar_14(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Volume [dm^3]'); ylabel('Pressure [bar]');
grid on; title('PV diagram 3.0 bar 14');
legend


%PV 3.0 bar 17

figure;
plot(V_HVO_3bar_17/dm^3, p_HVO_3bar_17(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(V_OME12point5_3bar_17/dm^3, p_OME12point5_3bar_17(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(V_OME25_3bar_17/dm^3, p_OME25_3bar_17(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Volume [dm^3]'); ylabel('Pressure [bar]');
grid on; title('PV diagram 3.0 bar 17');
legend

%PV 3.0 bar 19

figure;
plot(V_HVO_3bar_19/dm^3, p_HVO_3bar_19(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(V_OME25_3bar_19/dm^3, p_OME25_3bar_19(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Volume [dm^3]'); ylabel('Pressure [bar]');
grid on; title('PV diagram 3.0 bar 19');
legend

%PV 3.0 bar 21
figure;
plot(V_HVO_3bar_21/dm^3, p_HVO_3bar_21(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(V_OME25_3bar_21/dm^3, p_OME25_3bar_21(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Volume [dm^3]'); ylabel('Pressure [bar]');
grid on; title('PV diagram 3.0 bar 21');
legend



%PV 1.5 bar 14
figure;
plot(V_diesel_1point5bar_14/dm^3, p_diesel_1point5bar_14(:,iselect)/bara, "DisplayName", "Diesel");
hold on
plot(V_HVO_1point5bar_14/dm^3, p_HVO_1point5bar_14(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(V_OME12point5_1point5bar_14/dm^3, p_OME12point5_1point5bar_14(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(V_OME25_1point5bar_14/dm^3, p_OME25_1point5bar_14(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Volume [dm^3]'); ylabel('Pressure [bar]');
grid on; title('PV diagram 1.5 bar 14');
legend


%PV 1.5 bar 17

figure;
plot(V_diesel_1point5bar_17/dm^3, p_diesel_1point5bar_17(:,iselect)/bara, "DisplayName", "Diesel");
hold on
plot(V_HVO_1point5bar_17/dm^3, p_HVO_1point5bar_17(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(V_OME12point5_1point5bar_17/dm^3, p_OME12point5_1point5bar_17(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(V_OME25_1point5bar_17/dm^3, p_OME25_1point5bar_17(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Volume [dm^3]'); ylabel('Pressure [bar]');
grid on; title('PV diagram 1.5 bar 17');
legend



%PV 1.5 bar 19
figure;
plot(V_diesel_1point5bar_19/dm^3, p_diesel_1point5bar_19(:,iselect)/bara, "DisplayName", "Diesel");
hold on
plot(V_HVO_1point5bar_19/dm^3, p_HVO_1point5bar_19(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(V_OME12point5_1point5bar_19/dm^3, p_OME12point5_1point5bar_19(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(V_OME25_1point5bar_19/dm^3, p_OME25_1point5bar_19(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Volume [dm^3]'); ylabel('Pressure [bar]');
grid on; title('PV diagram 1.5 bar 19');
legend




%PV 1.5 bar 21
figure;
plot(V_diesel_1point5bar_21/dm^3, p_diesel_1point5bar_21(:,iselect)/bara, "DisplayName", "Diesel");
hold on
plot(V_HVO_1point5bar_21/dm^3, p_HVO_1point5bar_21(:,iselect)/bara, "DisplayName", "HVO");
hold on
plot(V_OME12point5_1point5bar_21/dm^3, p_OME12point5_1point5bar_21(:,iselect)/bara, "DisplayName", "OME12.5");
hold on
plot(V_OME25_1point5bar_21/dm^3, p_OME25_1point5bar_21(:,iselect)/bara, "DisplayName", "OME25");
xlabel('Volume [dm^3]'); ylabel('Pressure [bar]');
grid on; title('PV diagram 1.5 bar 21');
legend
  



% clear 
% clc
clear all

Tsim=2;
Tfault=1;

%% System Data
Ts=10e-6;
ws=1;
fb=50;
fsw=5e3; % Switching Frequency (Hz)
wb=2*pi*fb;
Vbase1=690;
Vbase2=161e3;
Mvabase = 100; %for load flow (MVA)
Sn=Mvabase*1e6;
Sdfig=2; %Turbine capacity (MVA)
ngen=50;
Com_level=0.3; %compensation level
% Com_level = 0.4;
Com_level2=0.3; %0.52-0.55 --> slow unstable SSR
Pdfig=0.35; %DFIG output
% Qdfig=0;

sysdata.ngen=ngen;
sysdata.Mvabase=Mvabase;
sysdata.Sdfig=Sdfig;

%Basis for primary-side
Isbase1=Sn/(sqrt(3)*Vbase1);
Psibase1=(Vbase1/sqrt(3))/wb;
Zbase1=(Vbase1/sqrt(3))/Isbase1;
Lbase1=Zbase1/wb;
Cbase1=1/(wb*Zbase1);

%Basis for secondary-side
Isbase2=Sn/(sqrt(3)*Vbase2);
Psibase2=(Vbase2/sqrt(3))/wb;
Zbase2=(Vbase2/sqrt(3))/Isbase2;
Lbase2=Zbase2/wb;
Cbase2=1/(wb*Zbase2);

Vdc_conv = 800;

%% GFL Filter Base Value
Sb=Sn;
wb=2*pi*fb;
wsw=2*pi*fsw;
Vb=Vbase2;              % Converter V base
Ib=Sb/(sqrt(3)*Vb);     % Converter I base
Zb=Vb^2/Sb;             % Converter Z base
Lb=Zb/wb;               % Converter L base
Cb=1/(Zb*wb);           % Converter C base

%% GFL Line 1 Calculation
Imax=sqrt(2/3)*Sn/Vb;
DImax=Imax/10;
Lc=Vdc_conv/(6*DImax*fsw);
if Lc>0.2*Lb
    Lc=0.2*Lb;
elseif Lc<0.1*Lb
    Lc=0.1*Lb;
end
Lc_pu=Lc/Lb;
Rc =1.0000e-05;
Rc_pu = Rc/Zb;

%% C Selection
Cf_pu=0.02;
Cf=Cf_pu*Cb;

%% GFM L2 Calculation
Xc2Xg_ratio=0.5;
% Xc2Xg_ratio=5;
L2=1/(Xc2Xg_ratio*Cf*(wsw^2));
L2_pu=L2/Lb;

%% Frequency Check

Lres=(Lc*L2)/(Lc+L2);
wres=1/sqrt(Lres*Cf);
if (10*wb<wres<0.5*wsw)
    disp("True");
    disp('10*wb<wres<0.5*wsw')
    text=num2str(10*wb,2)+"<"+num2str(wres,2)+"<"+num2str(0.5*wsw,2)+"\n";
    fprintf(text)
end

%% Rf Calculation
Rf=1/(3*Cf*wres);
Rf_pu=Rf/Zb;

%% Network Initialization and Load Flow Parameters
% Shunt Variables for LCL Filter (C)
Zcf=Rf-1i*(1/(2*pi*fb*Cf));
Ycf=1/Zcf;
Ypu=Ycf*Zb;

% Shunt Variables for Bus 3 Line
Zc3 = Zcf;
C3_pu = Cf_pu;
C3 = C3_pu*Cb;
R3 = Rf;
R3_pu = Rf_pu;
Ypu3 = Ypu;

%Shunt Variables for Bus 6 Line
Zc6 = Zcf;
C6_pu = Cf_pu;
C6 = C6_pu*Cb;
R6 = Rf;
R6_pu = Rf_pu;
Ypu6 = Ypu;


%% Perform pre-load-step Loadflow
Loadflow_Data
DFIG_Data

tol = 1e-12;iter_max = 1000; vmin = 0.5; vmax = 1.5; acc = 1.0;
display='y';flag = 2;
cd load_flow
[bus_sol,line_sol,line_flow]=loadflow_facts(bus,line,tol,iter_max,acc,display,flag);
Y = find_Ybus(bus_sol,line_sol);
cd ..

deg_rad = pi/180.0;
Network_Init
%% Loadflow Results

% Voltage Results
V = bus_sol(:,2);       % Voltage Magnitude
theta = bus_sol(:,3)*deg_rad;
V0 = V.*exp(1i*theta);
Vref = V(3,1);
Vpcc = V0(3,1);
Vconv = V0(4,1);
Vlcl = V0(5,1);
Vgrid = V0(6,1);

% Bus 3 Shunt Initialization
Icpcc=-Vpcc*Ypu3;
Vc3 = Vpcc+Icpcc*R3_pu;

% Bus 6 Shunt Initialization
Ic6 = -Vgrid*Ypu6;
Vc6 = Vgrid + Ic6*R6_pu;

% Load 1 Initialization
YL=diag((bus(:,6)-1i*bus(:,7))./V.^2);%Constant Impedence Load model
Zload_pu = inv(YL(3,3));
I_load = Vpcc/Zload_pu;

% Line Current Initialization
Igrid=(Vpcc-Vgrid)/(1i*L2_pu);

% Load 2 Initializatoin
Zload2_pu = inv(YL(6,6));
I_load_2 = Vgrid/Zload2_pu;


%% Initialize DFIG and Inverter
DFIG_Init
GFL_init

%% PLL
kp_PLL = 60;
ki_PLL = 1400;

%% Perform post-load-step Loadflow
% 
% tol = 1e-12;iter_max = 1000; vmin = 0.5; vmax = 1.5; acc = 1.0;
% display='y';flag = 2;
% cd load_flow
% [bus_sol2,line_sol2,line_flow2]=loadflow_facts(bus2,line,tol,iter_max,acc,display,flag);
% Y2 = find_Ybus(bus_sol2,line_sol2);
% cd ..
% 
% deg_rad = pi/180.0;

%% Post-Step Loadflow Results
% 
% % Voltage Results
% Vnew = bus_sol2(:,2);       % Voltage Magnitude
% theta_new = bus_sol2(:,3)*deg_rad;
% V0_new = Vnew.*exp(1i*theta_new);
% Vref_new = Vnew(3,1);
% Vpcc_new = V0_new(3,1);
% Vconv_new = V0_new(4,1);
% Vlcl_new = V0_new(5,1);
% Vgrid_new = V0_new(6,1);
% % 
% % % % Bus 3 Shunt Initialization
% % % Icpcc=-Vpcc*Ypu3;
% % % Vc3 = Vpcc+Icpcc*R3_pu;
% % % 
% % % % Bus 6 Shunt Initialization
% % % Ic6 = -Vgrid*Ypu6;
% % % Vc6 = Vgrid + Ic6*R6_pu;
% % 
% % Load 1 Initialization
% YLnew=diag((bus2(:,6)-1i*bus2(:,7))./Vnew.^2);%Constant Impedence Load model
% Zloadnew_pu = inv(YLnew(3,3));
% I_load_new = Vpcc_new/Zloadnew_pu;
% 
% % Line Current Initialization
% Igrid_new=(Vpcc_new-Vgrid_new)/(1i*L2_pu);
% 
% % Load 2 Initialization
% Zload2new_pu = inv(YLnew(6,6));
% I_load_2_new = Vgrid_new/Zload2new_pu;
% 
% Pref2 = -line_flow2(3,4);
% Qref2 = -line_flow2(3,5);

%% 

% %% Steady-state check
% disp('Generator')
% steady_dfig
% 
% disp('Drive-train')
% steady_shaft
% 
% disp('GSC filter')
% steady_gsc
% 
% disp('line')
% steady_line
% 
% disp('Vs')
% steady_Vs

%% Small signal analysis
% [A,B,C,D]=linmod('DFIG_dq');
% [siz,x0,aa_state]=DFIG_dq([],[],[],0);
% [eigen,damp,freq,par,aa_infosum]=cal_modal(A,aa_state);
% idx=find(real(eigen>=0));
% format longG 
% eigen
% 
% fname1='aa_full.txt';
% foutput=fopen(fname1,'w');
% fprintf(foutput,'%6.150s\n','---------------------------------------------------------------------------------------------------------------------------------------------------------------------------');
% fprintf(foutput,'%5.5s  %10.15s %30.15s %25.15s %20.15s %20.15s\n','|','Eigenvalues','Frequency','Damping','Participation','States');
% fprintf(foutput,'%6.150s\n','---------------------------------------------------------------------------------------------------------------------------------------------------------------------------');
% for ii=1:length(aa_infosum)
% fprintf(foutput,' %5.5s %6.30s %5.5s %6.10f %5.5s%6.10f %5.5s %10.6f %5.5s %20.70s\n','|',num2str(aa_infosum{ii,1}),'|',abs(imag(aa_infosum{ii,1})/(2*pi)),'|',(-real(aa_infosum{ii,1})*100)./abs(aa_infosum{ii,1}),'|',aa_infosum{ii,2},'|',aa_infosum{ii,3}); 
% end
% 
% figure;
% plot(real(eigen), imag(eigen), 'x', 'MarkerSize', 10, 'LineWidth', 2);
% grid on;
% xlabel('Real Part');
% ylabel('Imaginary Part');
% title('Eigenvalue Plot');
% xline(0, '--k'); % Vertical line at the imaginary axis
% yline(0, '--k'); % Horizontal line at the real axis




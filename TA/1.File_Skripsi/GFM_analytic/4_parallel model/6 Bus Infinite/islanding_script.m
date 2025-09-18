clear;
clc;
%% Known Values
VLL_n = 380;      % Nominal RMS phase-to-phase Line Voltage (V)
fn = 50;          % Nominal frequency (Hz)
fsw = 1e4;        % Switching Frequency (Hz)
Sn = 75e3;        % Nominal Apparent Power (VA)
Vdc = 800;        % DC Voltage (V)
Ts = 5e-5;        % Sampling Time (s)
%% incase need default GFL config : 
% VLL_n=380;      % Nominal RMS phase to phase Line Voltage (V) 
% fn=50;          % Nominal frequency (Hz)
% fsw=5e3;        % Swintching Frequency (Hz)
% Sn=25e3;        % Nominal Appearant Power (VA)
% Vdc=800;
% Ts=5e-6;
%% Calculate Base Values
Sb  = Sn;
Vb  = VLL_n;
wb  = 2 * pi * fn;
wsw = 2 * pi * fsw;
Zb  = (Vb^2) / Sb;
Ib  = Sb / (Vb * sqrt(3));
Lb  = Zb / wb;
Cb  = 1 / (Zb * wb);

%% Calculate Lc
Imax  = sqrt(2) * Ib;
DImax = Imax / 10;
Lc    = Vdc / (6 * DImax * fsw);          % Inductance (H) 
Lc_pu = Lc / Lb;                          % Per-unit inductance
%% Calculate Cf
Cf_pu = 0.05;
Cf    = Cf_pu * Cb;                       % Capacitance (F)
%% Calculate Lg
Xc2Xg_ratio = 0.05;
Lg    = 1 / (Xc2Xg_ratio * Cf * (wsw^2)); % Inductance (H)
Lg = Lg *10;
Lg_pu = Lg / Lb;                          % Per-unit inductance
%% Calculate Resonant Frequency
wres = sqrt((Lc + Lg) / (Lc * Lg * Cf));  % Resonant frequency (rad/s)
%% Calculate Rf
Rf    = 1 / (3 * Cf * wres);              % Resistance (ohms)
Rf_pu = Rf / Zb;                          % Per-unit resistance
%% Calculate Rc
Rc    = 1.0000e-05;
Rc_pu = Rc / Zb;


%% Calculate Choke filter parameters (pu)
X     = Lc_pu + Lg_pu;                    % Choke filter parameters (pu)
wLpu  = X;
%% Calculate Inner Current Control
w0    = 2 * pi * fn; 
L     = X / w0;
s     = tf('s');
plant = 1 / (Rc_pu + L * s);

f_bw  = 150;                               % Desired bandwidth (Hz)
kpi = 2 * pi * f_bw * L;
kii = Rc_pu / L * kpi;

%%  Calculate Inner Voltage Control (Voltage Cascade Loop)
wCpu  = Zb * wb * Cf;                      % Not yet using Cf_pu
wCpu = Cf_pu;
f_bwv = 5;

tVL   = tf(1/(Cf_pu*s)) ;                  % voltage cascade loop transfer function 

% kpv = 0.75;
% kiv = 40;

% kpvd = 0.3; %untuk scr 2.89 lg 29 work untuk droop juga
% kivd = 30;
% 
% kpvq = 0.3; %untuk scr 2.89 lg 29 work untuk droop juga
% kivq = 30;

% kpvd = 0.21; %untuk scr 2.89 lg 29 work untuk droop juga
% kivd = 10;
% 
% kpvq = 0.2;     %untuk scr 2.89 lg 29 work untuk droop juga
% kivq = 15;

%Vref not constant
kpvd = 0.2; 
kivd = 1;

kpvq = 0.2;    
kivq = 1;

% % for static Vpcc reference : 
% kpvd = 0.05; 
% kivd = 0.1;
% 
% kpvq = 0.05;    
% kivq = 0.1;

% % Vref constant
% kpvd = 0.1; 
% kivd =1;
% 
% kpvq = 0.1;    
% kivq = 0.01;


% for static Vpcc reference : 
% kpvd = 0.1; 
% kivd = 0.5;
% 
% kpvq = 0.1;    
% kivq = 20;

H = 0.1;
J = 2*H*Sb/(wb)^2;
kiq = 0.01;       % untuk scr berkurang kiq bertambah, 0.75 per kategori, dari strong, weak ke very weak hanya untuk vsg


% kpv = 0.1;
% kiv = 10;

%1st method
kpv1 = 2 * pi * f_bwv * Cf_pu;  
kiv1 = (1/(Rf_pu*Cf_pu)*kpv1); 

%2nd method
kpv2   = 2 * pi * f_bwv * Cf_pu/Rf_pu;
kiv2   = (Cf_pu/ Rf_pu ) * kpv2;

%3rd method
kpv3 = 2 * 0.707 * Cf * (wsw / 500);
kiv3 = Cf * ((wsw / 500)^2);

% voltage loop transfer function
trc   = 30/(2*fsw);
tVL_  =tf(1/(Rf_pu*Cf_pu*s)*(kpv2+kiv2/s)*(1/(trc*s+1)));
%% Calculate Outer Loop Constrol (Loop Droop)
md = 0.03;
nd = 0.3;
% md = (2 * pi * 50)*0.02 / 1;                 % Droop Active Power Coefficient
% nd =  0.2 / 2;                               % Droop Reactive Power Coefficient
%% load flow
Zr = Rf;
Zc = 1i*(1/(2*pi*fn*Cf));
Zcf=Zr - Zc;
Ycf=1/Zcf;                                   % admitance RC filter
Ypu=Ycf*Zb;                                  % (Gshunt + jBshunt p.u.)
Lg_line_pu = Lg_pu*3.3;

Lg_pu2 = Lg_pu;
XrXg  = 0.3;
Rg_pu = Lg_line_pu*XrXg;
Rg    = Rg_pu *Zb;
XrXg1  = 0.0001;
Rgc_pu = Lg_pu*XrXg1;
Rgc    = Rgc_pu *Zb;
% Power dissipation on shunt component : Pshunt=Gshunt×∣V∣^2 and Q-shunt = Bshunt×∣V∣^2

%************************ BUS DATA STARTS *********************************

% bus data format
% bus: number, voltage(pu), angle(degree), p_gen(pu), q_gen(pu), p_load(pu), q_load(pu),
% G-shunt/Shunt Conductance (pu), B shunt/Shunt Susceptance  (p.u); bus_type
%      bus_type - 1, swing bus
%               - 2, generator bus (PV bus)
%               - 3, load bus (PQ bus)
% ---------------------------------------------------------------------
bus = [...
    01 1.0       0.00   0.1    0.00    0.00   0.00    0.00      0.00       2  999  -999;  % Inverter Bus 1
    02 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu) imag(Ypu)  3  999  -999;  % LCL Filter Bus 1
    03 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu) imag(Ypu)  3  999  -999;  % PCC Bus
    04 1.0       0.00   0.1    0.00    0.00   0.00    0.00      0.00       2  999  -999;  % Inverter Bus 2
    05 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu) imag(Ypu)  3  999  -999;  % LCL Bus 2
    06 1.0       0.00   0.0    0.00    0.00   0.00    0.00      0.00       1  999  -999]; % inf Bus
%************************ BUS DATA ENDS *********************************

%************************ LINE DATA STARTS *******************************
line =[...
    01   2    Rc_pu     Lc_pu     0    1     0;
    02   3    Rgc_pu    Lg_pu     0    1     0;  
    03   5    Rgc_pu    Lg_pu2    0    1     0;
    04   5    Rc_pu     Lc_pu     0    1     0;
    03   6    Rg_pu   Lg_line_pu  0    1     0];

deg_rad  = pi/180.0;                              % degree to radian,
rad_deg  = 180.0/pi;                              % radian to degree.
tol      = 1e-12;
iter_max = 50;
vmin     = 0.5; 
vmax     = 1.3; 
acc      = 1.0;
disply   ='y';
flag     = 2;
svolt    = bus(:,2); stheta = bus(:,3)*deg_rad;
bus_type = round(bus(:,10));

swing_index=find(bus_type==1);
    [bus_sol,line_sol,line_flow,Y1,y,tps,chrg] = ...
        loadflow(bus,line,tol,iter_max,acc,disply,flag);
%%%%%%%%%%%Load Flow End%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Network initialization 
V           = bus_sol(:,2);
theta       = bus_sol(:,3)*deg_rad;
first_theta = theta(1);
V0          = V.*(cos(theta)+ 1i*sin(theta));  % bus 1 converter, bus 2 lcl filter, bus 3 infinite bus
Vref        = V(3,1);

%% Control states intialization
% Voltage components
Vconv1  = V0(1,1);                                % Converter control block initial value 
Vlcl1   = V0(2,1);
Vpcc    = V0(3,1);
Vconv2  = V0(4,1);                                % Converter control block initial value 
Vlcl2   = V0(5,1);
Vinfbus = V0(6,1);

% Current components
% with this If+Ic=Ig
Ic1    = (Vconv1-Vlcl1)/(Rc_pu+1i*Lc_pu);
Ic2    = (Vconv2-Vlcl2)/(Rc_pu+1i*Lc_pu);

Ig1    = (Vlcl1-Vpcc)/(Rgc_pu+1i*Lg_pu);
Ig2    = (Vlcl2-Vpcc)/(Rgc_pu+1i*Lg_pu2);

Iinf  = (Vpcc-Vinfbus)/(Rg_pu+1i*Lg_line_pu);

Icf1   = -Vlcl1*Ypu;
Icf2   = -Vlcl2*Ypu;

Igf    = -Vpcc*Ypu;

Vcf1  = Vlcl1+ Rf_pu*Icf1;                         
Vcf2  = Vlcl2+ Rf_pu*Icf2;      
Vs    = Vpcc + Rf_pu*Igf;


% Converting Associated Variables to Control RF
% Reference angle (pcc bus angle)
theta_ref = theta(3,1); 
% PCC voltage in the rotating reference frame :
Vpcc_c    = Vpcc * exp(-1i*theta_ref); 
% Conv voltage in the rotating reference frame:
Vconv_c1   = Vconv1 * exp(-1i*theta_ref);
Vconv_c2   = Vconv2 * exp(-1i*theta_ref);
% Grid current in the rotating reference frame:
Ig_c1      = Ig1 * exp(-1i*theta_ref); 
Ig_c2      = Ig2 * exp(-1i*theta_ref);            % Initial Value of current that goes to the grid 

% sesi 1
Pref1 = -line_flow(7,4);
Pref2 = -line_flow(3,4);
Qref1 = -line_flow(7,5);
Qref2 = -line_flow(3,5);

Pref1_2 = Pref1z;
Pref2_2 = Pref2;
Qref1_2 = Qref1;
Qref2_2 = Qref2;


md1 = md;
nd1 = nd;

md2 = md1 * Pref2/Pref1;
nd2 = nd1 * Qref2/Qref1;

md2 = md1;
nd2 = nd1;

kfi    = 1;  
fac    = 1;


% outer loop states (GFL)
PsiP1    = real(Ig_c1)-wCpu*imag(Vpcc_c)*fac+imag(Ig_c1)*kfi;                          % (Old GFL)initial value of outer loop GFL (for P and Q)(not used)
PsiP2    = real(Ig_c2)-wCpu*imag(Vpcc_c)*fac+imag(Ig_c2)*kfi; 
PsiV1    = imag(Ig_c1)+wCpu*real(Vpcc_c)*fac+real(Ig_c1)*kfi;
PsiV2    = imag(Ig_c2)+wCpu*real(Vpcc_c)*fac+real(Ig_c2)*kfi;


disp("SCR :: ");
disp(1/abs(Rg_pu+1i*Lg_line_pu));
disp(Lg_pu2);

% inner current loop states
PsiId1=real(Vconv_c1)-real(Vpcc_c)+X*imag(Ig_c1);              % Initial value of Id in the current loop (inside the integrator)
PsiId2=real(Vconv_c2)-real(Vpcc_c)+X*imag(Ig_c2);
PsiIq1=imag(Vconv_c1)-imag(Vpcc_c)-X*real(Ig_c1);              % Initial value of Iq in the current loop (inside the integrator)
PsiIq2=imag(Vconv_c2)-imag(Vpcc_c)-X*real(Ig_c2);  

%% 5) Tampilkan ringkasan hasil ke Command Window
totalsp1 = Pref1 + Pref2;
totalsq1 = Qref1 + Qref2;

totalsp2 = Pref1_2 + Pref2_2;
totalsq2 = Qref1_2 + Qref2_2;

fprintf('\n======= NILAI REFERENSI INVERTER (per-pu atau MW/Mvar) =======\n');
fprintf('                 Sesi-1\t\t\tSesi-2\n');
fprintf('Pref1   : %+8.4f\t\t%+8.4f\n', Pref1 ,Pref1_2);
fprintf('Pref2   : %+8.4f\t\t%+8.4f\n', Pref2 ,Pref2_2);
fprintf('Qref1   : %+8.4f\t\t%+8.4f\n', Qref1 ,Qref1_2);
fprintf('Qref2   : %+8.4f\t\t%+8.4f\n', Qref2 ,Qref2_2);
fprintf('-------------------------------------------------------------\n');
fprintf('TOTAL P : %+8.4f\t\t%+8.4f\n', totalsp1 , totalsp2);
fprintf('TOTAL Q : %+8.4f\t\t%+8.4f\n', totalsq1 , totalsq2);
fprintf('=============================================================\n');


Lg_line_pu2 = 10;
Rg_pu2 = 10;

time_change = 1;



% clear;
% clc;
% %% Known Values
% VLL_n = 380;      % Nominal RMS phase-to-phase Line Voltage (V)
% fn = 50;          % Nominal frequency (Hz)
% fsw = 1e4;        % Switching Frequency (Hz)
% Sn = 75e3;        % Nominal Apparent Power (VA)
% Vdc = 800;        % DC Voltage (V)
% Ts = 5e-5;        % Sampling Time (s)
% %% incase need default GFL config : 
% % VLL_n=380;      % Nominal RMS phase to phase Line Voltage (V) 
% % fn=50;          % Nominal frequency (Hz)
% % fsw=5e3;        % Swintching Frequency (Hz)
% % Sn=25e3;        % Nominal Appearant Power (VA)
% % Vdc=800;
% % Ts=5e-6;
% %% Calculate Base Values
% Sb  = Sn;
% Vb  = VLL_n;
% wb  = 2 * pi * fn;
% wsw = 2 * pi * fsw;
% Zb  = (Vb^2) / Sb;
% Ib  = Sb / (Vb * sqrt(3));
% Lb  = Zb / wb;
% Cb  = 1 / (Zb * wb);
% 
% %% Calculate Lc
% Imax  = sqrt(2) * Ib;
% DImax = Imax / 10;
% Lc    = Vdc / (6 * DImax * fsw);          % Inductance (H) 
% Lc_pu = Lc / Lb;                          % Per-unit inductance
% %% Calculate Cf
% Cf_pu = 0.05;
% Cf    = Cf_pu * Cb;                       % Capacitance (F)
% %% Calculate Lg
% Xc2Xg_ratio = 0.05;
% Lg    = 1 / (Xc2Xg_ratio * Cf * (wsw^2)); % Inductance (H)
% Lg = Lg *10;
% Lg_pu = Lg / Lb;                          % Per-unit inductance
% %% Calculate Resonant Frequency
% wres = sqrt((Lc + Lg) / (Lc * Lg * Cf));  % Resonant frequency (rad/s)
% %% Calculate Rf
% Rf    = 1 / (3 * Cf * wres);              % Resistance (ohms)
% Rf_pu = Rf / Zb;                          % Per-unit resistance
% %% Calculate Rc
% Rc    = 1.0000e-05;
% Rc_pu = Rc / Zb;
% 
% 
% %% Calculate Choke filter parameters (pu)
% X     = Lc_pu + Lg_pu;                    % Choke filter parameters (pu)
% wLpu  = X;
% %% Calculate Inner Current Control
% w0    = 2 * pi * fn; 
% L     = X / w0;
% s     = tf('s');
% plant = 1 / (Rc_pu + L * s);
% 
% f_bw  = 150;                               % Desired bandwidth (Hz)
% kpi = 2 * pi * f_bw * L;
% kii = Rc_pu / L * kpi;
% 
% %%  Calculate Inner Voltage Control (Voltage Cascade Loop)
% wCpu  = Zb * wb * Cf;                      % Not yet using Cf_pu
% wCpu = Cf_pu;
% f_bwv = 5;
% 
% tVL   = tf(1/(Cf_pu*s)) ;                  % voltage cascade loop transfer function 
% 
% % kpv = 0.75;
% % kiv = 40;
% 
% % kpvd = 0.3; %untuk scr 2.89 lg 29 work untuk droop juga
% % kivd = 30;
% % 
% % kpvq = 0.3; %untuk scr 2.89 lg 29 work untuk droop juga
% % kivq = 30;
% 
% % kpvd = 0.21; %untuk scr 2.89 lg 29 work untuk droop juga
% % kivd = 10;
% % 
% % kpvq = 0.2;     %untuk scr 2.89 lg 29 work untuk droop juga
% % kivq = 15;
% 
% %Vref not constant
% kpvd = 0.2; 
% kivd = 1;
% 
% kpvq = 0.2;    
% kivq = 1;
% 
% % for static Vpcc reference : 
% kpvd = 0.05; 
% kivd = 0.1;
% 
% kpvq = 0.05;    
% kivq = 0.1;
% 
% % % Vref constant
% % kpvd = 0.1; 
% % kivd =1;
% % 
% % kpvq = 0.1;    
% % kivq = 0.01;
% 
% 
% % for static Vpcc reference : 
% % kpvd = 0.1; 
% % kivd = 0.5;
% % 
% % kpvq = 0.1;    
% % kivq = 20;
% 
% H = 0.1;
% J = 2*H*Sb/(wb)^2;
% kiq = 0.01;       % untuk scr berkurang kiq bertambah, 0.75 per kategori, dari strong, weak ke very weak hanya untuk vsg
% 
% 
% % kpv = 0.1;
% % kiv = 10;
% 
% %1st method
% kpv1 = 2 * pi * f_bwv * Cf_pu;  
% kiv1 = (1/(Rf_pu*Cf_pu)*kpv1); 
% 
% %2nd method
% kpv2   = 2 * pi * f_bwv * Cf_pu/Rf_pu;
% kiv2   = (Cf_pu/ Rf_pu ) * kpv2;
% 
% %3rd method
% kpv3 = 2 * 0.707 * Cf * (wsw / 500);
% kiv3 = Cf * ((wsw / 500)^2);
% 
% % voltage loop transfer function
% trc   = 30/(2*fsw);
% tVL_  =tf(1/(Rf_pu*Cf_pu*s)*(kpv2+kiv2/s)*(1/(trc*s+1)));
% %% Calculate Outer Loop Constrol (Loop Droop)
% md = 0.03;
% nd = 0.3;
% % md = (2 * pi * 50)*0.02 / 1;                 % Droop Active Power Coefficient
% % nd =  0.2 / 2;                               % Droop Reactive Power Coefficient
% %% load flow
% Zr = Rf;
% Zc = 1i*(1/(2*pi*fn*Cf));
% Zcf=Zr - Zc;
% Ycf=1/Zcf;                                   % admitance RC filter
% Ypu=Ycf*Zb;                                  % (Gshunt + jBshunt p.u.)
% Lg_line_pu = Lg_pu*3.3;
% 
% Lg_pu2 = Lg_pu;
% XrXg  = 0.3;
% Rg_pu = Lg_line_pu*XrXg;
% Rg    = Rg_pu *Zb;
% XrXg1  = 0.0001;
% Rgc_pu = Lg_pu*XrXg1;
% Rgc    = Rgc_pu *Zb;
% % Power dissipation on shunt component : Pshunt=Gshunt×∣V∣^2 and Q-shunt = Bshunt×∣V∣^2
% 
% %************************ BUS DATA STARTS *********************************
% 
% % bus data format
% % bus: number, voltage(pu), angle(degree), p_gen(pu), q_gen(pu), p_load(pu), q_load(pu),
% % G-shunt/Shunt Conductance (pu), B shunt/Shunt Susceptance  (p.u); bus_type
% %      bus_type - 1, swing bus
% %               - 2, generator bus (PV bus)
% %               - 3, load bus (PQ bus)
% % ---------------------------------------------------------------------
% bus = [...
%     01 1.0       0.00   0.1    0.00    0.00   0.00    0.00      0.00       2  999  -999;  % Inverter Bus 1
%     02 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu) imag(Ypu)  3  999  -999;  % LCL Filter Bus 1
%     03 1.0       0.00   0.0    0.00    0.001   0.001    real(Ypu) imag(Ypu)  3  999  -999;  % PCC Bus
%     04 1.0       0.00   0.1    0.00    0.00   0.00    0.00      0.00       2  999  -999;  % Inverter Bus 2
%     05 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu) imag(Ypu)  3  999  -999;  % LCL Bus 2
%     06 1.0       0.00   0.0    0.00    0.00   0.00    0.00      0.00       1  999  -999]; % inf Bus
% %************************ BUS DATA ENDS *********************************
% 
% %************************ LINE DATA STARTS *******************************
% line =[...
%     01   2    Rc_pu     Lc_pu     0    1     0;
%     02   3    Rgc_pu    Lg_pu     0    1     0;  
%     03   5    Rgc_pu    Lg_pu2    0    1     0;
%     04   5    Rc_pu     Lc_pu     0    1     0;
%     03   6    Rg_pu   Lg_line_pu  0    1     0];
% 
% deg_rad  = pi/180.0;                              % degree to radian,
% rad_deg  = 180.0/pi;                              % radian to degree.
% tol      = 1e-12;
% iter_max = 50;
% vmin     = 0.5; 
% vmax     = 1.3; 
% acc      = 1.0;
% disply   ='y';
% flag     = 2;
% svolt    = bus(:,2); stheta = bus(:,3)*deg_rad;
% bus_type = round(bus(:,10));
% 
% swing_index=find(bus_type==1);
%     [bus_sol,line_sol,line_flow,Y1,y,tps,chrg] = ...
%         loadflow(bus,line,tol,iter_max,acc,disply,flag);
% %%%%%%%%%%%Load Flow End%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 
% %% Network initialization 
% V           = bus_sol(:,2);
% theta       = bus_sol(:,3)*deg_rad;
% first_theta = theta(1);
% V0          = V.*(cos(theta)+ 1i*sin(theta));  % bus 1 converter, bus 2 lcl filter, bus 3 infinite bus
% Vref        = V(3,1);
% 
% %% Control states intialization
% % Voltage components
% Vconv1  = V0(1,1);                                % Converter control block initial value 
% Vlcl1   = V0(2,1);
% Vpcc    = V0(3,1);
% Vconv2  = V0(4,1);                                % Converter control block initial value 
% Vlcl2   = V0(5,1);
% Vinfbus = V0(6,1);
% 
% % Current components
% % with this If+Ic=Ig
% Ic1    = (Vconv1-Vlcl1)/(Rc_pu+1i*Lc_pu);
% Ic2    = (Vconv2-Vlcl2)/(Rc_pu+1i*Lc_pu);
% 
% Ig1    = (Vlcl1-Vpcc)/(Rgc_pu+1i*Lg_pu);
% Ig2    = (Vlcl2-Vpcc)/(Rgc_pu+1i*Lg_pu2);
% 
% Iinf  = (Vpcc-Vinfbus)/(Rg_pu+1i*Lg_line_pu);
% 
% Icf1   = -Vlcl1*Ypu;
% Icf2   = -Vlcl2*Ypu;
% 
% Igf    = -Vpcc*Ypu;
% 
% Vcf1  = Vlcl1+ Rf_pu*Icf1;                         
% Vcf2  = Vlcl2+ Rf_pu*Icf2;      
% Vs    = Vpcc + Rf_pu*Igf;
% 
% 
% % Converting Associated Variables to Control RF
% % Reference angle (pcc bus angle)
% theta_ref = theta(3,1); 
% % PCC voltage in the rotating reference frame :
% Vpcc_c    = Vpcc * exp(-1i*theta_ref); 
% % Conv voltage in the rotating reference frame:
% Vconv_c1   = Vconv1 * exp(-1i*theta_ref);
% Vconv_c2   = Vconv2 * exp(-1i*theta_ref);
% % Grid current in the rotating reference frame:
% Ig_c1      = Ig1 * exp(-1i*theta_ref); 
% Ig_c2      = Ig2 * exp(-1i*theta_ref);            % Initial Value of current that goes to the grid 
% 
% % sesi 1
% Pref1 = -line_flow(7,4);
% Pref2 = -line_flow(3,4);
% Qref1 = -line_flow(7,5);
% Qref2 = -line_flow(3,5);
% 
% Pref1_2 = Pref1;
% Pref2_2 = Pref2;
% Qref1_2 = Qref1;
% Qref2_2 = Qref2;
% 
% 
% md1 = md;
% nd1 = nd;
% 
% md2 = md1 * Pref2/Pref1;
% nd2 = nd1 * Qref2/Qref1;
% 
% md2 = md1;
% nd2 = nd1;
% 
% kfi    = 1;  
% fac    = 1;
% 
% YL=diag((bus(:,6)-1i*bus(:,7))./V.^2)    ;%Constant Impedence Load model
% disp(V)
% disp('YL : ');
% disp(YL);
% Zload_pu = inv(YL(3,3));
% I_load = Vpcc/Zload_pu;
% disp(I_load)
% 
% % outer loop states (GFL)
% PsiP1    = real(Ig_c1)-wCpu*imag(Vpcc_c)*fac+imag(Ig_c1)*kfi;                          % (Old GFL)initial value of outer loop GFL (for P and Q)(not used)
% PsiP2    = real(Ig_c2)-wCpu*imag(Vpcc_c)*fac+imag(Ig_c2)*kfi; 
% PsiV1    = imag(Ig_c1)+wCpu*real(Vpcc_c)*fac+real(Ig_c1)*kfi;
% PsiV2    = imag(Ig_c2)+wCpu*real(Vpcc_c)*fac+real(Ig_c2)*kfi;
% 
% 
% disp("SCR :: ");
% disp(1/abs(Rg_pu+1i*Lg_line_pu));
% disp(Lg_pu2);
% 
% % inner current loop states
% PsiId1=real(Vconv_c1)-real(Vpcc_c)+X*imag(Ig_c1);              % Initial value of Id in the current loop (inside the integrator)
% PsiId2=real(Vconv_c2)-real(Vpcc_c)+X*imag(Ig_c2);
% PsiIq1=imag(Vconv_c1)-imag(Vpcc_c)-X*real(Ig_c1);              % Initial value of Iq in the current loop (inside the integrator)
% PsiIq2=imag(Vconv_c2)-imag(Vpcc_c)-X*real(Ig_c2);  
% 
% %% 5) Tampilkan ringkasan hasil ke Command Window
% totalsp1 = Pref1 + Pref2;
% totalsq1 = Qref1 + Qref2;
% 
% totalsp2 = Pref1_2 + Pref2_2;
% totalsq2 = Qref1_2 + Qref2_2;
% 
% fprintf('\n======= NILAI REFERENSI INVERTER (per-pu atau MW/Mvar) =======\n');
% fprintf('                 Sesi-1\t\t\tSesi-2\n');
% fprintf('Pref1   : %+8.4f\t\t%+8.4f\n', Pref1 ,Pref1_2);
% fprintf('Pref2   : %+8.4f\t\t%+8.4f\n', Pref2 ,Pref2_2);
% fprintf('Qref1   : %+8.4f\t\t%+8.4f\n', Qref1 ,Qref1_2);
% fprintf('Qref2   : %+8.4f\t\t%+8.4f\n', Qref2 ,Qref2_2);
% fprintf('-------------------------------------------------------------\n');
% fprintf('TOTAL P : %+8.4f\t\t%+8.4f\n', totalsp1 , totalsp2);
% fprintf('TOTAL Q : %+8.4f\t\t%+8.4f\n', totalsq1 , totalsq2);
% fprintf('=============================================================\n');
% 
% 
% Lg_line_pu2 = 1e3;
% Rg_pu2 = 1e3;
% 
% time_change = 1;




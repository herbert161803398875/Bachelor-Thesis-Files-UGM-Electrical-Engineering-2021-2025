clear;
clc;
%% Known Values
VLL_n = 380;         % Nominal RMS phase-to-phase Line Voltage (V)
fn    = 50;          % Nominal frequency (Hz)
fsw   = 1e4;         % Switching Frequency (Hz)
Sn    = 75e3;        % Nominal Apparent Power (VA)
Vdc   = 800;         % DC Voltage (V)
Ts    = 5e-5;        % Sampling Time (s)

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
Lc    = Vdc / (6 * DImax * fsw);          
Lc_pu = Lc / Lb;                          
%% Calculate Cf
Cf_pu = 0.03;
Cf    = Cf_pu * Cb;                      
%% Calculate Lg Rg
Xc2Xg_ratio = 0.05;
Lgf         = 1 / (Xc2Xg_ratio * Cf * (wsw^2)); 
Lgf_pu      = Lgf/Lb; 

Rgf_pu      = 0;
Rgf         = 0;

Lg_pu       = 0.1; 
Lg          = Lg_pu*Zb;  
Rg_pu       = 0;

XrXg        = 0.0;
Lgrid_pu    = 0.5;
Rgrid_pu    = Lgrid_pu*XrXg;
Rgrid       = Rgrid_pu *Zb;

%% Calculate Resonant Frequency
wres = sqrt((Lc + Lgf) / (Lc * Lgf * Cf));  % Resonant frequency (rad/s)
%% Calculate Rf Filter
Rf    = 1 / (3 * Cf * wres);              
Rf_pu = Rf / Zb;                          
%% Calculate Rc
Rc    = 1.0000e-05;
Rc_pu = Rc / Zb;

%% Calculate shunt
% shunt filter 
Zr  = Rf;
Zc  = 1i*(1/(2*pi*fn*Cf));
Zcf = Zr - Zc;
Ycf = 1/Zcf;                                   
Ypu = Ycf*Zb;                                  


Rs_pu = 0.05;
Cs_pu = 0.1;

Rs = Rf_pu*Zb;
Cs = Cs_pu*Cb;

Zrg  = Rs;
Zcg  = 1i*(1/(2*pi*fn*Cs));
Zcfg = Zrg - Zcg;
Ycfg = 1/Zcfg;                                  
Ypug = Ycfg*Zb; 


Zgrid_pu = Rgrid_pu+1i*Lgrid_pu;
scr      = 1/(abs(Zgrid_pu));
%% load flow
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
    01 1.0       0.00   0.2    0.00    0.00   0.00    0.00       0.00       2  999  -999;  % Inverter Bus 1
    02 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu)  imag(Ypu)  3  999  -999;  % LCL inv 1
    03 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu)  imag(Ypu)  3  999  -999;  % PCC inv 1
    04 1.0       0.00   0.2    0.00    0.00   0.00    0.00       0.00       2  999  -999;  % Inverter Bus 2
    05 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu)  imag(Ypu)  3  999  -999;  % LCL inv 2 
    06 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu)  imag(Ypu)  3  999  -999;  % PCC Bus 2
    07 1.0       0.00   0.0    0.00    0.60   0.20    real(Ypug) imag(Ypug) 3  999  -999;  % POC
    08 1.0       0.00   0.0    0.00    0.00   0.00    0.00       0.00       1  999  -999]; % inf Bus
%************************ BUS DATA ENDS *********************************

%************************ LINE DATA STARTS *******************************
line =[...
    01   2    Rc_pu     Lc_pu     0    1     0;
    02   3    Rgf_pu    Lgf_pu    0    1     0;  
    03   7    Rg_pu     Lg_pu     0    1     0;
    04   5    Rc_pu     Lc_pu     0    1     0;
    05   6    Rgf_pu    Lgf_pu    0    1     0;
    06   7    Rg_pu     Lg_pu     0    1     0;
    07   8    Rgrid_pu  Lgrid_pu  0    1     0];

deg_rad  = pi/180.0;                              % degree to radian,
rad_deg  = 180.0/pi;                              % radian to degree.
tol      = 1e-12;
iter_max = 1000;
vmin     = 0.5; 
vmax     = 1.5; 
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
V0          = V.*(cos(theta)+ 1i*sin(theta));  % bus 1 converter, bus 2 lcl filter, bus 3 infinite bus
Pref1       = -line_flow(9,4);
Pref2       = -line_flow(12,4);
Qref1       = -line_flow(9,5);
Qref2       = -line_flow(12,5);

%% Control states intialization
% Voltage components
Vconv1  = V0(1,1);  
Vconv2  = V0(4,1);
Vlcl1   = V0(2,1);
Vlcl2   = V0(5,1);
Vpcc1   = V0(3,1);
Vpcc2   = V0(6,1);
Vpoc    = V0(7,1);                                 
Vinf    = V0(8,1);

% % Current components

Z1 = Rc_pu   + 1i*Lc_pu;
Z2 = Rgf_pu  + 1i*Lgf_pu;
Z3 = Rg_pu   + 1i*Lg_pu;
Z4 = Rgrid_pu+ 1i*Lgrid_pu;

Ic1    = (Vconv1-Vlcl1)/(Z1);
Ic2    = (Vconv2-Vlcl2)/(Z1);

If1    = (Vlcl1-Vpcc1)/(Z2);
If2    = (Vlcl2-Vpcc2)/(Z2);

Ig1    = (Vpcc1-Vpoc)/(Z3);
Ig2    = (Vpcc2-Vpoc)/(Z3);

Iinf   = (Vpoc-Vinf)/(Z4);

Icf1    = -Vlcl1*Ypu;
Icf2    = -Vlcl2*Ypu;
Icb1    = -Vpcc1*Ypu;
Icb2    = -Vpcc2*Ypu;
Is      = -Vpoc*Ypug;

% calculate constant impedance load 
YL       = diag((bus(:,6)-1i*bus(:,7))./V.^2);
Zload_pu = inv(YL(7,7));
I_load   = Vpoc/Zload_pu;

% % Voltage Components:

Vcf1     = Vlcl1+ Rf_pu*Icf1;                         
Vcf2     = Vlcl2+ Rf_pu*Icf2;   
Vcb1     = Vpcc1+ Rf_pu*Icb1;                         
Vcb2     = Vpcc2+ Rf_pu*Icb2; 
Vs       = Vpoc + Rs_pu*Is;



% Converting Associated Variables to Control RF
% Reference angle (pcc bus angle)
theta_ref1 = theta(3,1); 
theta_ref2 = theta(6,1); 
% PCC voltage in the rotating reference frame :
Vpcc_c1    = Vpcc1 * exp(-1i*theta_ref1); 
Vpcc_c2    = Vpcc2 * exp(-1i*theta_ref2);
% Conv voltage in the rotating reference frame:
Vconv_c1   = Vconv1 * exp(-1i*theta_ref1);
Vconv_c2   = Vconv2 * exp(-1i*theta_ref2);
% Grid current in the rotating reference frame:
Ifc1       = If1 * exp(-1i*theta_ref1); 
Ifc2       = If2 * exp(-1i*theta_ref2);            

%% Control

kfi    = 0;  
fac    = 0;
wCpu   = Zb * wb * Cf; 

%% Calculate Choke filter parameters (pu)
X     = Lc_pu + Lgf_pu;                    
wLpu  = X;
%% Calculate Inner Current Control
w0    = 2 * pi * fn; 
L     = X / w0;
s     = tf('s');
plant = 1 / (Rc_pu + L * s);

f_bw  = 150;                              
kpi   = 2 * pi * f_bw * L;
kii   = Rc_pu / L * kpi;
%%  Calculate Inner Voltage Control (Voltage Cascade Loop)
kpvd = 0; 
kivd = 0;

kpvq = 0;    
kivq = 0;

%% Calculate Outer Loop Control Parameter     
Dp  = 0.02;
Dq  = 0.3;
H   = 1;
Kd  = 1/Dp; 
kiq = 0.01; 

Dp1 = Dp;
Dq1 = Dq;

Dp2 = Dp;
Dq2 = Dp;

% outer loop states (GFL)
PsiP1    = real(Ifc1)-wCpu*imag(Vpcc_c1)*fac+imag(Ifc1)*kfi;                          % (Old GFL)initial value of outer loop GFL (for P and Q)(not used)
PsiP2    = real(Ifc2)-wCpu*imag(Vpcc_c2)*fac+imag(Ifc2)*kfi; 
PsiV1    = imag(Ifc1)+wCpu*real(Vpcc_c1)*fac+real(Ifc1)*kfi;
PsiV2    = imag(Ifc2)+wCpu*real(Vpcc_c2)*fac+real(Ifc2)*kfi;

% inner current loop states
PsiId1=real(Vconv_c1)-real(Vpcc_c1)+X*imag(Ifc1);              % Initial value of Id in the current loop (inside the integrator)
PsiId2=real(Vconv_c2)-real(Vpcc_c2)+X*imag(Ifc2);
PsiIq1=imag(Vconv_c1)-imag(Vpcc_c1)-X*real(Ifc1);              % Initial value of Iq in the current loop (inside the integrator)
PsiIq2=imag(Vconv_c2)-imag(Vpcc_c2)-X*real(Ifc2);  
 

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
% % 
% time_change = 5;
% [A,B,C,D,V,W,lambda,P] = ...
%     gfm_linearize('GFM_parallalel',[],true,true,10,0.01);
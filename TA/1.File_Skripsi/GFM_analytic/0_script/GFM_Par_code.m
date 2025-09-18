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

f_bw  = 15;                               % Desired bandwidth (Hz)
kpi = 2 * pi * f_bw * L;
kii = Rc_pu / L * kpi;

%%  Calculate Inner Voltage Control (Voltage Cascade Loop)
wCpu  = Zb * wb * Cf;                      % Not yet using Cf_pu
wCpu = Cf_pu;
f_bwv = 5;

tVL   = tf(1/(Cf_pu*s)) ;                  % voltage cascade loop transfer function 

%1st method
kpv1 = 2 * pi * f_bwv * Cf_pu;  
kiv1 = (1/(Rf_pu*Cf_pu)*kpv1); 

%2nd method
kpv2   = 2 * pi * f_bwv * Cf_pu/Rf_pu;
kiv2   = (Rc_pu / L ) * kpv2;

%3rd method
kpv3 = 2 * 0.707 * Cf * (wsw / 500);
kiv3 = Cf * ((wsw / 500)^2);

% voltage loop transfer function
trc   = 30/(2*fsw);
tVL_  =tf(1/(Rf_pu*Cf_pu*s)*(kpv2+kiv2/s)*(1/(trc*s+1)));
%% Calculate Outer Loop Constrol (Loop Droop)
md = 0.03
nd = 0.3
% md = (2 * pi * 50)*0.02 / 1;                 % Droop Active Power Coefficient
% nd =  0.2 / 2;                               % Droop Reactive Power Coefficient
%% load flow
Zr = Rf;
Zc = 1i*(1/(2*pi*fn*Cf));
Zcf=Zr - Zc;
Ycf=1/Zcf;                                   % admitance RC filter
Ypu=Ycf*Zb;                                  % (Gshunt + jBshunt p.u.)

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
    01 1.0       0.00   0.8    0.20    0.00   0.00    0.00      0.00       1;  % Inverter 1 (PV)
    02 1.00      0.00   0.0    0.00    0.00   0.00    real(Ypu) imag(Ypu)  3;  % LCL 1
    03 1.0       0.00   0.8    0.20    0.00   0.00    0.00      0.00       2;  % Inverter 2 (PV)
    04 1.00      0.00   0.0    0.00    0.00   0.00    real(Ypu) imag(Ypu)  3;  % LCL 2
    05 1.00      0.00   0.0    0.00    0.60   0.20    real(Ypu) imag(Ypu)  3;  % POI /shunt untuk mempermudah saja
    06 1.00      0.00   0.0    0.00    1.00   0.20    real(Ypu) imag(Ypu)  3]; % Beban/...........................

%************************ LINE DATA STARTS *******************************
line = [...
    1, 2, Rc_pu, Lc_pu,   0;    % Inverter 1 -> LCL 1
    3, 4, Rc_pu, Lc_pu,   0;    % Inverter 2 -> LCL 2
    2, 5, 0,     Lg_pu,   0;    % LCL 1 -> POI 
    4, 5, 0,     Lg_pu,   0;    % LCL 2 -> POI 
    5, 6, 0,     Lg_pu,   0];   % POI -> Beban 
%************************ LINE DATA ENDS *******************************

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
disp("RC PU : ")
disp(Rc_pu)
disp("LC PU : ")
disp(Lc_pu)
disp("LG PU : ")
disp(Lg_pu)
disp("YC PU : ")
disp(Ypu)
%%%%%%%%%%%Load Flow End%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Network initialization 
V           = bus_sol(:,2);
theta       = bus_sol(:,3)*deg_rad;
first_theta = theta(1);
V0          = V.*(cos(theta)+ 1i*sin(theta)); 
Vref        = V(5,1);
% Voltage components
Vconv1 = V0(1,1);                                
Vlcl1  = V0(2,1);

Vconv2 = V0(3,1);
Vlcl2  = V0(4,1);

Vpcc   = V0(5,1);
Vload  = V0(6,1);

% Current components
% with this If+Ic=Ig
Ic1    = (Vconv1-Vlcl1)/(Rc_pu+1i*Lc_pu);  % Initial value of voltage cap shunt 
Ig1    = (Vlcl1-Vpcc)/(1i*Lg_pu);
Icf1   = -Vlcl1*Ypu;

Ic2    = (Vconv2-Vlcl2)/(Rc_pu+1i*Lc_pu);          % Initial value of current that pass the LcRc 
Ig2    = (Vlcl2-Vpcc)/(1i*Lg_pu);
Icf2   = -Vlcl2*Ypu;

Vcf01  = Vlcl1+Rf_pu*Icf1;                         % Initial value of Vpcc
Vcf02  = Vlcl2+Rf_pu*Icf2;                         % Initial value of Vpcc

% Reference angle (pcc bus angle)
theta_ref = theta(5,1);
theta_ref2= theta(5,1)- theta(3,1);
% PCC voltage in the rotating reference frame :
Vpcc_c    = Vpcc * exp(-1i*theta_ref); 
Ic1_c = Ic1 * exp(-1i*theta_ref);
Ic2_c= Ic2 * exp(-1i*theta_ref);

% Conv voltage in the rotating reference frame:
Vconv1_c   = Vconv1 * exp(-1i*theta_ref);
Vconv2_c   = Vconv2 * exp(-1i*theta_ref);

% Grid current in the rotating reference frame:
Ig1_c      = Ig1 * exp(-1i*theta_ref); 
Ig2_c      = Ig2 * exp(-1i*theta_ref); 

% Bus 5 Shunt 
Ic5 =-Vpcc*Ypu;
Vs5 = Vpcc+Ic5*Rf_pu;

% Bus 6 Shunt 
Ic6 = -Vload*Ypu;
Vs6 = Vload + Ic6*Rf_pu;

% Load 1 Initialization
YL=diag((bus(:,6)-1i*bus(:,7))./V.^2);    %  (1/Load) Matrix
disp(YL)
Zload1  = inv(YL(5,5));                   % obtain load matrix by inverse
I_load1 = Vpcc/Zload1;

% Line Current Initialization
I_6 = (Vpcc-Vload)/(1i*Lg_pu);

% Load 2 Initializatoin
Zload2  = inv(YL(6,6));
I_load2 = Vload/Zload2;

Pref1 = -line_flow(8,4);
Qref1 = -line_flow(8,5);

Pref2 = -line_flow(9,4);
Qref2 = -line_flow(9,5);
disp(Pref1);
disp(Pref2);


kfi = 1;  
fac = 1;

% outer loop states (GFL)
PsiP1    = real(Ig1_c)-wCpu*imag(Vpcc_c)*fac+imag(Ig1_c)*kfi;                          % (Old GFL)initial value of outer loop GFL (for P and Q)(not used)
PsiV1    = imag(Ig1_c)+wCpu*real(Vpcc_c)*fac+real(Ig1_c)*kfi;

PsiP2    = real(Ig2_c)-wCpu*imag(Vpcc_c)*fac+imag(Ig2_c)*kfi;                          % (Old GFL)initial value of outer loop GFL (for P and Q)(not used)
PsiV2    = imag(Ig2_c)+wCpu*real(Vpcc_c)*fac+real(Ig2_c)*kfi;

% inner current loop states
PsiId1 = real(Vconv1_c)-real(Vpcc_c)+X*imag(Ig1_c);              % Initial value of Id in the current loop (inside the integrator)
PsiIq1 = imag(Vconv1_c)-imag(Vpcc_c)-X*real(Ig1_c);              % Initial value of Iq in the current loop (inside the integrator)
PsiId2 = real(Vconv2_c)-real(Vpcc_c)+X*imag(Ig2_c);              % Initial value of Id in the current loop (inside the integrator)
PsiIq2 = imag(Vconv2_c)-imag(Vpcc_c)-X*real(Ig2_c);              % Initial value of Iq in the current loop (inside the integrator)
 

%% debugging
disp('===== DEBUGGING START =====')

% --- Voltage Magnitudes and Angles ---
fprintf('\nVoltage Magnitudes (V):\n'); disp(V)
fprintf('Voltage Angles (rad):\n'); disp(theta)
fprintf('Complex Voltages V0:\n'); disp(V0)

% --- Converter and LCL Voltages ---
fprintf('\nVconv1 = %s\n', num2str(Vconv1))
fprintf('Vlcl1  = %s\n', num2str(Vlcl1))
fprintf('Vconv2 = %s\n', num2str(Vconv2))
fprintf('Vlcl2  = %s\n', num2str(Vlcl2))
fprintf('Vpcc   = %s\n', num2str(Vpcc))
fprintf('Vload  = %s\n', num2str(Vload))

% --- Currents ---
fprintf('\nIc1, Ig1, Icf1:\n'); disp([Ic1; Ig1; Icf1])
fprintf('Ic2, Ig2, Icf2:\n'); disp([Ic2; Ig2; Icf2])

% --- Vcf Calculations ---
fprintf('\nVcf01 = %s\n', num2str(Vcf01))
fprintf('Vcf02 = %s\n', num2str(Vcf02))

% --- Rotating Reference Frame ---
fprintf('\nVpcc_c = %s\n', num2str(Vpcc_c))
fprintf('Ic1_c, Ic2_c:\n'); disp([Ic1_c; Ic2_c])
fprintf('Ig1_c, Ig2_c:\n'); disp([Ig1_c; Ig2_c])
fprintf('Vconv1_c, Vconv2_c:\n'); disp([Vconv1_c; Vconv2_c])

% --- Shunt Current and Voltage ---
fprintf('\nIc5 = %s, Vs5 = %s\n', num2str(Ic5), num2str(Vs5))
fprintf('Ic6 = %s, Vs6 = %s\n', num2str(Ic6), num2str(Vs6))

% --- Load Impedances and Currents ---
fprintf('\nZload1 = %s, I_load1 = %s\n', num2str(Zload1), num2str(I_load1))
fprintf('Zload2 = %s, I_load2 = %s\n', num2str(Zload2), num2str(I_load2))
fprintf('Line Current I_6 = %s\n', num2str(I_6))

% --- Power References ---
fprintf('\nPref1 = %g, Qref1 = %g\n', Pref1, Qref1)
fprintf('Pref2 = %g, Qref2 = %g\n', Pref2, Qref2)

% --- Control States ---
fprintf('\nPsiP1 = %g, PsiV1 = %g\n', PsiP1, PsiV1)
fprintf('PsiP2 = %g, PsiV2 = %g\n', PsiP2, PsiV2)
fprintf('PsiId1 = %g, PsiIq1 = %g\n', PsiId1, PsiIq1)
fprintf('PsiId2 = %g, PsiIq2 = %g\n', PsiId2, PsiIq2)

disp('===== DEBUGGING END =====')
disp(line_sol)

%% eigenvalues
model_name = 'PARALEL_GFM';

% Step 1: Define Operating Point
load_system(model_name);
op = operpoint(model_name);  % Get default operating point

% Step 2: Linearize the System
io = getlinio(model_name); 
sys_linearize = linearize(model_name, op, io);

%% Step 3: Eigenvalue and Participation Analysis
A_linearize = sys_linearize.A;
state_names_linearize = sys_linearize.StateName;

% Compute eigenvalues and participation factors
[V_linearize, D_linearize] = eig(A_linearize);
eigenvalues_linearize = diag(D_linearize);
W_linearize = inv(V_linearize);
P_linearize = abs(V_linearize) .* abs(W_linearize)';
P_linearize = P_linearize ./ sum(P_linearize, 1);

% Display results
disp(['Eigenvalue and State Contribution Analysis (' model_name '):']);
disp('Eigenvalues:');
for i = 1:length(eigenvalues_linearize)
    fprintf('  %.4f + %.4fj\n', real(eigenvalues_linearize(i)), imag(eigenvalues_linearize(i)));
end

for i = 1:length(eigenvalues_linearize)
    [sorted_p, idx] = sort(P_linearize(:, i), 'descend');
    fprintf('Eigenvalue: %.4f + %.4fj\n', real(eigenvalues_linearize(i)), imag(eigenvalues_linearize(i)));
    fprintf('Top Contributing States:\n');
    for j = 1:min(3, length(sorted_p))
        if ~isempty(state_names_linearize)
            fprintf('  %s: %.2f%%\n', state_names_linearize{idx(j)}, sorted_p(j)*100);
        else
            fprintf('  State %d: %.2f%%\n', idx(j), sorted_p(j)*100);
        end
    end
    disp('----------------------------');
end




% Pref        = -line_flow(4,4);
% Qref        = -line_flow(4,5);
% Vref        = V(3,1);
% %% Control states intialization
% % Voltage components
% Vconv = V0(1,1);                                % Converter control block initial value 
% Vlcl  = V0(2,1);
% Vpcc  = V0(3,1);
% 
% % Current components
% % with this If+Ic=Ig
% Ic    = (Vconv-Vlcl)/(Rc_pu+1i*Lc_pu);          % Initial value of current that pass the LcRc 
% Ig    = (Vlcl-Vpcc)/(1i*Lg_pu);
% Icf   = -Vlcl*Ypu;
% 
% Vcf0  = Vlcl+Rf_pu*Icf;                         % Initial value of Vpcc
% 
% % Converting Associated Variables to Control RF
% % Reference angle (infinite bus angle)
% theta_ref = theta(3,1); 
% % PCC voltage in the rotating reference frame :
% Vpcc_c    = Vpcc * exp(-1i*theta_ref); 
% % Conv voltage in the rotating reference frame:
% Vconv_c   = Vconv * exp(-1i*theta_ref);
% % Grid current in the rotating reference frame:
% Ig_c      = Ig * exp(-1i*theta_ref);                          % Initial Value of current that goes to the grid      
% kfi    = 1;  
% fac = 1;
% 
% % outer loop states (GFL)
% PsiP0    = real(Ig_c)-wCpu*imag(Vpcc_c)*fac+imag(Ig_c)*kfi;                          % (Old GFL)initial value of outer loop GFL (for P and Q)(not used)
% PsiV0    = imag(Ig_c)+wCpu*real(Vpcc_c)*fac+real(Ig_c)*kfi;
% 
% % inner current loop states
% PsiId0=real(Vconv_c)-real(Vpcc_c)+X*imag(Ig_c);              % Initial value of Id in the current loop (inside the integrator)
% PsiIq0=imag(Vconv_c)-imag(Vpcc_c)-X*real(Ig_c);              % Initial value of Iq in the current loop (inside the integrator)
% 
% % inner voltage loop states 
% psiVd0 = real(Ig_c)-(kfi*real(Ic));            % Initial value of Vd in the voltage loop (inside the integrator)
% psiVq0 = imag(Ig_c) -(kfi*imag(Ic));            % Initial value of Vq in the voltage loop (inside the integrator)
% 
% psiV = Ig_c
% 
% % initial controller delay values for converters
% % Just used when we use abc controller (in this case we dont use this at all)
% wt0=0;
% Matrix= [sin(wt0) cos(wt0) 1;
%         sin(wt0-2*pi/3) cos(wt0-2*pi/3) 1;
%         sin(wt0+2*pi/3) cos(wt0+2*pi/3) 1];      % dq to abc frame matrix (inverse park transform)
% uabc0 = Vb*sqrt(2/3)*Matrix*[real(Vconv);imag(Vconv);0]/Vdc/2;
% 
% %% Debugging Section
% fprintf('\n---------------- DebugGING INFORMATION ----------------\n');
% 
% % Base Values
% fprintf('\n--------- Base Values ---------------------------------------------------------\n');
% fprintf('Sb  = %g\n', Sb);
% fprintf('Vb  = %g\n', Vb);
% fprintf('wb  = %g\n', wb);
% fprintf('wsw = %g\n', wsw);
% fprintf('Zb  = %g\n', Zb);
% fprintf('Ib  = %g\n', Ib);
% fprintf('Lb  = %g\n', Lb);
% fprintf('Cb  = %g\n', Cb);
% 
% % LC and CF Calculations
% fprintf('\n--------- Inductive & Capacitive Components ------------------------------------\n');
% fprintf('Imax  = %g\n', Imax);
% fprintf('DImax = %g\n', DImax);
% fprintf('Lc    = %g\n', Lc);
% fprintf('Lc_pu = %g\n', Lc_pu);
% fprintf('Cf_pu = %g\n', Cf_pu);
% fprintf('Cf    = %g\n', Cf);
% 
% % LG, Resonant Frequency, and Rf
% fprintf('\n--------- Additional Circuit Parameters ---------------------------------------\n');
% fprintf('Lg    = %g\n', Lg);
% fprintf('Lg_pu = %g\n', Lg_pu);
% fprintf('wres  = %g\n', wres);
% fprintf('Rf    = %g\n', Rf);
% fprintf('Rf_pu = %g\n', Rf_pu);
% 
% % Control (Current Loop) Parameters
% fprintf('\n--------- Inner Current Control ------------------------------------------------\n');
% fprintf('Rc     = %g\n', Rc);
% fprintf('Rc_pu  = %g\n', Rc_pu);
% fprintf('X      = %g\n', X);
% fprintf('wLpu   = %g\n', wLpu);
% fprintf('w0     = %g\n', w0);
% fprintf('L      = %g\n', L);
% fprintf('Current loop gains:\n');
% fprintf('kpi    = %g\n', kpi);
% fprintf('kii    = %g\n', kii);
% 
% % Voltage Control Parameters
% fprintf('\n--------- Inner Voltage Control --------------------------------------------------\n');
% fprintf('wCpu  = %g\n', wCpu);
% fprintf('Method 1 Gains: kpv1 = %g, kiv1 = %g\n', kpv1, kiv1);
% fprintf('Method 2 Gains: kpv2 = %g, kiv2 = %g\n', kpv2, kiv2);
% fprintf('Method 3 Gains: kpv3 = %g, kiv3 = %g\n', kpv3, kiv3);
% fprintf('Delay constant (trc) = %g\n', trc);
% % Droop Coefficients
% fprintf('\n--------- Droop Coefficients -------------------------------------------------------\n');
% fprintf('Active Power Droop (md) = %g\n', md);
% fprintf('Reactive Power Droop (nd) = %g\n', nd);
% 
% % Load Flow Parameters
% fprintf('\n--------- Load Flow Components -------------------------------------------------------\n');
% fprintf('Zr  = %g\n', Zr);
% fprintf('Zc  = %g + %gi\n', real(Zc), imag(Zc));
% fprintf('Zcf = %g + %gi\n', real(Zcf), imag(Zcf));
% fprintf('Ycf = %g + %gi\n', real(Ycf), imag(Ycf));
% fprintf('Ypu = %g + %gi\n', real(Ypu), imag(Ypu));
% 
% % Network Initialization
% fprintf('\n--------- Network Initialization ------------------------------------------------------\n');
% fprintf('Bus Voltages (V):\n');
% disp(V);
% fprintf('Bus Angles (theta, in rad):\n');
% disp(theta);
% fprintf('First Bus Angle (first_theta) = %g\n', first_theta);
% fprintf('Complex Bus Voltages (V0):\n');
% disp(V0);
% fprintf('Power References: Pref = %g, Qref = %g\n', Pref, Qref);
% fprintf('Vref = %g\n', Vref);
% % Control States Initialization
% fprintf('\n--- Control States Initialization -------------------------------------------------------\n');
% fprintf('Vconv     = %g + %gi\n', real(Vconv), imag(Vconv));
% fprintf('Vlcl      = %g + %gi\n', real(Vlcl), imag(Vlcl));
% fprintf('Vpcc      = %g + %gi\n', real(Vpcc), imag(Vpcc));
% fprintf('Ic        = %g + %gi\n', real(Ic), imag(Ic));
% fprintf('Ig        = %g + %gi\n', real(Ig), imag(Ig));
% fprintf('Icf       = %g + %gi\n', real(Icf), imag(Icf));
% fprintf('Vcf0      = %g + %gi\n', real(Vcf0), imag(Vcf0));
% fprintf('Theta_ref = %g\n', theta_ref);
% fprintf('Vpcc_c    = %g + %gi\n', real(Vpcc_c), imag(Vpcc_c));
% fprintf('Vconv_c   = %g + %gi\n', real(Vconv_c), imag(Vconv_c));
% fprintf('Ig_c      = %g + %gi\n', real(Ig_c), imag(Ig_c));
% fprintf('Outer Loop States: PsiP0    = %g, PsiV0 = %g\n', PsiP0, PsiV0);
% fprintf('Inner Loop States: PsiId0   = %g, PsiIq0 = %g\n', PsiId0, PsiIq0);
% fprintf('Voltage Loop States: psiVd0 = %g, psiVq0 = %g\n', psiVd0, psiVq0);
% 
% fprintf('\n---------------- End of DebugGING INFORMATION --------------------------------------------\n');
% disp(Pref-real(Ig))
% 
% %% Step 1: Define Operating Point
% load_system('GFM_droop_linmod');
% op = operpoint('GFM_droop_linmod');  % Get default operating point
% 
% %% Step 2: Linearize the System
% io = getlinio('GFM_droop_linmod'); 
% sys_linearize = linearize('GFM_droop_linmod', op, io);
% %% Step 3: Passivity Check (Fully Corrected)
% % Define frequency range explicitly
% freq_points = logspace(0, 5, 1000); % 1 Hz to 100 kHz
% 
% % Get frequency response (force SISO output)
% [mag, phase, freq] = bode(sys_linearize, freq_points);
% 
% % Properly handle the 3D output
% Z_out = squeeze(mag) .* exp(1j * squeeze(phase) * pi/180);
% Z_out_real = real(Z_out(:)); % Force column vector
% 
% % Ensure compatible dimensions
% freq = freq(:); % Force column vector
% if length(freq) ~= length(Z_out_real)
%     % Handle cases where bode returns multiple outputs
%     Z_out_real = Z_out_real(1:length(freq));
% end
% 
% % Plot with proper dimension handling
% figure;
% semilogx(freq, Z_out_real); 
% hold on; 
% yline(0, 'r--', 'Passivity Threshold'); 
% xlabel('Frequency (Hz)');
% ylabel('Re\{Z_{out}\} (\Omega)');
% title('Passivity Check: Re\{Z_{out}\} > 0 ?');
% grid on;
% 
% % Extract state-space matrices and state names
% A_linearize = sys_linearize.A;
% state_names_linearize = sys_linearize.StateName; % State names from linearize
% 
% % Compute eigenvalues and participation factors
% [V_linearize, D_linearize] = eig(A_linearize);
% eigenvalues_linearize = diag(D_linearize);
% W_linearize = inv(V_linearize);
% P_linearize = abs(V_linearize) .* abs(W_linearize)';
% P_linearize = P_linearize ./ sum(P_linearize, 1);
% 
% % Display results for linearize
% disp('linearize Results (Droop):');
% disp('Eigenvalues:');
% for i = 1:length(eigenvalues_linearize)
%     real_part = real(eigenvalues_linearize(i));
%     imag_part = imag(eigenvalues_linearize(i));
%     % Use higher precision for small imaginary parts (threshold: 1e-10)
%     if abs(imag_part) < 1e-6
%         fprintf('  %.4f + %.10fj\n', real_part, imag_part); % Extra precision
%     else
%         fprintf('  %.4f + %.4fj\n', real_part, imag_part); % Standard precision
%     end
% end
% for i = 1:length(eigenvalues_linearize)
%     [sorted_p, idx] = sort(P_linearize(:, i), 'descend');
%     fprintf('Eigenvalue: %.4f + %.4fj\n', real(eigenvalues_linearize(i)), imag(eigenvalues_linearize(i)));
%     fprintf('Top Contributing States:\n');
%     for j = 1:min(3, length(sorted_p))
%         if ~isempty(state_names_linearize)
%             fprintf('  %s: %.2f%%\n', state_names_linearize{idx(j)}, sorted_p(j)*100);
%         else
%             fprintf('  State %d: %.2f%%\n', idx(j), sorted_p(j)*100);
%         end
%     end
%     disp('----------------------------');
% end
% 
% %% Step 1: Define Operating Point
% load_system('GFM_VSG_linmod');
% op = operpoint('GFM_VSG_linmod');  % Get default operating point
% 
% %% Step 2: Linearize the System
% io = getlinio('GFM_VSG_linmod'); 
% sys_linearize = linearize('GFM_VSG_linmod', op, io);
% 
% %% Step 3: Passivity Check (Fully Corrected)
% % Define frequency range explicitly
% freq_points = logspace(0, 5, 1000); % 1 Hz to 100 kHz
% 
% % Get frequency response (force SISO output)
% [mag, phase, freq] = bode(sys_linearize, freq_points);
% 
% % Properly handle the 3D output
% Z_out = squeeze(mag) .* exp(1j * squeeze(phase) * pi/180);
% Z_out_real = real(Z_out(:)); % Force column vector
% 
% % Ensure compatible dimensions
% freq = freq(:); % Force column vector
% if length(freq) ~= length(Z_out_real)
%     % Handle cases where bode returns multiple outputs
%     Z_out_real = Z_out_real(1:length(freq));
% end
% 
% % Plot with proper dimension handling
% figure;
% semilogx(freq, Z_out_real); 
% hold on; 
% yline(0, 'r--', 'Passivity Threshold'); 
% xlabel('Frequency (Hz)');
% ylabel('Re\{Z_{out}\} (\Omega)');
% title('Passivity Check: Re\{Z_{out}\} > 0 ?, VSG');
% grid on;
% 
% % Extract state-space matrices and state names
% A_linearize = sys_linearize.A;
% state_names_linearize = sys_linearize.StateName; % State names from linearize
% 
% % Compute eigenvalues and participation factors
% [V_linearize, D_linearize] = eig(A_linearize);
% eigenvalues_linearize = diag(D_linearize);
% W_linearize = inv(V_linearize);
% P_linearize = abs(V_linearize) .* abs(W_linearize)';
% P_linearize = P_linearize ./ sum(P_linearize, 1);
% 
% % Display results for linearize
% disp('linearize Results (VSG):');
% disp('Eigenvalues:');
% for i = 1:length(eigenvalues_linearize)
%     real_part = real(eigenvalues_linearize(i));
%     imag_part = imag(eigenvalues_linearize(i));
%     % Use higher precision for small imaginary parts (threshold: 1e-10)
%     if abs(imag_part) < 1e-6
%         fprintf('  %.4f + %.10fj\n', real_part, imag_part); % Extra precision
%     else
%         fprintf('  %.4f + %.4fj\n', real_part, imag_part); % Standard precision
%     end
% end
% for i = 1:length(eigenvalues_linearize)
%     [sorted_p, idx] = sort(P_linearize(:, i), 'descend');
%     fprintf('Eigenvalue: %.4f + %.4fj\n', real(eigenvalues_linearize(i)), imag(eigenvalues_linearize(i)));
%     fprintf('Top Contributing States:\n');
%     for j = 1:min(3, length(sorted_p))
%         if ~isempty(state_names_linearize)
%             fprintf('  %s: %.2f%%\n', state_names_linearize{idx(j)}, sorted_p(j)*100);
%         else
%             fprintf('  State %d: %.2f%%\n', idx(j), sorted_p(j)*100);
%         end
%     end
%     disp('----------------------------');
% end
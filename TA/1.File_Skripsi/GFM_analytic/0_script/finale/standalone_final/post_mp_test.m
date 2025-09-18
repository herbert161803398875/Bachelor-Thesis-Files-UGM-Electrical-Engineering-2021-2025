clear;
clc;
%% Known Values
VLL_n = 380;      % Nominal RMS phase-to-phase Line Voltage (V)
fn    = 50;          % Nominal frequency (Hz)
fsw   = 1e4;        % Switching Frequency (Hz)
Sn    = 75e3;        % Nominal Apparent Power (VA)
Vdc   = 800;        % DC Voltage (V)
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
Dp_pu = Sb/wb;
%% Calculate Lc
Imax  = sqrt(2) * Ib;
DImax = Imax*0.1;
Lc    = Vdc / (6 * DImax * fsw);          % Inductance (H) 
Lc_pu = Lc / Lb;                          % Per-unit inductance

%% Calculate Cf
Cf_pu = 0.03;
Cf    = Cf_pu * Cb;                       % Capacitance (F)
%% Calculate Lg
Xc2Xg_ratio = 0.05;
Lgf         = 1 / (Xc2Xg_ratio * Cf * (wsw^2)); % Inductance (H)
Lgf_pu      = Lgf/Lb;
Lg_line     = 0.0040; %0.0049-0.001 ;
Lg          = Lg_line;
Lg_pu       = Lg/Lb;                            % Per-unit inductance
Lg_pu       = Lg_pu; 
ka = 0.1;
term1 = Lc / ((0.5 * wsw)^2 * Lc * Cf - 1);
term2 = (1 + 1/ka) / (Cf * wsw^2);
% Tentukan nilai Lg minimal
Lg_min = max(term1, term2);
%% Calculate Resonant Frequency
wres = sqrt((Lc + Lgf) / (Lc * Lgf * Cf));  % Resonant frequency (rad/s)
%% Calculate Rf
Rf    = 1 / (3 * Cf * wres);                  % Resistance (ohms)
Rf_pu = Rf / Zb;                              % Per-unit resistance
%% Calculate Rc
Rc    = 1.0000e-05;
Rc_pu = Rc / Zb;
XrXg  = 0;
Rg_pu = Lg_pu*XrXg;
Rg    = Rg_pu *Zb;
scr   = 1/abs(Rg_pu+1i*Lg_pu);
r_x   = Rg_pu/Lg_pu;
%% Calculate Choke filter parameters (pu)
X     = Lc_pu + Lgf/Lb;                        % Choke filter parameters (pu)
wLpu  = X;
%% Calculate Inner Current Control
w0    = 2 * pi * fn; 
L     = X / w0;
s     = tf('s');
plant = 1 / (Rc_pu + L * s);

f_bw  = 150;                                  % Desired bandwidth (Hz)
kpi   = 2 * pi * f_bw * L;
kii   = Rc_pu / L * kpi;

%%  Calculate Inner Voltage Control (Voltage Cascade Loop)
wCpu  = Zb * wb * Cf;                      
f_bwv = 5;
tVL   = tf(1/(Cf_pu*s)) ;                  % voltage cascade loop transfer function 

%% KPV KIV 
kpvd = 0.1; %untuk scr 2.89 lg 29 work untuk droop juga
kivd = 100;

kpvq =0.1; %untuk scr 2.89 lg 29 work untuk droop juga
kivq =100;

%% Outer Loop Control Parameter 
Dp  = 0.05;
Dq  = 0.3;
Kd  = 20;
H   = 1.2 ; %s
kiq = 0.01; 
J   = 2*H*Sb/(wb)^2;
mu  = 0.005;
%% load flow
Zr  = Rf;
Zc  = 1i*(1/(2*pi*fn*Cf));
Zcf = Zr - Zc;
Ycf = 1/Zcf;                                   % admitance RC filter
Ypu = Ycf*Zb;                                  % (Gshunt + jBshunt p.u.)


Rs_pu = 0.1;
Cs_pu = 0.2;

Rs = Rs_pu*Zb;
Cs = Cs_pu*Cb;

Zrg  = Rs;
Zcg  = 1i*(1/(2*pi*fn*Cs));
Zcfg = Zrg - Zcg;
Ycfg = 1/Zcfg;                                  
Ypug = Ycfg*Zb;


Lg_pu = 0.5;
XrXg  = 0;
% Rg_pu = XrXg*Lg_pu;

% Zconst = 0.25;
% 
% XrXg = 0.3;
% Lg_pu = sqrt(Zconst^2/(1+XrXg^2));
% Rg_pu = XrXg*Lg_pu;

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
    01 1.0       0.00   1.0    0.00    0.00   0.00    0.00      0.00       2  999  -999;  % Type 2 (PV)(Inverter Bus)
    02 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu) imag(Ypu)  3  999  -999;  % LCL Filter Bus
    03 1.0       0.00   0.0    0.00    0.40   0.20    real(Ypug) imag(Ypug)  3  999  -999; 
    04 1.0       0.00   0.0    0.00    0.00   0.00    0.00      0.00       1  999  -999]; % Slack(SMIB Grid) Bus
%************************ BUS DATA ENDS *********************************

%************************ LINE DATA STARTS *******************************
line =[...
    01   2    Rc_pu     Lc_pu     0    1     0;
    02   3    0         Lgf_pu    0    1     0;
    03   4    Rg_pu     Lg_pu     0    1     0]; % Saluran 2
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
%%%%%%%%%%%Load Flow End%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Network initialization 
V           = bus_sol(:,2);
theta       = bus_sol(:,3)*deg_rad;
first_theta = theta(1);
V0          = V.*(cos(theta)+ 1i*sin(theta));  % bus 1 converter, bus 2 lcl filter, bus 3 infinite bus
Pref        = -line_flow(5,4);
Qref        = -line_flow(5,5);
Vref        = V(3,1);
%% Control states intialization
% Voltage components
Vconv = V0(1,1);                                % Converter control block initial value 
Vlcl  = V0(2,1);
Vload = V0(3,1);
Vinf  = V0(4,1);
Vpcc0 = Vload;

% Current components
% with this If+Ic=Ig
Ic         = (Vconv-Vlcl)/(Rc_pu+1i*Lc_pu);          % Initial value of current that pass the LcRc
Zf_pu      = 1i*Lgf_pu;
Z_pu       = Rg_pu+1i*Lg_pu; 
If         = (Vlcl - Vload) / Zf_pu;
Ig         = (Vload - Vinf) / Z_pu;

Icf        = -Vlcl*Ypu;
Ibf        = -Vload*Ypug;

Vcf0       = Vlcl+Rf_pu*Icf;                         % Initial value of Vpcc
Vs         = Vload+Rs_pu*Ibf;

% Converting Associated Variables to Control RF
% Reference angle (infinite bus angle)
theta_ref = theta(3,1); 
% PCC voltage in the rotating reference frame :
Vpcc_c    = Vload * exp(-1i*theta_ref); 
% Conv voltage in the rotating reference frame:
Vconv_c   = Vconv * exp(-1i*theta_ref);
% Grid current in the rotating reference frame:
Ipcc_c = If * exp(-1i*theta_ref);           % Initial Value of current that goes to the grid   

kfi    = 0;  
kffi   = 0;
fac    = 0;

YL       = diag((bus(:,6)-1i*bus(:,7))./V.^2)    ;%Constant Impedence Load model
Zload_pu = inv(YL(3,3));
I_load   = Vpcc0/Zload_pu;
I_loadc  = I_load * exp(-1i*theta_ref); 

% UNTUK MAIN SCR MAKA 1. LIHAT PERHITUNGAN SCR, 2. LIHAT X/R ATAU R/X DI IEC 141-1993

% outer loop states (GFL)
PsiP0    = real(Ipcc_c)-wCpu*imag(Vpcc_c)*fac+imag(Ipcc_c)*kfi; % (Old GFL)initial value of outer loop GFL (for P and Q)(not used)
PsiV0    = imag(Ipcc_c)+wCpu*real(Vpcc_c)*fac+real(Ipcc_c)*kfi;

% inner current loop states
PsiId0=real(Vconv_c)-real(Vpcc_c)+X*imag(Ipcc_c);              % Initial value of Id in the current loop (inside the integrator)
PsiIq0=imag(Vconv_c)-imag(Vpcc_c)-X*real(Ipcc_c);              % Initial value of Iq in the current loop (inside the integrator)
  
% inner voltage loop states 
psiVd0 = real(Ipcc_c)+imag(Vpcc_c)*wCpu;                       % Initial value of Vd in the voltage loop (inside the integrator)
psiVq0 = imag(Ipcc_c)-real(Vpcc_c)*wCpu;                       % Initial value of Vq in the voltage loop (inside the integrator)


%% disini batas dimana simulink dapat dijalankan  


% --- Define parameters ---
mp_values = [20, 40, 90, 150, 230];
model_name = 'gfm_standalone_exp'; % Make sure this name is correct

% --- Prepare the figure for plotting ---
figure('Position',[0 0 700 350]); % MENINGKATKAN TINGGI FIGURE (dari 190 ke 350)
                                   % Ini penting agar font besar tidak tumpang tindih
hold on;
% Prepare a cell array to store legend labels dynamically
legend_labels = {};

% --- Simulation Loop ---
for i = 1:length(mp_values)

    current_Dp = mp_values(i);
    fprintf('Running simulation for Dp = %.2f...\n', current_Dp);

    try
        in = Simulink.SimulationInput(model_name);
        in = in.setVariable('kivd', current_Dp); % Menggunakan 'H' sebagai variabel
        out = sim(in);
        power_output_data = out.get('vout'); % Pastikan nama sinyal ini benar

        % Plot the data with a thicker line
        plot(power_output_data.Time, power_output_data.Data, 'LineWidth', 2); % Ketebalan garis plot

        % Add a label for the legend
        legend_labels{end+1} = sprintf('$K_i^d$ = %.2f', current_Dp);

        fprintf('Completed successfully.\n');

    catch ME
        fprintf('ERROR during simulation with Dp = %.2f: %s\n', current_Dp, ME.message);
    end
end
% --- Finalize the Plot with Custom Formatting ---
hold off;

% == PENGATURAN UKURAN FONT & TEBAL GARIS (NILAI UNTUK DIPERBESAR) ==
% Saya merekomendasikan untuk menaikkan tinggi figure agar font besar tidak tumpang tindih
titleFontSize   = 18;  % Meningkatkan ukuran font judul
labelFontSize   = 18;  % Meningkatkan ukuran font label sumbu (X dan Y)
legendFontSize  = 14;  % Meningkatkan ukuran font legend
axisFontSize    = 18;  % Meningkatkan ukuran font tick mark sumbu (angka pada sumbu)
% ================================================================

% Ambil objek sumbu saat ini
ax = gca;

% Set plot title and labels using the font sizes defined above
title('VSG : System Response to  d-Axis Integrator Gain ($K_i^d$) Variation', ...
      'Interpreter', 'latex', 'FontSize', titleFontSize, 'FontWeight', 'bold');

xlabel('Time(s)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% ylabel('Frequency (Hz)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% ylabel('Active Power (p.u.)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% ylabel('Reactive Power (p.u.)', 'interpreter', 'latex', 'FontSize', labelFontSize);
ylabel('PCC Voltage (p.u.)', 'interpreter', 'latex', 'FontSize', labelFontSize);

% Set the legend with custom font size and location
x1legend = legend(legend_labels, 'Interpreter', 'latex', ...
                  'Location', 'southeast', 'FontSize', legendFontSize);
set(x1legend, 'interpreter', 'latex'); % Pastikan interpreter legend juga latex

% Set properti axes
set(ax, ...
    'Box'         , 'on'       , ...
    'TickDir'     , 'out'      , ...
    'TickLength'  , [.007 .007] , ...
    'XMinorTick'  , 'on'       , ...
    'YMinorTick'  , 'on'       , ...
    'YGrid'       , 'on'       , ...
    'XGrid'       , 'on'       , ...
    'XColor'      , [0.06 0.06 0.03], ...
    'YColor'      , [0.06 0.06 0.03], ...
    'LineWidth'   , 1          ); % Ketebalan garis bingkai sumbu

xlim([0 2]); % <--- TAMBAHAN KODE INI
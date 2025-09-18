clear;
clc;
% SLX files: GFM_parallel_slx.slx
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
Lg          = Lgf;
Lg_pu       = Lg / Lb;     

Rgf_pu      = 0;
Rgf         = 0;

XrXg        = 0;
Lgrid_pu    = 0.5; % 0.125, 0.2
Rgrid_pu    = Lgrid_pu*XrXg;
Rgrid       = Rgrid_pu *Zb;
 
% Zconst = 0.5;
% XrXg  = 0.1;
% Lgrid_pu = sqrt(Zconst^2/(1+XrXg^2));
% Rgrid_pu = XrXg*Lgrid_pu;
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


Rs = Rf;
Cs = Cf;

Rs_pu = 0.1;
Cs_pu = 0.3;

Rs = Rs_pu*Zb;
Cs = Cs_pu*Cb;

Zrg  = Rs;
Zcg  = 1i*(1/(2*pi*fn*Cs));
Zcfg = Zrg - Zcg;
Ycfg = 1/Zcfg;                                  
Ypug = Ycfg*Zb; 


Zgrid_pu = Rgrid_pu+1i*Lgrid_pu;
scr      = 1/(abs(Zgrid_pu));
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
wCpu  = Zb * wb * Cf;                      
wCpu = Cf_pu;
f_bwv = 5;

tVL   = tf(1/(Cf_pu*s)) ;                   

kpvd1 = 0.5; 
kivd1 = 10; % 10 untuk VSG

kpvq1 = 0.1;    
kivq1 = 50;   

kpvd2 = 0.5; 
kivd2 = 10;

kpvq2 = 0.1;    
kivq2 = 50; 


%untuk  double droop dan Line 0.5 pu (scr = 2)

Kpp = 1;
Kip = 50;

Kpq=1;
Kiq=50;

%% Calculate Outer Loop Control Parameter     
Dp  = 0.05;
Dq  = 0.3;
Kd  = 75;
Kd2 = 75;
H   = 1.2 ; %s
H2  = 1.2;
J   = 2*H*Sb/(wb)^2;
kiq = 0.01; 

Dp1 = Dp;
Dq1 = Dq;

Dp2 = Dp;
Dq2 = Dq;

mu=0.01;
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
    01 1.0       0.00   0.5    0.00    0.00   0.00    0.00       0.00       2  999  -999;  % Inverter Bus 1
    02 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu)  imag(Ypu)  3  999  -999;  % LCL Filter Bus 1
    03 1.0       0.00   0.0    0.00    1.40   0.40    real(Ypug) imag(Ypug) 3  999  -999;  % PCC Bus
    04 1.0       0.00   0.5    0.00    0.00   0.00    0.00       0.00       2  999  -999;  % Inverter Bus 2
    05 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu)  imag(Ypu)  3  999  -999;  % LCL Bus 2
    06 1.0       0.00   0.0    0.00    0.00   0.00    0.00       0.00       1  999  -999]; % inf Bus
%************************ BUS DATA ENDS *********************************

%************************ LINE DATA STARTS *******************************
line =[...
    01   2    Rc_pu     Lc_pu     0    1     0;
    02   3    Rgf_pu    Lgf_pu    0    1     0;  
    03   5    Rgf_pu    Lgf_pu    0    1     0;
    04   5    Rc_pu     Lc_pu     0    1     0;
    03   6    Rgrid_pu  Lgrid_pu  0    1     0];

deg_rad  = pi/180.0;                              % degree to radian,
rad_deg  = 180.0/pi;                              % radian to degree.
tol      = 1e-12;
iter_max = 200;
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
Vconv1  = V0(1,1);                                 
Vlcl1   = V0(2,1);
Vpcc    = V0(3,1);
Vconv2  = V0(4,1);                                 
Vlcl2   = V0(5,1);
Vinf    = V0(6,1);

% Current components
% with this If+Ic=Ig
Ic1    = (Vconv1-Vlcl1)/(Rc_pu+1i*Lc_pu);
Ic2    = (Vconv2-Vlcl2)/(Rc_pu+1i*Lc_pu);

If1    = (Vlcl1-Vpcc)/(Rgf_pu+1i*Lgf_pu);
If2    = (Vlcl2-Vpcc)/(Rgf_pu+1i*Lgf_pu);

Iinf   = (Vpcc-Vinf)/(Rgrid_pu+1i*Lgrid_pu);

Icf1   = -Vlcl1*Ypu;
Icf2   = -Vlcl2*Ypu;
Igf    = -Vpcc*Ypug;

Vcf1     = Vlcl1+ Rf_pu*Icf1;                         
Vcf2     = Vlcl2+ Rf_pu*Icf2;      
Vs       = Vpcc + Rs_pu*Igf;

% calculate constant impedance load 
YL       = diag((bus(:,6)-1i*bus(:,7))./V.^2);
Zload_pu = inv(YL(3,3));
I_load   = Vpcc/Zload_pu;

% Converting Associated Variables to Control RF
% Reference angle (pcc bus angle)
theta_ref = theta(3,1); 
% PCC voltage in the rotating reference frame :
Vpcc_c    = Vpcc * exp(-1i*theta_ref); 
% Conv voltage in the rotating reference frame:
Vconv_c1   = Vconv1 * exp(-1i*theta_ref);
Vconv_c2   = Vconv2 * exp(-1i*theta_ref);
% Grid current in the rotating reference frame:
Ifc1      = If1 * exp(-1i*theta_ref); 
Ifc2      = If2 * exp(-1i*theta_ref);            % Initial Value of current that goes to the grid 

% sesi 1
Pref1 = -line_flow(7,4);
Pref2 = -line_flow(3,4);
Qref1 = -line_flow(7,5);
Qref2 = -line_flow(3,5);

Pref1_2 = Pref1;
Pref2_2 = Pref2;
Qref1_2 = Qref1;
Qref2_2 = Qref2;

kfi    = 0;  
fac    = 0;


% outer loop states (GFL)
PsiP1    = real(Ifc1)-wCpu*imag(Vpcc_c)*fac+imag(Ifc1)*kfi;                          % (Old GFL)initial value of outer loop GFL (for P and Q)(not used)
PsiP2    = real(Ifc2)-wCpu*imag(Vpcc_c)*fac+imag(Ifc2)*kfi; 
PsiV1    = imag(Ifc1)+wCpu*real(Vpcc_c)*fac+real(Ifc1)*kfi;
PsiV2    = imag(Ifc2)+wCpu*real(Vpcc_c)*fac+real(Ifc2)*kfi;

% inner current loop states
PsiId1=real(Vconv_c1)-real(Vpcc_c)+X*imag(Ifc1);              % Initial value of Id in the current loop (inside the integrator)
PsiId2=real(Vconv_c2)-real(Vpcc_c)+X*imag(Ifc2);
PsiIq1=imag(Vconv_c1)-imag(Vpcc_c)-X*real(Ifc1);              % Initial value of Iq in the current loop (inside the integrator)
PsiIq2=imag(Vconv_c2)-imag(Vpcc_c)-X*real(Ifc2);  

%outer loop states
PsiP0=real(Ifc2);
PsiV0=imag(Ifc2);
% PLL
kp_PLL = 10; ki_PLL = 1000; 

% --- 1. PENGATURAN PARAMETER SIMULASI ---
% Nama model Simulink paralel Anda
model_name = 'GFM_PAR_GBA'; % <-- NAMA MODEL ANDA

% Definisikan nilai parameter yang akan digunakan (jika ada)
parameter_value = 90; 

% --- 2. PENGATURAN GAYA PLOT ---
labelFontSize   = 14;  % Ukuran font label sumbu (X dan Y)
axisFontSize    = 12;  % Ukuran font tick mark sumbu (angka pada sumbu)
mainTitleSize   = 18;  % Ukuran font untuk judul utama figure
legendFontSize  = 12;  % Ukuran font untuk legenda
plotLineWidth   = 2;   % Ketebalan garis pada plot

% Definisikan warna untuk setiap inverter
% INGAT: Inverter 1 = VSG, Inverter 2 = Droop
color_inv1_vsg   = 'r'; % Merah untuk VSG
color_inv2_droop = 'b'; % Biru untuk Droop
color_pcc        = 'k'; % Hitam (untuk tegangan PCC)

% --- 3. MENJALANKAN SIMULASI ---
fprintf('Running parallel inverter simulation...\n');
try
    in = Simulink.SimulationInput(model_name);
    % in = in.setVariable('nama_parameter', parameter_value); % Aktifkan jika perlu
    
    out = sim(in);
    
    % Mengambil data dari hasil simulasi
    % PENTING: Pastikan nama ini sesuai dengan blok "To Workspace" Anda
    pout1_data = out.get('pout1'); % Asumsi: pout1 adalah VSG
    pout2_data = out.get('pout2'); % Asumsi: pout2 adalah Droop
    qout1_data = out.get('qout1');
    qout2_data = out.get('qout2');
    fout1_data = out.get('fout1');
    fout2_data = out.get('fout2');
    vout_data  = out.get('vout');
    
    fprintf('Simulation completed successfully. Now plotting...\n');
    
catch ME
    fprintf('ERROR during simulation: %s\n', ME.message);
    return;
end

% --- 4. MEMBUAT PLOT (4 PLOT DALAM 1 FIGURE) ---
figure('Position', [100, 100, 1200, 800]); 

sgtitle('Parallel GFMI VSG-Droop Response to a Fault Event', ...
        'Interpreter', 'latex', 'FontSize', mainTitleSize, 'FontWeight', 'bold');

% Plot 1: PCC Active Power
ax1 = subplot(2, 2, 1);
% Plot Droop (biru) terlebih dahulu agar berada di lapisan bawah
plot(ax1, pout2_data.Time, pout2_data.Data, 'Color', color_inv2_droop, 'LineWidth', plotLineWidth);
hold(ax1, 'on'); 
% Timpa dengan plot VSG (merah) agar berada di lapisan atas
plot(ax1, pout1_data.Time, pout1_data.Data, 'Color', color_inv1_vsg, 'LineWidth', plotLineWidth);
hold(ax1, 'off');
ylabel('PCC Active Power (p.u.)', 'interpreter', 'latex', 'FontSize', labelFontSize);
xlabel('Time(s)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% Sesuaikan urutan legenda: label pertama untuk plot pertama, dst.
legend(ax1, 'Droop', 'VSG', 'Location', 'southeast', 'FontSize', legendFontSize);
xlim([0 2]);
grid on;

% Plot 2: PCC Reactive Power
ax2 = subplot(2, 2, 2);
plot(ax2, qout2_data.Time, qout2_data.Data, 'Color', color_inv2_droop, 'LineWidth', plotLineWidth);
hold(ax2, 'on');
plot(ax2, qout1_data.Time, qout1_data.Data, 'Color', color_inv1_vsg, 'LineWidth', plotLineWidth);
hold(ax2, 'off');
ylabel('PCC Reactive Power (p.u.)', 'interpreter', 'latex', 'FontSize', labelFontSize);
xlabel('Time(s)', 'interpreter', 'latex', 'FontSize', labelFontSize);
legend(ax2, 'Droop', 'VSG', 'Location', 'southeast', 'FontSize', legendFontSize);
xlim([0 2]);
grid on;

% Plot 3: Frequency
ax3 = subplot(2, 2, 3);
plot(ax3, fout2_data.Time, fout2_data.Data, 'Color', color_inv2_droop, 'LineWidth', plotLineWidth);
hold(ax3, 'on');
plot(ax3, fout1_data.Time, fout1_data.Data, 'Color', color_inv1_vsg, 'LineWidth', plotLineWidth);
hold(ax3, 'off');
ylabel('Frequency (Hz)', 'interpreter', 'latex', 'FontSize', labelFontSize);
xlabel('Time(s)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% Sesuaikan urutan legenda dan lokasi jika perlu
legend(ax3, 'Droop', 'VSG', 'Location', 'northeast', 'FontSize', legendFontSize);
xlim([0 2]);
grid on;

% Plot 4: PCC Voltage
ax4 = subplot(2, 2, 4);
plot(ax4, vout_data.Time, vout_data.Data, 'Color', color_pcc, 'LineWidth', plotLineWidth);
ylabel('PCC Voltage (p.u.)', 'interpreter', 'latex', 'FontSize', labelFontSize);
xlabel('Time(s)', 'interpreter', 'latex', 'FontSize', labelFontSize);
legend(ax4, 'PCC Voltage', 'Location', 'southeast', 'FontSize', legendFontSize);
xlim([0 2]);
grid on;

% --- 5. MENERAPKAN FORMATING DETAIL KE SEMUA PLOT ---
all_axes = [ax1, ax2, ax3, ax4];
for i = 1:length(all_axes)
    set(all_axes(i), ...
        'Box'         , 'on'       , ...
        'TickDir'     , 'out'      , ...
        'TickLength'  , [.007 .007] , ...
        'XMinorTick'  , 'on'       , ...
        'YMinorTick'  , 'on'       , ...
        'YGrid'       , 'on'       , ...
        'XGrid'       , 'on'       , ...
        'XColor'      , [0.06 0.06 0.03], ...
        'YColor'      , [0.06 0.06 0.03], ...
        'LineWidth'   , 1          , ...
        'FontSize'    , axisFontSize );
end

fprintf('All plots generated.\n');
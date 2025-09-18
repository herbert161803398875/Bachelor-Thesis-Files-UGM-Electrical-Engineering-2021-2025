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
kpvd = 0.5; %untuk scr 2.89 lg 29 work untuk droop juga
kivd = 10;

kpvq =0.1; %untuk scr 2.89 lg 29 work untuk droop juga
kivq =40;

%% Outer Loop Control Parameter 
Dp  = 0.045;
Dq  = 0.3;
Kd  = 23;
H   = 0.3 ; %s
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
Cs_pu = 0.3;

Rs = Rs_pu*Zb;
Cs = Cs_pu*Cb;

Zrg  = Rs;
Zcg  = 1i*(1/(2*pi*fn*Cs));
Zcfg = Zrg - Zcg;
Ycfg = 1/Zcfg;                                  
Ypug = Ycfg*Zb;


Lg_pu  = 0.5;
% Zconst = 0.5;
% XrXg   = 4;
% Lg_pu  = sqrt(Zconst^2/(1+XrXg^2));
% Rg_pu  = XrXg*Lg_pu;
%************************ BUS DATA STARTS *********************************

% bus data format
% bus: number, voltage(pu), angle(degree), p_gen(pu), q_gen(pu), p_load(pu), q_load(pu),
% G-shunt/Shunt Conductance (pu), B shunt/Shunt Susceptance  (p.u); bus_type
%      bus_type - 1, swing bus
%               - 2, generator bus (PV bus)
%               - 3, load bus (PQ bus)
% ---------------------------------------------------------------------
bus = [...
    01 1.0       0.00   0.5    0.00    0.00   0.00    0.00      0.00       2  999  -999;  % Type 2 (PV)(Inverter Bus)
    02 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu) imag(Ypu)  3  999  -999;  % LCL Filter Bus
    03 1.0       0.00   0.0    0.00    0.70   0.20    real(Ypug) imag(Ypug)  3  999  -999; 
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


% initial controller delay values for converters
% Just used when we use abc controller (in this case we dont use this at all)
wt0=0;
Matrix= [sin(wt0) cos(wt0) 1;
        sin(wt0-2*pi/3) cos(wt0-2*pi/3) 1;
        sin(wt0+2*pi/3) cos(wt0+2*pi/3) 1];      % dq to abc frame matrix (inverse park transform)
uabc0 = Vb*sqrt(2/3)*Matrix*[real(Vconv);imag(Vconv);0]/Vdc/2;

bus = [...
    01 1.0       0.00   0.5    0.00    0.00   0.00    0.00      0.00       1  999  -999;  % Type 2 (PV)(Inverter Bus)
    02 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu) imag(Ypu)  3  999  -999;  % LCL Filter Bus
    03 1.0       0.00   0.0    0.00    0.70   0.20    real(Ypug) imag(Ypug)  3  999  -999]; 
%************************ BUS DATA ENDS *********************************

%************************ LINE DATA STARTS *******************************
line =[...
    01   2    Rc_pu     Lc_pu     0    1     0;
    02   3    0         Lgf_pu    0    1     0]; % Saluran 2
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

Pref2        = -line_flow(4,4);
Qref2        = -line_flow(4,5);
% --- 0. DEFINISI WAKTU EVENT ---
% Waktu event untuk berbagai keperluan simulasi
ts1 = 0.5;
ts2 = 2.5;  % Momen transisi yang akan ditandai
ts3 = 4;
ts4 = 0;

% =========================================================================

% --- 1. PENGATURAN PARAMETER SIMULASI ---
% Nama model Simulink Anda
model_name = 'islanding_v'; 
% Definisikan nilai-nilai Dp yang akan diuji
kpvq_values = [1, 0.8,0.6, 0.4, 0.2, 0.1 ]; 

% --- 2. PENGATURAN GAYA PLOT ---
titleFontSize   = 16;
labelFontSize   = 14;
axisFontSize    = 12;
plotLineWidth   = 2;

% --- 3. MENJALANKAN SIMULASI (TIDAK DIUBAH DARI KODE ASLI ANDA) ---
fprintf('Running batch simulation for Dq values...\n');
try
    in = Simulink.SimulationInput(model_name);
    % Mengirim seluruh array Dp ke Simulink untuk simulasi batch
    in = in.setVariable('kpvq', kpvq_values); 
    out = sim(in);
    
    % Mengambil data hasil simulasi batch
    pout_data = out.get('pout');
    qout_data = out.get('qout');
    fout_data = out.get('fout');
    vout_data = out.get('vout');
    
    fprintf('Simulation completed successfully. Now plotting...\n');
catch ME
    fprintf('ERROR during simulation: %s\n', ME.message);
    return;
end

% --- 4. MEMBUAT 2 PLOT UTAMA DENGAN WARNA DINAMIS ---
% Membuat palet warna dan legenda secara otomatis
num_simulations = length(kpvq_values);
colors = lines(num_simulations);
legend_labels = {};
for i = 1:num_simulations
    % Format string diubah untuk menggunakan notasi LaTeX
    legend_labels{i} = sprintf('$D_p$ = %.3f', kpvq_values(i));
end

% === FIGURE 1: Active Power dan Frequency ===
figure('Name', 'Active Power and Frequency Response', 'Position', [50, 100, 600, 700]);

% Subplot untuk Active Power
ax1 = subplot(2, 1, 1);
hold(ax1, 'on');
for i = 1:num_simulations
    % Plot setiap kolom data dengan warna yang berbeda
    plot(ax1, pout_data.Time, pout_data.Data(:, i), 'Color', colors(i, :), 'LineWidth', plotLineWidth);
end
hold(ax1, 'off');
title('PCC Active Power');
ylabel('Active Power (p.u.)');
grid on;
legend(ax1, legend_labels, 'Location', 'best', 'Interpreter', 'latex');

% Subplot untuk Frequency
ax2 = subplot(2, 1, 2);
hold(ax2, 'on');
for i = 1:num_simulations
    plot(ax2, fout_data.Time, fout_data.Data(:, i), 'Color', colors(i, :), 'LineWidth', plotLineWidth);
end
hold(ax2, 'off');
title('VSG Frequency');
ylabel('Frequency (Hz)');
xlabel('Time(s)');
grid on;
legend(ax2, legend_labels, 'Location', 'best', 'Interpreter', 'latex');

% Menyatukan sumbu x untuk Figure 1
linkaxes([ax1, ax2], 'x');
xlim(ax1, [ts4 ts3]);


% === FIGURE 2: Reactive Power dan Voltage ===
figure('Name', 'Reactive Power and Voltage Response', 'Position', [800, 100, 600, 700]);

% Subplot untuk Reactive Power
ax3 = subplot(2, 1, 1);
hold(ax3, 'on');
for i = 1:num_simulations
    plot(ax3, qout_data.Time, qout_data.Data(:, i), 'Color', colors(i, :), 'LineWidth', plotLineWidth);
end
hold(ax3, 'off');
title('PCC Reactive Power');
ylabel('Reactive Power (p.u.)');
grid on;
legend(ax3, legend_labels, 'Location', 'best', 'Interpreter', 'latex');

% Subplot untuk Voltage
ax4 = subplot(2, 1, 2);
hold(ax4, 'on');
for i = 1:num_simulations
    plot(ax4, vout_data.Time, vout_data.Data(:, i), 'Color', colors(i, :), 'LineWidth', plotLineWidth);
end
hold(ax4, 'off');
title('PCC Voltage');
ylabel('PCC Voltage (p.u.)');
xlabel('Time(s)');
grid on;
legend(ax4, legend_labels, 'Location', 'best', 'Interpreter', 'latex');

% Menyatukan sumbu x untuk Figure 2
linkaxes([ax3, ax4], 'x');
xlim(ax3, [ts4 ts3]);

% Menerapkan ukuran font ke semua axes
set([ax1, ax2, ax3, ax4], 'FontSize', axisFontSize);

fprintf('All plots generated.\n');

% %% disini batas dimana simulink dapat dijalankan  
% % =========================================================================
% 
% % --- 1. PENGATURAN PARAMETER SIMULASI ---
% % Nama model Simulink Anda
% model_name = 'islanding_v'; 
% % Definisikan nilai parameter yang akan digunakan untuk simulasi tunggal
% % Anda bisa mengubah nilai ini sesuai kebutuhan
% Dp_value = [0.03, 0.04, 0.045, 0.05]; 
% 
% % --- 2. PENGATURAN GAYA PLOT (Bisa disesuaikan) ---
% titleFontSize   = 16;
% labelFontSize   = 14;
% axisFontSize    = 12;
% mainTitleSize   = 18;
% plotLineWidth   = 2;
% % Definisikan warna untuk setiap plot
% color1 = [0 0.4470 0.7410];
% color2 = [0.5500 0.1250 0.5980];
% color3 = [0.4660 0.6740 0.1880];
% color4 = 'k';
% 
% % --- 3. MENJALANKAN SIMULASI ---
% fprintf('Running simulation with Ki_d = %.2f...\n', Dp_value);
% try
%     in = Simulink.SimulationInput(model_name);
%     in = in.setVariable('Dp', Dp_value);
%     out = sim(in);
%     pout_data = out.get('pout');
%     qout_data = out.get('qout');
%     fout_data = out.get('fout');
%     vout_data = out.get('vout');
%     itopcc_data = out.get('itopcc');
%     ifrompcc_data = out.get('ifrompcc');
%     fprintf('Simulation completed successfully. Now plotting...\n');
% catch ME
%     fprintf('ERROR during simulation: %s\n', ME.message);
%     return;
% end
% 
% % --- 4. MEMBUAT PLOT (4 PLOT DALAM 1 FIGURE) ---
% figure('Position', [100, 100, 1200, 800]); 
% sgtitle(sprintf('GFMI VSG Control Response during Islanding Event', Dp_value), ...
%         'Interpreter', 'latex', 'FontSize', mainTitleSize, 'FontWeight', 'bold');
% 
% % Plot 1: PCC Active Power
% ax1 = subplot(2, 2, 1);
% plot(ax1, pout_data.Time, pout_data.Data, 'Color', color1, 'LineWidth', plotLineWidth);
% ylabel('PCC Active Power (p.u.)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% xlabel('Time(s)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% xlim([ts4 ts3]);
% grid on;
% 
% % Plot 2: PCC Reactive Power
% ax2 = subplot(2, 2, 2);
% plot(ax2, qout_data.Time, qout_data.Data, 'Color', color2, 'LineWidth', plotLineWidth);
% ylabel('PCC Reactive Power (p.u.)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% xlabel('Time(s)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% xlim([ts4 ts3]);
% grid on;
% 
% % Plot 3: Droop Frequency
% ax3 = subplot(2, 2, 3);
% plot(ax3, fout_data.Time, fout_data.Data, 'Color', color3, 'LineWidth', plotLineWidth);
% ylabel('VSG Frequency (Hz)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% xlabel('Time(s)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% xlim([ts4 ts3]);
% grid on;
% 
% % Plot 4: PCC Voltage
% ax4 = subplot(2, 2, 4);
% plot(ax4, vout_data.Time, vout_data.Data, 'Color', color4, 'LineWidth', plotLineWidth);
% ylabel('PCC Voltage (p.u.)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% xlabel('Time(s)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% xlim([ts4 ts3]);
% grid on;
% 
% % --- 5. MENERAPKAN FORMATING DETAIL & GARIS EVENT KE SEMUA PLOT ---
% all_axes = [ax1, ax2, ax3, ax4];
% for i = 1:length(all_axes)
% 
%     % =================== KODE BARU YANG SUDAH DISIMPLIFIKASI ===================
%     % Menambahkan garis vertikal pada t = ts2 tanpa label teks
%     hold(all_axes(i), 'on'); % Memastikan plot tidak terhapus
%     xline(all_axes(i), ts1, '--r', 'LineWidth', 2.5, 'Color', [1 0 0]);
%     hold(all_axes(i), 'off');
%     % ============================================================================
% 
%     % Menerapkan properti visual pada setiap sumbu (axes)
%     set(all_axes(i), ...
%         'Box'         , 'on'       , ...
%         'TickDir'     , 'out'      , ...
%         'TickLength'  , [.007 .007] , ...
%         'XMinorTick'  , 'on'       , ...
%         'YMinorTick'  , 'on'       , ...
%         'YGrid'       , 'on'       , ...
%         'XGrid'       , 'on'       , ...
%         'XColor'      , [0.06 0.06 0.03], ...
%         'YColor'      , [0.06 0.06 0.03], ...
%         'LineWidth'   , 1          , ...
%         'FontSize'    , axisFontSize );
% end
% 
% fprintf('All plots generated.\n');


% figure('Position', [150, 150, 1000, 700], 'Name', 'Current'); % Membuat figure baru
% 
% % Judul utama untuk keseluruhan figure (opsional, bisa dihapus jika tidak perlu)
% sgtitle('PCC Current during Islanding and Reconnect to Grid Event', 'Interpreter', 'latex', 'FontSize', mainTitleSize, 'FontWeight', 'bold');
% 
% % --- Plot Atas: Arus itopcc ---
% ax_itop = subplot(2, 1, 1); % Membuat subplot di posisi atas (2 baris, 1 kolom, plot ke-1)
% plot(ax_itop, itopcc_data.Time, itopcc_data.Data, 'Color', color1, 'LineWidth', plotLineWidth);
% 
% % Judul yang bisa dikonfigurasi untuk plot atas
% title('Current from Inverter to PCC-Load', 'Interpreter', 'latex', 'FontSize', titleFontSize); 
% ylabel('Current (p.u.)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% % xlabel tidak ditaruh di sini agar plot terlihat bersih
% xlim([ts4 ts3]);
% grid on;
% 
% % --- Plot Bawah: Arus ifrompcc ---
% ax_ifrom = subplot(2, 1, 2); % Membuat subplot di posisi bawah (2 baris, 1 kolom, plot ke-2)
% plot(ax_ifrom, ifrompcc_data.Time, ifrompcc_data.Data, 'Color', color2, 'LineWidth', plotLineWidth);
% 
% % Judul yang bisa dikonfigurasi untuk plot bawah
% title('Current from Grid to PCC-Load', 'Interpreter', 'latex', 'FontSize', titleFontSize);
% ylabel('Current (p.u.)', 'interpreter', 'latex', 'FontSize', labelFontSize);
% xlabel('Time(s)', 'interpreter', 'latex', 'FontSize', labelFontSize); % xlabel hanya di plot paling bawah
% xlim([ts4 ts3]);
% grid on;
% 
% % --- Menerapkan Formatting Detail agar Konsisten ---
% all_axes_fig2 = [ax_itop, ax_ifrom]; % Mengumpulkan handle dari kedua subplot baru
% for i = 1:length(all_axes_fig2)
%     % Menambahkan garis event vertikal (konsisten dengan plot pertama)
%     hold(all_axes_fig2(i), 'on'); 
%     xline(all_axes_fig2(i), ts1, '--r', 'LineWidth', 2.5, 'Color', [1 0 0]);
%     hold(all_axes_fig2(i), 'off');
% 
%     % Menerapkan semua properti visual yang sama
%     set(all_axes_fig2(i), ...
%         'Box'         , 'on'       , ...
%         'TickDir'     , 'out'      , ...
%         'TickLength'  , [.007 .007] , ...
%         'XMinorTick'  , 'on'       , ...
%         'YMinorTick'  , 'on'       , ...
%         'YGrid'       , 'on'       , ...
%         'XGrid'       , 'on'       , ...
%         'XColor'      , [0.06 0.06 0.03], ...
%         'YColor'      , [0.06 0.06 0.03], ...
%         'LineWidth'   , 1          , ...
%         'FontSize'    , axisFontSize );
% end
% 
% fprintf('PCC current subplot figure generated.\n');
% %% ==================================================
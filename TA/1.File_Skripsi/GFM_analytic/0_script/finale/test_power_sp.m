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

XrXg        = 0.0;
Lgrid_pu    = 0.285174;
Rgrid_pu    = Lgrid_pu*XrXg;
Rgrid       = Rgrid_pu *Zb;

% Zconst = 0.5;
% XrXg  = 0.3;
% Lgrid_pu = sqrt(Zconst^2/(1+XrXg^2));
% Rgrid_pu = XrXg*Lg_pu;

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
Cs_pu = 0.2;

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

% kpvd = 0.1; 
% kivd = 50;
% 
% kpvq = 0.1;    
% kivq = 50;

% kpvd1 = 0.1; 
% kivd1 = 10;
% 
% kpvq1 = 0.45;    
% kivq1 = 50;   
% 
% kpvd2 = 0.1; 
% kivd2 = 10;
% 
% kpvq2 = 0.45;    
% kivq2 = 50; 

kpvd1 = 0.1; 
kivd1 = 10;  % 10 untuk vsg, 100 untuk droop

kpvq1 = 0.1;    
kivq1 = 100;   

kpvd2 = 0.1; 
kivd2 = 10;

kpvq2 = 0.1;    
kivq2 = 100; 


%untuk  double droop dan Line 0.5 pu (scr = 2)

Kpp = 1;
Kip = 100;

Kpq=1;
Kiq=100;

%% Calculate Outer Loop Control Parameter     
Dp  = 0.05;
Dq  = 0.3;
H   = 0.5;
Kd  = 120; 
kiq = 0.001; 

Dp1 = Dp;
Dq1 = Dq;

Dp2 = Dp;
Dq2 = Dq;

mu=0.01;
%% Plot eigen loci : 
P1x       = [0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1];
P2x       = [1 0.9 0.8 0.7 0.6 0.5 0.4 0.3 0.2 0.1 0];
n         = length(P1x);           % sudah ada
cmap      = jet(n);                  % ⬅️ buat colormap (atau lines(n))
eigen_all = cell(n,1);               % penampung eigenvalue tiap titik
% (opsional) jika ingin legend warna kontinu berbasis Lg_pu:
labelsCB = string(P1x);           % label untuk color-bar
figure;
for idx = 1:n
    P1 =P1x(idx);
    P2 =P2x(idx);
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
        01 1.0       0.00   P1     0.00    0.00   0.00    0.00       0.00       2  999  -999;  % Inverter Bus 1
        02 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu)  imag(Ypu)  3  999  -999;  % LCL Filter Bus 1
        03 1.0       0.00   0.0    0.00    0.60   0.20    real(Ypug) imag(Ypug) 3  999  -999;  % PCC Bus
        04 1.0       0.00   P2     0.00    0.00   0.00    0.00       0.00       2  999  -999;  % Inverter Bus 2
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
    Vinf = V0(6,1);
    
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
    
    Pref1_2 = Pref1*1.3;
    Pref2_2 = Pref2*1.3;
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
    kp_PLL = 60; ki_PLL = 1400; 

%% eigen plot
    display ("aloha")
    modelName = 'GFM_PAR_NU';
    load_system(modelName);
    opPoint = operpoint(modelName);
    io  = getlinio(modelName);
    G   = linearize(modelName,opPoint,io);
    [A,B,C,D] = ssdata(G);
    % ---------- eigen & participation ----------
    [V,Dr] = eig(A);
    lambda = diag(Dr);

    eigen = eig(A);
    eigen_all{idx}=eigen;
    plot(eigen, 'x', 'MarkerSize', 10, 'LineWidth', 1.25, 'Color', cmap(idx,:));
    hold on;

end

%% ================================================================
%  BAGIAN PLOTTING BARU (Revisi 4: Legend Berpasangan P1 & P2)
%  ================================================================

% --- Inisialisasi untuk Legend ---
h_plots = gobjects(n, 1); % Array untuk menampung handle plot
legend_labels = strings(n, 1); % Array untuk menampung teks legend

% 1. Buat Figure baru
figure('Position', [100, 100, 1300, 600]); % Membuat figure lebih lebar dan tinggi

% 2. Buat Panel Kiri (Tampilan Penuh)
%---------------------------------------------
% Format: [posisi_kiri, posisi_bawah, lebar, tinggi]
ax1 = subplot('Position', [0.05, 0.1, 0.4, 0.8]); % Penyesuaian posisi kiri
hold(ax1, 'on'); 

for idx = 1:n
    eigen = eigen_all{idx};
    % Plot dan simpan handle-nya untuk legend
    h_plots(idx) = plot(ax1, real(eigen), imag(eigen), 'x', 'MarkerSize', 10, 'LineWidth', 1.25, 'Color', cmap(idx,:));
    
    % ==================================================================
    % PERUBAHAN UTAMA DI SINI: Membuat label legend berpasangan
    % ==================================================================
    legend_labels(idx) = sprintf('P1=%.1f | P2=%.1f', P1x(idx), P2x(idx));
end

hold(ax1, 'off');
grid(ax1, 'on');
xlabel(ax1, 'Real Part (Hz)');
ylabel(ax1, 'Imaginary Part (Hz)');

% ==================================================================
% PERUBAHAN UTAMA DI SINI: Mengatur posisi judul secara proporsional
% ==================================================================
% Buat judul
t1 = title(ax1, 'Eigenvalue Trajectory Plot (VSG-Droop) Power Variation ($\sum P = 1$ (p.u.))', 'Interpreter', 'latex');

% Dapatkan batas atas dari sumbu Y pada plot ax1
yLimit_ax1 = get(ax1, 'YLim');
yMax = yLimit_ax1(2); % Ambil nilai maksimumnya

% Atur posisi Y dari judul agar sedikit di atas batas atas plot
% (misalnya 5% dari tinggi plot di atasnya)
% Anda bisa mengubah nilai 1.05 ini jika perlu (misal: 1.1 untuk lebih tinggi)
t1.Position(2) = yMax * 1.05; 


% Tambahkan Legend ke panel utama ini
lgd = legend(ax1, h_plots, legend_labels, 'Location', 'northwest', 'FontSize', 8);
title(lgd, 'Dispatch Power (p.u.)');


% 3. Buat Panel Kanan Atas (Zoom 1: Synchronization Mode)
%---------------------------------------------
ax2 = subplot('Position', [0.5, 0.55, 0.5, 0.35]); % Penyesuaian posisi [kiri, bawah, lebar, tinggi]
hold(ax2, 'on');

for idx = 1:n
    eigen = eigen_all{idx};
    plot(ax2, real(eigen), imag(eigen), 'x', 'MarkerSize', 10, 'LineWidth', 1.25, 'Color', cmap(idx,:));
end

hold(ax2, 'off');
grid(ax2, 'on');
xlabel(ax2, 'Real Part (Hz)');
ylabel(ax2, 'Imaginary Part (Hz)');
title(ax2, 'Zoom: Synchronization Mode 1 $\lambda_{sync}$', 'Interpreter', 'latex');
% Atur rentang sumbu untuk zoom 1
xlim(ax2, [-3.535 -3.45]);
ylim(ax2, [-12.2 12.2]);


% 4. Buat Panel Kanan Bawah (Zoom 2: Synchronization Mode 2)
%---------------------------------------------
ax3 = subplot('Position',  [0.5, 0.1, 0.5, 0.35]); % Posisi di kanan bawah
hold(ax3, 'on');

for idx = 1:n
    eigen = eigen_all{idx};
    plot(ax3, real(eigen), imag(eigen), 'x', 'MarkerSize', 10, 'LineWidth', 1.25, 'Color', cmap(idx,:));
end

hold(ax3, 'off');
grid(ax3, 'on');
xlabel(ax3, 'Real Part (Hz)');
ylabel(ax3, 'Imaginary Part (Hz)');
title(ax3, 'Zoom: Synchronization Mode 2 $\lambda_{sync}$', 'Interpreter', 'latex');
% Atur rentang sumbu untuk zoom 2
xlim(ax3, [-0.8 -0.52]);
ylim(ax3, [-13.1 13.1]);

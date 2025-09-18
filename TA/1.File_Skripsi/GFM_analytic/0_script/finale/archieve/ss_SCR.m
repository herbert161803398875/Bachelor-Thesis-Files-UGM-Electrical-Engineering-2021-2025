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
Lgs         = 1 / (Xc2Xg_ratio * Cf * (wsw^2)); % Inductance (H)
Lg_line     = 0.0040; %0.0049-0.001 ;
Lg          = Lgs + Lg_line;
Lg_pu       = Lg/Lb;                            % Per-unit inductance
Lg_pu       = Lg_pu; 
ka = 0.1;
term1 = Lc / ((0.5 * wsw)^2 * Lc * Cf - 1);
term2 = (1 + 1/ka) / (Cf * wsw^2);
% Tentukan nilai Lg minimal
Lg_min = max(term1, term2);
%% Calculate Resonant Frequency
wres = sqrt((Lc + Lgs) / (Lc * Lgs * Cf));  % Resonant frequency (rad/s)
%% Calculate Rf
Rf    = 1 / (3 * Cf * wres);                  % Resistance (ohms)
Rf_pu = Rf / Zb;                              % Per-unit resistance
%% Calculate Rc
Rc    = 1.0000e-05;
Rc_pu = Rc / Zb;
XrXg  = 0;
Rg_pu = Lg_pu*XrXg;
Rg    = Rg_pu *Zb;
scr0   = 1/abs(Rg_pu+1i*Lg_pu);
r_x   = Rg_pu/Lg_pu;
%% Calculate Choke filter parameters (pu)
X     = Lc_pu + Lgs/Lb;                        % Choke filter parameters (pu)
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
Dp  = 0.02;
Dq  = 0.3;
Kd  = 50;
H   = 1.2 ; %s
kiq = 0.1; 
J   = 2*H*Sb/(wb)^2;
mu  = 0.005;
%% shunt
Zr  = Rf;
Zc  = 1i*(1/(2*pi*fn*Cf));
Zcf = Zr - Zc;
Ycf = 1/Zcf;                                   % admitance RC filter
Ypu = Ycf*Zb;                                  % (Gshunt + jBshunt p.u.)
%% Eigen Loci Things :
Lg_pux    = linspace(0.05, 1, 20);
n         = length(Lg_pux);           % sudah ada
cmap      = jet(n);                  % ⬅️ buat colormap (atau lines(n))
eigen_all = cell(n,1);               % penampung eigenvalue tiap titik
% (opsional) jika ingin legend warna kontinu berbasis Lg_pu:
labelsCB = string(Lg_pux);           % label untuk color-bar
figure;
XrXg  = 0;

for idx = 1:n
    Lg_pu = Lg_pux(idx);               % overwrite menjadi skalar
    %% load flow
    Rg_pu = XrXg *Lg_pu;
    bus = [...
        01 1.0       0.00   1.0    0.00    0.00   0.00    0.00      0.00       2  999  -999;  % Type 2 (PV)(Inverter Bus)
        02 1.0       0.00   0.0    0.00    0.40   0.20    real(Ypu) imag(Ypu)  3  999  -999;  % LCL Filter Bus
        03 1.0       0.00   0.0    0.00    0.00   0.00    0.00      0.00       1  999  -999]; % Slack(SMIB Grid) Bus
    line =[...
        01   2    Rc_pu     Lc_pu      0    1     0;
        02   3    Rg_pu     Lg_pu      0    1     0]; 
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
    
    %% Network initialization 
    V           = bus_sol(:,2);
    theta       = bus_sol(:,3)*deg_rad;
    first_theta = theta(1);
    V0          = V.*(cos(theta)+ 1i*sin(theta));  % bus 1 converter, bus 2 lcl filter, bus 3 infinite bus
    
    Pref        = -line_flow(3,4);
    Qref        = -line_flow(3,5);
    
    disp("ALOHA");
    disp(idx);
    Vref        = V(3,1);
    %% Control states intialization
    % Voltage components
    Vconv = V0(1,1);                                % Converter control block initial value 
    Vlcl  = V0(2,1);
    Vinf  = V0(3,1);
    Vpcc0 = Vlcl;
    
    % Current components
    % with this If+Ic=Ig
    Ic         = (Vconv-Vlcl)/(Rc_pu+1i*Lc_pu);          % Initial value of current that pass the LcRc
    Z_pu       = Rg_pu + 1i*Lg_pu;
    Ig         = (Vlcl - Vinf) / Z_pu;
    Icf        = -Vlcl*Ypu;
    Vcf0       = Vlcl+Rf_pu*Icf;                         % Initial value of Vpcc
    
    % Converting Associated Variables to Control RF
    % Reference angle (infinite bus angle)
    theta_ref = theta(2,1); 
    % PCC voltage in the rotating reference frame :
    Vpcc_c    = Vlcl * exp(-1i*theta_ref); 
    % Conv voltage in the rotating reference frame:
    Vconv_c   = Vconv * exp(-1i*theta_ref);
    % Grid current in the rotating reference frame:
    Ipcc_c = Ic * exp(-1i*theta_ref);           % Initial Value of current that goes to the grid      
    kfi    = 0;  
    kffi   = 0;
    fac    = 0;
    
    YL       = diag((bus(:,6)-1i*bus(:,7))./V.^2)    ;%Constant Impedence Load model

    Zload_pu       = inv(YL(2,2));
    I_load         = Vpcc0/Zload_pu;
    I_loadc        = I_load * exp(-1i*theta_ref); 
    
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


    %     % 1. Pastikan seluruh variabel & IC sudah ada di workspace
    % set_param('test_ss_infload1','SimulationCommand','update');   % refresh mask
    
    % 2. Dapatkan operating-point lalu linearise
    modelName = 'test_ss_infload1';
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

% Labels and title
title('Eigenvalue Loci Plot-Droop : $L_g$ Variation (P = 1.0 p.u.)', ...
      'Interpreter', 'latex', ...
      'FontSize', 14);
xlabel('Real Part', 'Interpreter', 'latex');
ylabel('Imaginary Part', 'Interpreter', 'latex');
% title('Eigenvalue Evolution Over Iterations');
grid on;
axis tight;

colormap(cmap);
cb = colorbar;
cb.Label.Interpreter = 'latex';  % Enable LaTeX formatting
cb.Label.String = '$L_g^{pu}$';
cb.Label.FontWeight = 'bold';          % Make label bold
cb.Label.FontSize = 14;         
cb.Label.Position = [0.5, 1.05, 0];   % Move label above the colorbar (tweak Y value if needed)
cb.Label.Rotation = 0;             % Set label horizontal (rotation = 0)
cb.Label.HorizontalAlignment = 'center'; % Center alignment
cb.Ticks      = linspace(0,1,n);
cb.TickLabels = labelsCB;           % tampilkan nilai Lg_pu





wt0=0;
Matrix= [sin(wt0) cos(wt0) 1;
        sin(wt0-2*pi/3) cos(wt0-2*pi/3) 1;
        sin(wt0+2*pi/3) cos(wt0+2*pi/3) 1];      % dq to abc frame matrix (inverse park transform)
uabc0 = Vb*sqrt(2/3)*Matrix*[real(Vconv);imag(Vconv);0]/Vdc/2;



%untuk DROOP P = 1pu,  

% [x y width height], normalized units
inset0 = axes('Position', [0.15 0.6 0.25 0.25]); % [left bottom width height]
box on;
hold on;
for k = 1:n
    plot(real(eigen_all{k}), imag(eigen_all{k}), 'x', ...
         'Color', cmap(k,:), 'MarkerSize', 10, 'LineWidth', 1.5);
end

% Set zoomed region — adjust as needed
xlim([-64, 2]);
ylim([-35, 35]);
grid on;


% [x y width height], normalized units
inset1 = axes('Position', [0.15 0.25 0.25 0.25]); % [left bottom width height]
box on;
hold on;

for k = 1:n
    plot(real(eigen_all{k}), imag(eigen_all{k}), 'x', ...
         'Color', cmap(k,:), 'MarkerSize', 10, 'LineWidth', 1);
end
% Set zoomed region — adjust as needed
xlim([-64, -40]);
ylim([-15, 15]);
grid on;


% % [x y width height], normalized units
% inset2 = axes('Position', [0.2 0.15 0.2 0.2]); % [left bottom width height]
% box on;
% hold on;
% for k = 1:n
%     plot(real(eigen_all{k}), imag(eigen_all{k}), 'x', ...
%          'Color', cmap(k,:), 'MarkerSize', 10, 'LineWidth', 1.5);
% end
% 
% % Set zoomed region — adjust as needed
% xlim([-70, -25]);
% ylim([-0.5, 0.5]);
% grid on;
% 
% 
% % [x y width height], normalized units
% inset3 = axes('Position', [0.5 0.15 0.2 0.2]); % [left bottom width height]
% box on;
% hold on;
% for k = 1:n
%     plot(real(eigen_all{k}), imag(eigen_all{k}), 'x', ...
%          'Color', cmap(k,:), 'MarkerSize', 10, 'LineWidth', 1.5);
% end
% 
% % Set zoomed region — adjust as needed
% xlim([-64, 40]);
% ylim([-15, 15]);
% grid on;
% 




% %%untuk droop 0.5 pu
% 
% % % [x y width height], normalized units
% % inset1 = axes('Position', [0.2 0.6 0.25 0.25]); % [left bottom width height]
% % box on;
% % hold on;
% % 
% % for k = 1:n
% %     plot(real(eigen_all{k}), imag(eigen_all{k}), 'x', ...
% %          'Color', cmap(k,:), 'MarkerSize', 10, 'LineWidth', 1);
% % end
% % % Set zoomed region — adjust as needed
% % xlim([-112.8 -110.8]);
% % ylim([-3000, 3000]);
% % grid on;
% 
% 
% % [x y width height], normalized units
% inset2 = axes('Position', [0.5 0.65 0.2 0.2]); % [left bottom width height]
% box on;
% hold on;
% for k = 1:n
%     plot(real(eigen_all{k}), imag(eigen_all{k}), 'x', ...
%          'Color', cmap(k,:), 'MarkerSize', 10, 'LineWidth', 1.5);
% end
% 
% % Set zoomed region — adjust as needed
% xlim([-70, -25]);
% ylim([-0.5, 0.5]);
% grid on;
% 
% 
% % [x y width height], normalized units
% inset3 = axes('Position', [0.5 0.15 0.2 0.2]); % [left bottom width height]
% box on;
% hold on;
% for k = 1:n
%     plot(real(eigen_all{k}), imag(eigen_all{k}), 'x', ...
%          'Color', cmap(k,:), 'MarkerSize', 10, 'LineWidth', 1.5);
% end
% 
% % Set zoomed region — adjust as needed
% xlim([-10, 0]);
% ylim([-0.5, 0.5]);
% grid on;


 %untuk vsg P = 1pu, kd = 50, dan H=1.2s  
% 
% % [x y width height], normalized units
% inset0 = axes('Position', [0.15 0.6 0.25 0.25]); % [left bottom width height]
% box on;
% hold on;
% for k = 1:n
%     plot(real(eigen_all{k}), imag(eigen_all{k}), 'x', ...
%          'Color', cmap(k,:), 'MarkerSize', 10, 'LineWidth', 1.5);
% end
% 
% % Set zoomed region — adjust as needed
% xlim([-80, 2]);
% ylim([-25,25]);
% grid on;
% 
% 
% % [x y width height], normalized units
% inset1 = axes('Position', [0.15 0.3 0.25 0.25]); % [left bottom width height]
% box on;
% hold on;
% 
% for k = 1:n
%     plot(real(eigen_all{k}), imag(eigen_all{k}), 'x', ...
%          'Color', cmap(k,:), 'MarkerSize', 10, 'LineWidth', 1);
% end
% % Set zoomed region — adjust as needed
% xlim([-20, 2]);
% ylim([-25, 25]);
% grid on;
% 
% 
% % [x y width height], normalized units
% inset2 = axes('Position', [0.2 0.15 0.2 0.2]); % [left bottom width height]
% box on;
% hold on;
% for k = 1:n
%     plot(real(eigen_all{k}), imag(eigen_all{k}), 'x', ...
%          'Color', cmap(k,:), 'MarkerSize', 10, 'LineWidth', 1.5);
% end
% 
% % Set zoomed region — adjust as needed
% xlim([-70, -25]);
% ylim([-0.5, 0.5]);
% grid on;
% 
% 
% % [x y width height], normalized units
% inset3 = axes('Position', [0.5 0.15 0.2 0.2]); % [left bottom width height]
% box on;
% hold on;
% for k = 1:n
%     plot(real(eigen_all{k}), imag(eigen_all{k}), 'x', ...
%          'Color', cmap(k,:), 'MarkerSize', 10, 'LineWidth', 1.5);
% end
% 
% % Set zoomed region — adjust as needed
% xlim([-10, 0]);
% ylim([-0.5, 0.5]);
% grid on;


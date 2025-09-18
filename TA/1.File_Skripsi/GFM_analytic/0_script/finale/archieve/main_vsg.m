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
Vbase2=150e3;
Mvabase = 100; %for load flow (MVA)
Sn=Mvabase*1e6;
Sdfig=2; %Turbine capacity (MVA)
ngen=50;
Com_level=0.3; %compensation level
% Com_level = 0.4;
Com_level2=0.3; %0.52-0.55 --> slow unstable SSR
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

%% GFM Filter Base Value
Sb=Sn;
wb=2*pi*fb;
wsw=2*pi*fsw;
Vb=Vbase2;              % Converter V base
Ib=Sb/(sqrt(3)*Vb);     % Converter I base
Zb=Vb^2/Sb;             % Converter Z base
Lb=Zb/wb;               % Converter L base
Cb=1/(Zb*wb);           % Converter C base

%% GFM Line 1 Calculation
Imax=sqrt(2/3)*Sn/Vb;
DImax=Imax/10;
Lc=Vdc_conv/(6*DImax*fsw);
if Lc>0.2*Lb
    Lc=0.2*Lb;
elseif Lc<0.1*Lb
    Lc=0.1*Lb;
end
Lc_pu=Lc/Lb;
% Rc=0;
Rc =1.0000e-05;
Rc_pu = Rc/Zb;

%% C Selection
Cf = 0.05*Sn/(2*pi*fb*Vbase2^2);
Cf_pu=Cf/Cb;

%% GFM L2 Calculation
Xc2Xg_ratio=0.5;
% Xc2Xg_ratio=0.1;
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
% Rf = 0;
Rf_pu=Rf/Zb;

%% Network Initialization and Load Flow Parameters
% Transmission Line
% km = 250;
% km = 100:20:300;
km=300;
% km=50;
% km = 100:75:250;
% km = 300:-100:100;

% Shunt Variables for LCL Filter (C)
Zcf=Rf-1i*(1/(2*pi*fb*Cf));
Ycf=1/Zcf;
Ypu=Ycf*Zb;

% Cmain = 0.02;
% Cmain = 5;
Cmain = 0.1;

Rmain = 0;

% Shunt Variables for Bus 3 Line
C3_pu = Cmain;
C3 = C3_pu*Cb;
% R3 = 100;
R3 = Rmain;
R3_pu = R3/Zb;
Zc3=R3-1i*(1/(2*pi*fb*C3));
Ypu3 = (1/Zc3)*Zb;

%Shunt Variables for Bus 6 Line
C6_pu = Cmain;
C6 = C6_pu*Cb;
R6 = Rmain;
R6_pu = R6/Zb;
Zc6 = R6-1i*(1/(2*pi*fb*C6));
Ypu6 = (1/Zc6)*Zb;

%% Perform Loadflow

% Pdfig = 0.5; %DFIG output
% Pdfig = 0.5:0.1:0.6;

L_line = 0.001800*km;
Rline = 0.000573*km;
% Rline = 0;

% PL = [0.8,0.8]; 
% QL = [0.1,0.1];

n = length(km);
cmap = jet(n);
weight=zeros(n,1);
eigen_all=cell(n,1);

Pconv = zeros(n,1);
Qconv = zeros(n,1);

Zload_pu = zeros(n,1);
Zload2_pu = zeros(n,1);

figure;

for idx = 1:n

    % Pgen = ngen*Sdfig*Pdfig/Mvabase;
    
    %************************ BUS DATA STARTS ********************************
    % bus data format
    % bus: number, voltage(pu), angle(degree), p_gen(pu), q_gen(pu),
    %      p_load(pu), q_load(pu),G-shunt (p.u), B shunt (p.u); bus_type
    %      bus_type - 1, swing bus
    %               - 2, generator bus (PV bus)
    %               - 3, load bus (PQ bus)
    % ---------------------------------------------------------------------
    % bus=[...
    %     1, 1.02 ,  0, Pgen ,   0,  0    ,   0   ,    0.0       ,  0.1       ,  2;
    %     2, 1    ,  0,  0.0 ,   0,  0    ,   0   ,      0       ,    0       ,  3;
    %     3, 1    ,  0,    0 ,   0,  0.8  ,  0.1  ,  real(Ypu3)  , imag(Ypu3) ,  3;
    %     4, 1.02 ,  0,  0.2 ,   0,  0    ,   0   ,      0       ,    0       ,  2;
    %     5, 1    ,  0,  0.0 ,   0,  0    ,   0   ,  real(Ypu)   , imag(Ypu)  ,  3;
    %     6, 1    ,  0,  0.0 , 0.0,  1    ,  0.2  ,       0      ,        0   ,  1];

    % GRID-CONNECTED
    bus=[...
        1, 1.00 ,  0,  0.5 ,   0,  0    ,   0   ,      0       ,    0       ,  2;
        2, 1    ,  0,  0.0 ,   0,  0    ,   0   ,  real(Ypu)   , imag(Ypu)  ,  3;
        3, 1    ,  0,    0 ,   0,  0.8  ,  0.1  ,  real(Ypu3)  , imag(Ypu3) ,  3;
        4, 1.00 ,  0,  0.0 , 0.0,  1    ,  0.2  ,       0      ,        0   ,  1];
    
    % % ISOLATED
    % bus=[...
    %     1, 0.96 ,  0,  1.0 ,   0,  0    ,   0   ,      0       ,    0       ,  1;
    %     2, 1    ,  0,  0.0 ,   0,  0    ,   0   ,  real(Ypu)   , imag(Ypu)  ,  3;
    %     3, 1    ,  0,    0 ,   0,  PL(idx)  ,  QL(idx)  ,  real(Ypu3)  , imag(Ypu3) ,  3;
    %     4, 1    ,  0,  0.0 , 0.0,  1    ,  0.2  ,  real(Ypu6)  , imag(Ypu6) ,  3];

    %*********************** BUS DATA ENDS *********************************
    
    
    %************************ LINE DATA STARTS *******************************
    % line data format
    % line: from bus, to bus, resistance(pu), reactance(pu),
    %       line charging(pu), tap ratio
    
    % line=[...
    %     1   ,   2   ,   0.05    ,       0.5     , 0;
    %     2   ,   3   ,    0      , -0.5*Com_level, 0;
    %     3   ,   5   ,    0      ,     L2_pu     , 0;
    %     4   ,   5   ,  Rc_pu    ,     Lc_pu     , 0;
    %     3   ,   6   , Rline(idx),  L_line(idx)  , 0];

    line=[...
        3   ,   2   ,    0      ,     L2_pu     , 0;
        1   ,   2   ,  Rc_pu    ,     Lc_pu     , 0;
        3   ,   4   , Rline(idx),  L_line(idx)  , 0];

    % *********************** LINE DATA ENDS ********************************
    
    % DFIG_Data
    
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
    % Vref = V(3,1);
    Vref = V(2,1);
    Vpcc = V0(3,1);
    Vconv = V0(1,1);
    Vlcl = V0(2,1);
    Vgrid = V0(4,1);
    
    % Bus 3 Shunt Initialization
    Icpcc=-Vpcc*Ypu3;
    Vc3 = Vpcc+Icpcc*R3_pu;

    % Bus 6 Shunt Initialization
    Ic6 = -Vgrid*Ypu6;
    Vc6 = Vgrid+Ic6*R6_pu;
   
    % Load 1 Initialization
    YL=diag((bus(:,6)-1i*bus(:,7))./V.^2);%Constant Impedence Load model
    Zload_pu(idx,1) = inv(YL(3,3));
    I_load = Vpcc/Zload_pu(idx,1);

    % Line Current Initialization
    Igrid=(Vpcc-Vgrid)/(Rline(idx)+1i*L_line(idx));
    % Igrid=(Vpcc-Vgrid)/(Rline(1)+1i*L_line(1));

    % Load 2 Initialization
    Zload2_pu(idx,1) = inv(YL(4,4));
    I_load_2 = Vgrid/Zload2_pu(idx,1);
    
    %% Initialize DFIG and Inverter
    % DFIG_Init

    % VSG_init
    % VSG_init_PCC
    VSG_init_new

    % GFM_init % GFM initialization
    % GFL_init % GFL initialization
    
    %% PLL
    % kp_PLL = 1;
    % ki_PLL = 1400;
    
    % vwind(idx) = Vw0;
    % Qstat(idx) = Qs0;
    Pconv(idx) = Pref;
    Qconv(idx) = Qref;
    
    % % SCR PCC
    % Zline = Rline(idx)+1i*L_line(idx);
    % Zsh = 1/Ypu3;
    % Zp = Zsh*Zload_pu(idx)/(Zsh+Zload_pu(idx));
    % Zscr = Zp*Zline/(Zp+Zline);
    % SCR(idx) = 1/abs(Zscr);
    

    L_line(idx);
    Rline(idx);

    sys = linmod('Inverter_Infinite_dq');
    eigen = eig(sys.a);
    eigen_all{idx}=eigen;
    eigen
    plot(eigen, 'x', 'MarkerSize', 5, 'LineWidth', 1, 'Color', cmap(idx,:));
    hold on;
end

% Labels and title
xlabel('Real Part', 'Interpreter', 'latex');
ylabel('Imaginary Part', 'Interpreter', 'latex');
% title('Eigenvalue Evolution Over Iterations');
grid on;
axis tight;

% rectangle('Position', [-300, -3000, 320, 6000], ...
%           'EdgeColor', 'black', 'LineWidth', 1, 'LineStyle', ':');
% annotation('arrow', [0.73 0.45], [0.525 0.725], ...
%            'Color', 'black', 'LineWidth', 1,'LineStyle',':');

colormap(cmap);
cb = colorbar;
cb.Label.Interpreter = 'latex';  % Enable LaTeX formatting
cb.Label.String = '$k$';
cb.Label.FontWeight = 'bold';          % Make label bold
cb.Label.Position = [0.5, 1.05, 0];   % Move label above the colorbar (tweak Y value if needed)
cb.Label.Rotation = 0;             % Set label horizontal (rotation = 0)
cb.Label.HorizontalAlignment = 'center'; % Center alignment
cb.Ticks = linspace(0, 1, n);           % Evenly spaced ticks
cb.TickLabels = string(km);            % Custom labels (e.g., iteration numbers)

% [x y width height], normalized units
inset1 = axes('Position', [0.2 0.6 0.25 0.25]); % [left bottom width height]
box on;
hold on;

for k = 1:n
    plot(real(eigen_all{k}), imag(eigen_all{k}), 'x', ...
         'Color', cmap(k,:), 'MarkerSize', 6, 'LineWidth', 1);
end
% Set zoomed region — adjust as needed
xlim([-70, 5]);
ylim([-50, 50]);
grid on;


% [x y width height], normalized units
inset2 = axes('Position', [0.2 0.15 0.25 0.25]); % [left bottom width height]
box on;
hold on;
for k = 1:n
    plot(real(eigen_all{k}), imag(eigen_all{k}), 'x', ...
         'Color', cmap(k,:), 'MarkerSize', 6, 'LineWidth', 1);
end

% Set zoomed region — adjust as needed
xlim([-2, 2]);
ylim([-50, 50]);
grid on;
% title('Zoomed View 2');


%% Steady-state check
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


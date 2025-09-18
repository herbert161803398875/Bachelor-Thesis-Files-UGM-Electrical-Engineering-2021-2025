%% Cleaned and Organized Version
clear; clc;

%% System Parameters
% Grid Parameters
VLL_n = 380;        % Nominal RMS phase-to-phase voltage [V]
fn = 50;            % Nominal frequency [Hz]
fsw = 1e4;          % Switching frequency [Hz]
Sn = 75e3;          % Nominal apparent power [VA]
Vdc = 800;          % DC link voltage [V]
Ts = 5e-5;          % Sampling time [s]

%% Base Value Calculations
Sb = Sn;                            % Base power [VA]
Vb = VLL_n;                         % Base voltage [V]
wb = 2 * pi * fn;                   % Base angular frequency [rad/s]
Zb = Vb^2 / Sb;                     % Base impedance [Ω]
Ib = Sb / (Vb * sqrt(3));           % Base current [A]
Lb = Zb / wb;                       % Base inductance [H]
Cb = 1 / (Zb * wb);                 % Base capacitance [F]

%% Filter Design
% ----- LCL Filter Calculations -----
% Current ripple calculation
Imax = sqrt(2) * Ib;                % Peak current [A]
DImax = Imax / 10;                  % Allowable current ripple [A]
Lc = Vdc / (6 * DImax * fsw);       % Converter-side inductance [H]

% Apply inductance bounds
Lc_bounds = [0.1*Lb, 0.2*Lb];
if Lc > Lc_bounds(2)
    Lc = Lc_bounds(2);
    disp('Lc adjusted to upper bound');
elseif Lc < Lc_bounds(1)
    Lc = Lc_bounds(1);
    disp('Lc adjusted to lower bound');
end
Lc_pu = Lc / Lb;                    % Per-unit inductance

% Capacitor calculation
Cf_pu = 0.05;                       % Capacitor (per-unit)
Cf = Cf_pu * Cb;                    % Actual capacitance [F]

% Grid-side inductance
Xc2Xg_ratio = 0.05;
Lg = 1 / (Xc2Xg_ratio * Cf * (2*pi*fsw)^2);  % Grid-side inductance [H]
Lg_pu = Lg / Lb;                    % Per-unit grid inductance

%% Resonance Check
wres = sqrt((Lc + Lg)/(Lc * Lg * Cf));  % Resonance frequency [rad/s]
res_condition = [10*wb, 0.5*2*pi*fsw];
if (wres > res_condition(1)) && (wres < res_condition(2))
    fprintf('Resonance condition met: %.1f < %.1f < %.1f [rad/s]\n',...
            res_condition(1), wres, res_condition(2));
else
    warning('Resonance condition not met!');
end

%% Damping Resistor Calculation
Rf = 1/(3 * Cf * wres);             % Damping resistor [Ω]
Rf_pu = Rf / Zb;                    % Per-unit resistance

%% Control System Design
% Current Control Loop
Rc = 1e-5;                          % Converter resistance [Ω]
Rc_pu = Rc / Zb;                    % Per-unit converter resistance
X_pu = Lc_pu + Lg_pu;               % Total reactance (per-unit)

% Current PI Controller
f_bw_current = 150;                  % Bandwidth [Hz]
kpi = 2 * pi * f_bw_current * X_pu/wb;
kii = (Rc_pu/X_pu) * kpi;

% Voltage Control Loop
f_bw_voltage = 5;                   % Bandwidth [Hz]
kpv = (2 * pi * f_bw_voltage * Cf_pu)/Rf_pu;
kiv = (Rc_pu/X_pu) * kpv;

%% Droop Control Parameters
md = (2*pi*50)*0.02 / 1;            % Active power droop coefficient
nd = 0.2 / 2;                       % Reactive power droop coefficient

%% Load Flow Analysis
% Bus Data (formatted for readability)
bus = [
    01  1.0  0.00  0.5   0.00  0.00  0.00  0.00   0.00    2  999  -999;
    02  1.0  0.00  0.0   0.00  0.00  0.00  real(Ypu) imag(Ypu) 3  999  -999;
    03  1.0  0.00  0.0   0.00  0.00  0.00  0.00   0.00    1  999  -999;
];

% Line Data
line = [
    01  02  Rc_pu  Lc_pu  0  1  0;
    02  03  0      Lg_pu  0  1  0;
];

% Load Flow Parameters
deg_rad = pi/180;
tol = 1e-12;
iter_max = 50;
acc = 1.0;
disply = 'y';
flag = 2;

% Run Load Flow
[bus_sol, line_sol, line_flow, Y1, y, tps, chrg] = ...
    loadflow(bus, line, tol, iter_max, acc, disply, flag);

%% Network Initialization
% Extract load flow results
V = bus_sol(:,2);
theta = bus_sol(:,3) * deg_rad;
V_complex = V .* (cos(theta) + 1i*sin(theta));

% Node Voltages
Vconv = V_complex(1);       % Converter bus voltage
Vlcl = V_complex(2);        % PCC voltage
Vpcc = V_complex(3);        % Grid voltage

% Current Calculations
Ic = (Vconv - Vlcl)/(Rc_pu + 1i*Lc_pu);
Ig = (Vlcl - Vpcc)/(1i*Lg_pu);
Icf = -Vlcl * Ypu;

%% Control State Initialization
% Reference Values
Pref = -line_flow(4,4);     % Active power reference
Qref = -line_flow(4,5);     % Reactive power reference
Vref = V(3);                % Voltage reference

% Coordinate Transformation
theta_pll = theta(3);
Vpcc_c = Vpcc * exp(-1i*theta_pll);
Vconv_c = Vconv * exp(-1i*theta_pll);
Ig_c = Ig * exp(-1i*theta_pll);

% Controller States
PsiP0 = real(Ig_c);          % Active power state
PsiV0 = imag(Ig_c);          % Reactive power state
PsiId0 = real(Vconv_c) - real(Vpcc_c) + X_pu*imag(Ig_c);
PsiIq0 = imag(Vconv_c) - imag(Vpcc_c) - X_pu*real(Ig_c);

%% PWM Initialization
wt0 = 0;  % Initial angle
Park_Matrix = [
    sin(wt0)         cos(wt0)         1;
    sin(wt0-2*pi/3) cos(wt0-2*pi/3)  1;
    sin(wt0+2*pi/3) cos(wt0+2*pi/3)  1;
];
uabc0 = Vb * sqrt(2/3) * Park_Matrix * [real(Vconv); imag(Vconv); 0] / Vdc / 2;
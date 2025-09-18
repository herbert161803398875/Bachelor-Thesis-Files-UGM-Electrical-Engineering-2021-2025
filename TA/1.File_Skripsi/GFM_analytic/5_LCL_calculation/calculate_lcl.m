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
DImax = Imax * 0.2;
Lc    = Vdc / (6 * DImax * fsw);          % Inductance (H) 
Lc_pu = Lc / Lb; 
bb1 = 1/(fsw*fsw*pi*pi*Lc);
ba1 =0.01/((2*pi*fn)^2*Lc);

bb2 = 1/100 * Cb;
ba2 = 5/100 * Cb;

disp("batas bawah : ")
disp(bb1);
disp(bb2);

disp("batas_atas:")
disp(ba1);
disp(ba2);

Cf_min =max(bb1, bb2);
Cf_max = min(ba1,ba2);

disp("batas_akhir")
disp(Cf_min);
disp(Cf_max);

Cf  = 1/2 * (Cf_max+Cf_min);
disp('nilai CF : ');

disp(Cf)

disp('nilai CF_PU : ');
Cf_pu = Cf/Cb;
disp(Cf_pu);


limit1 = Lc/(((1/2 * wsw)^2*Lc*Cf)-1);
ka = 0.15;
limit2 = (1 + 1/ka)/(Cf*wsw^2) ;
limit = max(limit1, limit2);
disp('limit leq Lb')
disp(limit)
Lg =7e-5;
Lg_pu = Lg/Lb;
disp(Lg_pu)

wres = 1/sqrt(Cf*Lc);
damp = 1/6;
Rf = 2*damp/((wres)*Cf);

disp(Rf)

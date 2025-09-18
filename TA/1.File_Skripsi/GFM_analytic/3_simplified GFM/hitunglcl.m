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

Cf_min =max(bb1/Cb, bb2/Cb);
Cf_max = min(ba1/Cb,ba2/Cb);

disp("batas_akhir")
disp(Cf_min);
disp(Cf_max);
Cf = Cf_min*1.01;
damper = 1/6;
wres = 1/sqrt(Cf*Lc);
Rf = (2/6)/(wres*Cf);
disp(Rf)
disp(Rf/Zb)
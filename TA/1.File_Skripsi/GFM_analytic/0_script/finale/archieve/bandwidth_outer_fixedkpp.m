clear;
clc;

% --- Input parameter ---
bw_target_Hz = 20;   % Bandwidth target dalam Hz
Kp = 0.1;            % Fix nilai Kp
X  = 0.5;              % Fix nilai X

% --- Konversi bandwidth ke rad/s ---
bw_target = 2 * pi * bw_target_Hz;

% --- Fungsi objektif: cari Ki agar magnitude = -3 dB di bw_target ---
obj_fun = @(Ki) abs( ...
    abs((X*Kp*1i*bw_target + X*Ki) / ((1 + X*Kp)*1i*bw_target + X*Ki)) ...
    - 1/sqrt(2) );

% --- Inisialisasi tebakan awal Ki ---
Ki0 = 1;

% --- Solve Ki numerik ---
Ki_sol = fsolve(obj_fun, Ki0, optimset('Display','off'));

% --- Tampilkan hasil ---
fprintf('Dengan bandwidth target %.2f Hz (%.2f rad/s), Kp = %.3f dan X = %.3f:\n', ...
    bw_target_Hz, bw_target, Kp, X);
fprintf('Diperoleh Ki = %.4f\n', Ki_sol);

% --- Bentuk transfer function hasil ---
num = [X*Kp, X*Ki_sol];
den = [(1 + X*Kp), X*Ki_sol];
sys = tf(num, den);

% --- Plot Bode ---
figure;
bode(sys);
grid on;
title('Bode Plot of Designed H(s)');

% --- Cek bandwidth hasil ---
bw_check = bandwidth(sys);
fprintf('Bandwidth hasil (rad/s): %.4f\n', bw_check);
fprintf('Bandwidth hasil (Hz): %.4f\n', bw_check/(2*pi));

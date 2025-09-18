% --- Masukkan nilai parameter di sini ---
Kp = 0.1;    % Ubah sesuai keinginan
Ki = 100;   % Ubah sesuai keinginan
X  = 1;    % Ubah sesuai keinginan

% --- Definisi Transfer Function ---
% Numerator: X*Kp*s + X*Ki
num = [X*Kp, X*Ki];

% Denominator: (1 + X*Kp)*s + X*Ki
den = [(1 + X*Kp), X*Ki];

sys = tf(num, den);

% --- Tampilkan transfer function ---
disp('Transfer Function H(s):');
sys

% --- Plot Bode ---
figure;
bode(sys);
grid on;
title('Bode Plot of H(s)');

% --- Hitung Bandwidth (rad/s & Hz) ---
bw = bandwidth(sys);
fprintf('Bandwidth (rad/s): %.4f\n', bw);
fprintf('Bandwidth (Hz): %.4f\n', bw/(2*pi));

% --- Plot magnitude dan -3 dB line ---
[mag, ~, w] = bode(sys);
mag = squeeze(mag);
mag_dB = 20*log10(mag);

figure;
semilogx(w, mag_dB, 'b', 'LineWidth', 2); hold on;
yline(mag_dB(1)-3, 'r--', 'LineWidth', 1.5); % -3 dB line
xlabel('Frekuensi (rad/s)');
ylabel('Magnitude (dB)');
title('Magnitude Bode Plot with -3 dB Line');
grid on;
legend('Magnitude', '-3 dB');

% --- Bandwidth dari Bode plot (manual) ---
idx = find(mag_dB <= (mag_dB(1)-3), 1); % titik -3 dB pertama
if ~isempty(idx)
    bw_bode = w(idx);
    bw_bode_Hz = bw_bode/(2*pi);
    fprintf('Bandwidth dari Bode plot (rad/s): %.4f\n', bw_bode);
    fprintf('Bandwidth dari Bode plot (Hz): %.4f\n', bw_bode_Hz);
else
    disp('Bandwidth -3 dB tidak ditemukan dalam range frekuensi yang diplot.');
end

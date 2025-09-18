% Bersihkan workspace dan figure
clc;
clear;
close all;

% Definisi fungsi transfer
num = [1 1];               % Pembilang: s + 1
den = conv([1 2], [1 3]);  % Penyebut: (s+2)(s+3)
den = conv(den, [1 0 0]);  % Tambahkan pole ganda di s=0: s^2(s+2)(s+3)
G = tf(num, den);          % Fungsi transfer

% Frekuensi untuk evaluasi (dari 0.01 hingga 100 rad/s)
omega = logspace(-2, 2, 1000); 

% Hitung respons frekuensi G(jω)
s = 1i * omega;
G_jw = (s + 1) ./ (s.^2 .* (s + 2) .* (s + 3));

% Magnitudo dan Fasa
magnitude = abs(G_jw);
phase_deg = angle(G_jw) * 180/pi;  % Konversi ke derajat

% Plot Polar (Koordinat Polar)
figure;
polarplot(phase_deg * pi/180, magnitude, 'b', 'LineWidth', 1.5);
title('Polar Plot of G(s) = (s+1)/(s^2(s+2)(s+3))', 'FontSize', 12);
grid on;

% Tambahkan anotasi untuk frekuensi tertentu
hold on;
omega_points = [0.1, 1, 10];  % Frekuensi contoh
for w = omega_points
    idx = find(abs(omega - w) == min(abs(omega - w)), 1);
    polarplot(phase_deg(idx)*pi/180, magnitude(idx), 'ro', 'MarkerSize', 8);
    text(phase_deg(idx)*pi/180, magnitude(idx), ['\omega = ', num2str(w)], ...
        'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'left');
end
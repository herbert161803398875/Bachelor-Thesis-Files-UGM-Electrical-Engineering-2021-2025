%==========================================================================
% Skrip MATLAB untuk Menggambar Bode Plot Fungsi Transfer Orde 2
% Dibuat: 2025-06-10
%==========================================================================

clear;      % Membersihkan semua variabel dari workspace
clc;        % Membersihkan command window
close all;  % Menutup semua jendela figure yang terbuka

% --- BAGIAN 1: DEFINISI FUNGSI TRANSFER (EDIT DI SINI) ---
% Anda bisa mengedit numerator (pembilang) dan denominator (penyebut) di sini.
% Contoh: G(s) = 1 / (s^2 + 3s + 3)
% num = [1];        % Koefisien pembilang (misal: 1)
% den = [1 3 3];    % Koefisien penyebut (misal: s^2 + 3s + 3)

% Contoh Anda: G(s) = 1 / (s^2 + 3s + 3)
num = [1];
den = [1 11 10];

% Membuat objek fungsi transfer
G = tf(num, den);

fprintf('Fungsi Transfer yang Akan Digambar Bode Plotnya:\n');
disp(G);

% --- BAGIAN 2: EKSTRAKSI PARAMETER (OTOMATIS) ---
% Untuk fungsi transfer orde 2 standar: num = [K*wn^2], den = [1 2*zeta*wn wn^2]
% Pastikan koefisien s^2 di penyebut adalah 1. Jika tidak, normalkan dulu.
if den(1) ~= 1
    fprintf('Normalisasi koefisien s^2 di penyebut menjadi 1...\n');
    num = num / den(1);
    den = den / den(1);
    G = tf(num, den); % Update objek fungsi transfer setelah normalisasi
    disp(G);
end

wn_squared = den(end); % wn^2 adalah koefisien konstanta di penyebut
wn = sqrt(wn_squared);

two_zeta_wn = den(end-1); % 2*zeta*wn adalah koefisien s^1 di penyebut
zeta = two_zeta_wn / (2 * wn);

K = num(end) / wn_squared; % K = num(end) / (wn^2)

fprintf('\nParameter Fungsi Transfer Orde 2:\n');
fprintf('  Frekuensi Alami Tak Teredam (wn): %.3f rad/s\n', wn);
fprintf('  Rasio Redaman (zeta): %.3f\n', zeta);
fprintf('  Penguatan DC (K): %.3f\n', K);
fprintf('  Penguatan DC (K) dalam dB: %.3f dB\n', 20*log10(K));

% --- BAGIAN 3: MENGGAMBAR BODE PLOT ---
figure; % Membuat jendela figure baru
bode(G); % Menggambar Bode Plot
grid on; % Menampilkan grid

% Menambahkan judul dan label yang informatif
title_str = sprintf('Bode Plot untuk G(s) = %s / (%s)\n', ...
                    poly2str(num, 's'), poly2str(den, 's'));
title(title_str);

% Menambahkan informasi parameter ke plot (opsional, bisa dinonaktifkan)
text_str = sprintf('$\\omega_n = %.2f$ rad/s\n$\\zeta = %.2f$\n$K = %.2f$', wn, zeta, K);
text(0.02, 0.95, text_str, 'Units', 'normalized', 'VerticalAlignment', 'top', ...
     'BackgroundColor', [1 1 1], 'EdgeColor', [0 0 0], 'Interpreter', 'latex');

% --- BAGIAN 4: ANALISIS TAMBAHAN (OPSIONAL) ---
% Untuk mendapatkan nilai Gain Margin (GM) dan Phase Margin (PM)
[Gm, Pm, Wcg, Wcp] = margin(G);

fprintf('\nAnalisis Margin Stabilitas:\n');
fprintf('  Gain Margin (GM): %.2f dB (pada frekuensi %.2f rad/s)\n', Gm, Wcg);
fprintf('  Phase Margin (PM): %.2f derajat (pada frekuensi %.2f rad/s)\n', Pm, Wcp);

if Pm > 0 && Gm > 0
    fprintf('Sistem ini STABIL berdasarkan kriteria Bode.\n');
else
    fprintf('Sistem ini TIDAK STABIL atau berada di ambang ketidakstabilan.\n');
end

% Memperkirakan puncak resonansi (jika zeta < 0.707)
if zeta < 0.707 && zeta > 0
    Mr_dB = 20*log10(1/(2*zeta*sqrt(1-zeta^2)));
    wr = wn*sqrt(1-2*zeta^2);
    fprintf('\nPuncak Resonansi (hanya jika zeta < 0.707):\n');
    fprintf('  Puncak Magnitudo (Mr): %.2f dB (pada frekuensi %.2f rad/s)\n', Mr_dB, wr);
else
    fprintf('\nTidak ada puncak resonansi yang signifikan (zeta >= 0.707).\n');
end
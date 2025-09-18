function [Kp, Ki] = designPI(C, f_bw)
% designPI  Desain PI controller untuk G(s) = 1/(s*C)
%   INPUT:
%     C     – Kapasitansi plant (F)
%     f_bw  – Bandwidth yang diinginkan (Hz)
%   OUTPUT:
%     Kp    – Proporsional gain
%     Ki    – Integral gain
%
%   Metode:
%     omega_bw = 2*pi*f_bw;
%     Ti       = 1/omega_bw;
%     Kp       = omega_bw * C / sqrt(2);
%     Ki       = Kp * omega_bw;

    % Hitung frekuensi sudut
    omega_bw = 2*pi * f_bw;
    % Parameter integral
    Ti = 1 / omega_bw;
    % Hitung gain
    Kp = omega_bw * C / sqrt(2);
    Ki = Kp * omega_bw;
end

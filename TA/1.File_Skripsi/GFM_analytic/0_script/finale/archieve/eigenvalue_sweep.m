function eigenvalue_sweep(nama_script, nama_model, nama_variabel, nilai_variasi)
%% Fungsi linearize eigenvalue sweep dengan variasi parameter
%
% Parameters:
%   nama_script   : nama file script MATLAB (.m), contoh: 'script.m'
%   nama_model    : nama file Simulink (.slx), contoh: 'gfm'
%   nama_variabel : nama variabel dalam script yang akan divariasikan
%   nilai_variasi : array nilai untuk variasi parameter

%% Persiapan
warna = lines(length(nilai_variasi));
eigenvalues_all = cell(length(nilai_variasi), 1);

%% Loop variasi parameter
for k = 1:length(nilai_variasi)
    % Load script sebagai teks
    fid = fopen(nama_script, 'r');
    script_text = fread(fid, '*char')';
    fclose(fid);

    % Replace nilai variabel langsung di dalam teks script
    pattern = [nama_variabel '\s*=\s*[\d.eE+-]+\s*;'];
    replacement = sprintf('%s = %.15g;', nama_variabel, nilai_variasi(k));
    script_modif = regexprep(script_text, pattern, replacement);

    % Eksekusi script yang telah dimodifikasi
    eval(script_modif);

    % Linearize Simulink model pada titik operasi steady state
    op  = operpoint(nama_model);
    sys = linearize(nama_model, op);

    % Simpan eigenvalue
    eigenvalues_all{k} = eig(sys.A);
end

%% Plot eigenvalue sekaligus
figure('Name', ['Eigenvalue Sweep - Variasi ', nama_variabel]);
hold on; grid on; box on;

for k = 1:length(nilai_variasi)
    scatter(real(eigenvalues_all{k}), imag(eigenvalues_all{k}), 50, 'filled', ...
        'MarkerFaceColor', warna(k,:), ...
        'DisplayName', sprintf('%s = %.3f', nama_variabel, nilai_variasi(k)));
end

%% Label plot
xlabel('Real(\lambda)');
ylabel('Imag(\lambda)');
title(['Eigenvalue Plot dengan Variasi ', nama_variabel]);
legend('show', 'Location', 'bestoutside');
axis equal;
hold off;

end
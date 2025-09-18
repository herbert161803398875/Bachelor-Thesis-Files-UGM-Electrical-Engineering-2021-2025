function modal_analysis(modelName)
% MODAL_ANALYSIS(modelName)
%   Contoh:  modal_analysis('GFM_droop')
%
%   Meng-linear-kan model Simulink <modelName>.slx pada operating-point
%   default, lalu menampilkan eigen-value, damping ratio, frekuensi,
%   dan top-10 participation factor tiap mode (λ & λ* digabung).

% ------------ 1. Linearize ---------------------------------------------
try
    load_system(modelName);                          % buka .slx
    set_param(modelName,'SimulationCommand','update');  %#ok<*MCNPN>
    sys = linearize(modelName);                      % ss object
catch ME
    error('Gagal linearize model: %s',ME.message);
end

A      = sys.A;
states = sys.StateName(:);
n      = size(A,1);

% ------------ 2. Eigen decomposition -----------------------------------
[Vr,Dr] = eig(A);            % right eigvec
[Ul,~]  = eig(A.');          % left eigvec (kolom)
Vl      = conj(Ul);

lambda  = diag(Dr);
freq    = abs(imag(lambda))/(2*pi);          % Hz
damp    = (-real(lambda))./abs(lambda)*100;  % %

% ------------ 3. Bi-orthogonal scaling  (w_i^T v_i = 1) ---------------
for k = 1:n
    alpha    = Vl(:,k).' * Vr(:,k);
    Vr(:,k)  = Vr(:,k) / sqrt(alpha);
    Vl(:,k)  = Vl(:,k) / sqrt(alpha);
end

P = abs(Vr .* Vl.');          % magnitude participation
P = P ./ sum(P,1);            % Σ kolom = 1
topN = 10;

% ------------ 4. Gabungkan pasangan λ & λ* -----------------------------
paired   = false(n,1);
tol_pair = 1e-6;

fprintf('\nEigenvalue  |  ζ(%%)  |  f (Hz)  |  Top-%d State Participation\n',topN);
fprintf('-----------------------------------------------------------------------\n');

for k = 1:n
    if paired(k), continue; end
    lam = lambda(k);

    % cari pasangan konjugat
    pair = [];
    if abs(imag(lam))>tol_pair
        idx = find(abs(lambda - conj(lam))<tol_pair & (1:n)' > k,1);
        if ~isempty(idx), pair = idx; end
    end

    % partisipasi mode
    if isempty(pair)
        Pm   = P(:,k);
        lamS = sprintf('% .4g + j% .4g',real(lam),imag(lam));
        zheta    = damp(k);   f  = freq(k);
        paired(k)=true;
    else
        Pm   = P(:,k) + P(:,pair);    % gabung
        Pm   = Pm / sum(Pm);
        lamS = sprintf('% .4g ± j%.4g',real(lam),abs(imag(lam)));
        zheta    = mean(damp([k pair]));
        f    = mean(freq([k pair]));
        paired([k pair]) = true;
    end

    % urut & print
    [Ps,idx] = sort(Pm,'descend');
    fprintf('%-18s  %6.2f  %8.2f  |\n',lamS,zheta,f);
    for j = 1:min(topN,length(Ps))
        fprintf('   %-20s : %6.2f %%\n',states{idx(j)},Ps(j)*100);
    end
    fprintf('-----------------------------------------------------------------------\n');
end
end

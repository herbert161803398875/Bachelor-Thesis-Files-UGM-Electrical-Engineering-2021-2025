function [MS, V, lambda, P] = gfm_mode_shape(modelName, opPoint, th_plot, topN, useMagnitude)
% gfm_mode_shape  Compute and visualize mode shapes with polar plots
% [MS, V, lambda, P] = gfm_mode_shape(modelName, opPoint, th_plot, topN, useMagnitude)
%   th_plot      : Threshold for significant modeshapes (default: 0.05)
%   topN         : Number of states to display in console (default: 10)
%   useMagnitude : Use absolute participation (default: false)

%% ---------- Default arguments ----------
if nargin<2 || isempty(opPoint), opPoint = operpoint(modelName); end
if nargin<3 || isempty(th_plot), th_plot = 0.05; end
if nargin<4 || isempty(topN), topN = 10; end
if nargin<5 || isempty(useMagnitude), useMagnitude = false; end

%% ---------- Linearize model ----------
load_system(modelName);
io = getlinio(modelName);
G = linearize(modelName, opPoint, io);
[A,~,~,~] = ssdata(G);
stateNames = G.StateName;

%% ---------- Eigen analysis ----------
[Vr, Dr] = eig(A);
lambda = diag(Dr);

% Compute left eigenvectors (properly scaled)
[Ul,~] = eig(A.');
Vl = conj(Ul);
for i = 1:numel(lambda)
    alpha = Vl(:,i).' * Vr(:,i);
    Vl(:,i) = Vl(:,i) / alpha;
end

%% ---------- Participation factors ----------
P = Vr .* (Vl.');                % Bilinear participation
if useMagnitude
    P = abs(P);                  % Use absolute participation if requested
end
P = P ./ sum(P,1);               % Normalize to sum=1 per mode

%% ---------- Mode shape analysis ----------
MS = Vr;  % Complex mode shapes (preserve phase information)

%% ---------- Console output ----------
fprintf('\n===========  MODE SHAPE ANALYSIS  ===========\n');
fprintf('Showing top-%d states per mode (threshold = %.2f)\n', topN, th_plot);
fprintf('--------------------------------------------------------------\n');

processed = false(numel(lambda),1);
mode_cnt = 0;

for k = 1:numel(lambda)
    if processed(k), continue; end
    
    % Check for complex conjugate pairs
    lam_k = lambda(k);
    pair = [];
    if abs(imag(lam_k)) > 1e-10
        pair = find(abs(lambda - conj(lam_k)) < 1e-10 & (1:numel(lambda))' > k, 1);
    end
    
    % Combine conjugate pairs if they exist
    if isempty(pair)
        Pmode = P(:,k);
        lam_mode = lam_k;
        processed(k) = true;
    else
        Pmode = P(:,k) + P(:,pair);
        Pmode = Pmode / sum(Pmode);
        lam_mode = lam_k;
        processed([k pair]) = true;
    end
    
    % Calculate damping and frequency
    zeta = -real(lam_mode)/abs(lam_mode)*100;
    freq = abs(imag(lam_mode))/(2*pi);
    
    % Display eigenvalue info
    if isempty(pair)
        mode_str = sprintf('% .4f + j% .4f', real(lam_mode), imag(lam_mode));
    else
        mode_str = sprintf('% .4f ± j%.4f', real(lam_mode), abs(imag(lam_mode)));
    end
    
    fprintf('\nMode %d: λ = %s   (ζ = %.2f%% | f = %.2f Hz)\n', ...
            mode_cnt+1, mode_str, zeta, freq);
    
    % Display top participating states
    [Ps, idx] = sort(Pmode, 'descend');
    for m = 1:min(topN, numel(Ps))
        fprintf('   %-25s : %7.2f %%\n', stateNames{idx(m)}, Ps(m)*100);
    end
    
    %% ---------- Polar plot for mode shape ----------
    mode_cnt = mode_cnt + 1;
    fig = figure('Name', sprintf('Mode-Shape %d (%.2f Hz)', mode_cnt, freq));
    ax = polaraxes(fig); 
    hold(ax, 'on');
    title(ax, sprintf('Mode-Shape %d\nλ = %s\nf = %.2f Hz, ζ = %.1f%%', ...
                      mode_cnt, mode_str, freq, zeta));
    
    % Select significant states (above threshold)
    V_mag = abs(Vr(:,k));
    sel = find(V_mag >= th_plot * max(V_mag));
    if isempty(sel)
        sel = idx(1:min(4,numel(idx)));  % Fallback: show top 4
    end
    
    % Create color map and plot
    cmap = lines(numel(sel));
    hLeg = gobjects(numel(sel),1);
    legStr = cell(numel(sel),1);
    
    for s = 1:numel(sel)
        st = sel(s);
        ang = angle(Vr(st,k));      % Phase angle (radians)
        mag = abs(Vr(st,k));        % Magnitude
        
        % Plot arrow from origin to (angle, magnitude)
        hLeg(s) = polarplot(ax, [ang ang], [0 mag], ...
                           'Color', cmap(s,:), ...
                           'LineWidth', 2, ...
                           'Marker', '>', ...
                           'MarkerSize', 6);
        legStr{s} = stateNames{st};
    end
    
    % Format plot
    rlim(ax, 'auto');
    rticks(ax, []);
    legend(ax, hLeg, legStr, 'Location', 'eastoutside');
    
    fprintf('--------------------------------------------------------------\n');
end

%% ---------- Export to workspace ----------
assignin('base', 'MS', MS);
assignin('base', 'V', Vr);
assignin('base', 'lambda', lambda);
assignin('base', 'P', P);
end
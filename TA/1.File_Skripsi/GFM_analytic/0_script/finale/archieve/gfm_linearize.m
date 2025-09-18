function [A,B,C,D,V,W,lambda,P] = gfm_linearize(modelName,opPoint,doPart,doPlot,topN,thresh)
% gfm_linearize  Linearise Simulink model and perform small-signal modal analysis.
%   [A,B,C,D,V,W,lambda,P] = gfm_linearize(modelName,opPoint,doPart,doPlot,topN,thresh)
%   opPoint – operating-point object (empty ⇒ findop)
%   doPart  – true/false  participation factors (def true)
%   doPlot  – true/false  eigenvalue map       (def false)
%   topN    – max states printed per mode      (def 10)
%   thresh  – participation cutoff (def 0.01 ⇒ 1 %)

% ---------- argumen default ----------
if nargin<2 || isempty(opPoint), opPoint = operpoint(modelName); end
if nargin<3 || isempty(doPart),  doPart  = true;  end
if nargin<4 || isempty(doPlot),  doPlot  = false; end
if nargin<5 || isempty(topN),    topN    = 10;    end
if nargin<6 || isempty(thresh),  thresh  = 0.01;  end

% ---------- linearisasi ----------
load_system(modelName);
io  = getlinio(modelName);
G   = linearize(modelName,opPoint,io);
[A,B,C,D] = ssdata(G);

% ---------- eigen & participation ----------
[V,Dr] = eig(A);
lambda = diag(Dr);
W      = inv(V);                               % left-eigenmatrix
P = [];
if doPart
    P = abs(V .* (W'));                        % bilinear |P|
    P = P ./ sum(P,1);                         % normalisasi per mode
end

% ---------- cetak konsol ----------
fprintf('\n===========  SMALL-SIGNAL MODES  ===========\n');
n = numel(lambda);  done = false(n,1);
for k = 1:n
    if done(k), continue; end
    lam = lambda(k);   pair = [];

    if abs(imag(lam))>1e-10
        pair = find(abs(lambda-conj(lam))<1e-10 & (1:n)' > k,1);
    end

    if isempty(pair)
        Pmode = P(:,k);
    else
        Pmode = P(:,k) + P(:,pair);
        Pmode = Pmode ./ sum(Pmode);
    end

    done(k) = true;  if ~isempty(pair), done(pair)=true; end

    zeta = -real(lam)/abs(lam)*100;
    fHz  = abs(imag(lam))/(2*pi);

    if isempty(pair)
        fprintf('λ = % .3e + j% .3e  |  ζ = %5.2f %%  |  f = %7.2f Hz\n', ...
                real(lam),imag(lam),zeta,fHz);
    else
        fprintf('λ = % .3e ± j%.3e  |  ζ = %5.2f %%  |  f = %7.2f Hz\n', ...
                real(lam),abs(imag(lam)),zeta,fHz);
    end

    if doPart
        [~,idx] = sort(Pmode,'descend');
        cnt = 0;
        for m = 1:length(idx)
            if Pmode(idx(m)) < thresh, break; end
            fprintf('   %-25s  %6.2f %%\n', G.StateName{idx(m)}, 100*Pmode(idx(m)));
            cnt = cnt + 1;  if cnt>=topN, break; end
        end
    end
    fprintf('---------------------------------------------\n');
end

% ---------- plot eigenvalue ----------
if doPlot
    figure; hold on; grid on; box on;
    plot(real(lambda), imag(lambda), 'x', 'MarkerSize',8);
    xlabel('\sigma'); ylabel('\omega'); title('Eigenvalue Map');
end

% ---------- ekspor ke workspace ----------
assignin('base','A',A);          assignin('base','B',B);
assignin('base','C',C);          assignin('base','D',D);
assignin('base','V',V);          assignin('base','W',W);
assignin('base','lambda',lambda);
if doPart, assignin('base','P',P); end
end

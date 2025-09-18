clear;
clc;
%% Known Values
VLL_n = 380;      % Nominal RMS phase-to-phase Line Voltage (V)
fn = 50;          % Nominal frequency (Hz)
fsw = 1e4;        % Switching Frequency (Hz)
Sn = 75e3;        % Nominal Apparent Power (VA)
Vdc = 800;        % DC Voltage (V)
Ts = 5e-5;        % Sampling Time (s)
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
DImax = Imax*0.1;
Lc    = Vdc / (6 * DImax * fsw);           % Inductance (H) 
Lc_pu = Lc / Lb;                           % Per-unit inductance

%% Calculate Cf
Cf_pu = 0.03;
Cf    = Cf_pu * Cb;                        % Capacitance (F)
%% Calculate Lg
Xc2Xg_ratio = 0.05;
Lgs         = 1 / (Xc2Xg_ratio * Cf * (wsw^2)); % Inductance (H)
Lg_line     = 0.0049; %0.0049;
Lg          = Lgs + Lg_line;
Lg_pu       = Lg/Lb;                            % Per-unit inductance
Lg_pu       = Lg_pu; 
Lg1_pu      = Lg_pu;
Lg2_pu      = Lg_pu;

ka = 0.1;

term1 = Lc / ((0.5 * wsw)^2 * Lc * Cf - 1);
term2 = (1 + 1/ka) / (Cf * wsw^2);

% Tentukan nilai Lg minimal
Lg_min = max(term1, term2);                          % Per-unit inductance
%% Calculate Resonant Frequency
wres = sqrt((Lc + Lgs) / (Lc * Cf * Lgs));  % Resonant frequency (rad/s)
%% Calculate Rf
Rf    = 1 / (3 * Cf * wres);              % Resistance (ohms)
Rf_pu = Rf / Zb;                          % Per-unit resistance
%% Calculate Rc
Rc    = 1.0000e-05;
Rc_pu = Rc / Zb;
XrXg  = 0.0;
Rg_pu = Lg_pu*XrXg;
Rg    = Rg_pu *Zb;

%% Calculate Choke filter parameters (pu)
X     = Lc_pu + Lg_pu;                    % Choke filter parameters (pu)
wLpu  = X;
%% Calculate Inner Current Control
w0    = 2 * pi * fn; 
L     = X / w0;
s     = tf('s');
plant = 1 / (Rc_pu + L * s);

f_bw  = 150;                               % Desired bandwidth (Hz)
kpi = 2 * pi * f_bw * L;
kii = Rc_pu / L * kpi;

%%  Calculate Inner Voltage Control (Voltage Cascade Loop)
wCpu  = Zb * wb * Cf;                      
% wCpu = Cf_pu;
f_bwv = 8;

tVL   = tf(1/(Cf_pu*s)) ;                  % voltage cascade loop transfer function 

%% KPV KIV 

% untuk non dynamic/constant vpcc in q droop 
kpvd = 0.02; %untuk scr 2.89 lg 29 work untuk droop juga
kivd = 72;

kpvq = 0.1; %untuk scr 2.89 lg 29 work untuk droop juga
kivq =10;

Df = 200;

% voltage loop transfer function
trc   = 30/(2*fsw);
%% Outer Loop Control Parameter 
Dp  = 0.02;
Dq  = 0.3;
Kd  = 1/Dp;
H   = 0.6 ; %s
kiq = 0.1; 
J   = 2*H*Sb/(wb)^2;
mu  = 0.005;
%% load flow
Zr = Rf;
Zc = 1i*(1/(2*pi*fn*Cf));
Zcf=Zr - Zc;
Ycf=1/Zcf;                                   % admitance RC filter
Ypu=Ycf*Zb;                                  % (Gshunt + jBshunt p.u.)

% Power dissipation on shunt component : Pshunt=Gshunt×∣V∣^2 and Q-shunt = Bshunt×∣V∣^2

%************************ BUS DATA STARTS *********************************

% bus data format
% bus: number, voltage(pu), angle(degree), p_gen(pu), q_gen(pu), p_load(pu), q_load(pu),
% G-shunt/Shunt Conductance (pu), B shunt/Shunt Susceptance  (p.u); bus_type
%      bus_type - 1, swing bus
%               - 2, generator bus (PV bus)
%               - 3, load bus (PQ bus)
% ---------------------------------------------------------------------
bus = [...
    01 1.0       0.00   0.4    0.00    0.00   0.00    0.00      0.00       2  999  -999;  % Type 2 (PV)(Inverter Bus)
    02 1.0       0.00   0.0    0.00    0.8   0.20    real(Ypu) imag(Ypu)  3  999  -999;  % LCL Filter Bus
    03 1.0       0.00   0.0    0.00    0.00   0.00    0.00      0.00       1  999  -999]; % Slack(SMIB Grid) Bus
%************************ BUS DATA ENDS *********************************

%************************ LINE DATA STARTS *******************************
line =[...
    01   2    Rc_pu     Lc_pu     0    1     0;
    02   3    Rg_pu     Lg_pu     0    1     0;  % Saluran 1
    02   3    Rg_pu     Lg_pu     0    1     0]; % Saluran 2
%************************ LINE DATA ENDS *******************************

deg_rad  = pi/180.0;                              % degree to radian,
rad_deg  = 180.0/pi;                              % radian to degree.
tol      = 1e-12;
iter_max = 50;
vmin     = 0.5; 
vmax     = 1.3; 
acc      = 1.0;
disply   ='y';
flag     = 2;
svolt    = bus(:,2); stheta = bus(:,3)*deg_rad;
bus_type = round(bus(:,10));

swing_index=find(bus_type==1);
    [bus_sol,line_sol,line_flow,Y1,y,tps,chrg] = ...
        loadflow(bus,line,tol,iter_max,acc,disply,flag);
%%%%%%%%%%%Load Flow End%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Network initialization 
V           = bus_sol(:,2);
theta       = bus_sol(:,3)*deg_rad;
first_theta = theta(1);
V0          = V.*(cos(theta)+ 1i*sin(theta));  % bus 1 converter, bus 2 lcl filter, bus 3 infinite bus
Pref        = -line_flow(4,4);
Qref        = -line_flow(4,5);
Vref        = V(3,1);
%% Control states intialization
% Voltage components
Vconv = V0(1,1);                                % Converter control block initial value 
Vlcl  = V0(2,1);
Vinf  = V0(3,1);
Vpcc0 = Vlcl;

% Current components
% with this If+Ic=Ig
Ic         = (Vconv-Vlcl)/(Rc_pu+1i*Lc_pu);          % Initial value of current that pass the LcRc
Lg_par_pu  = (Lg1_pu*Lg2_pu)/(Lg1_pu+Lg2_pu);
Z_pu       = 1i*Lg_par_pu;
Ig         = (Vlcl - Vinf) / Z_pu;
Ig1        = Ig*Lg2_pu/(Lg2_pu+Lg1_pu);
Ig2        = Ig*Lg1_pu/(Lg2_pu+Lg1_pu);
Icf        = -Vlcl*Ypu;
Vcf0       = Vlcl+Rf_pu*Icf;                         % Initial value of Vpcc

% Converting Associated Variables to Control RF
% Reference angle (infinite bus angle)
theta_ref = theta(2,1); 
% PCC voltage in the rotating reference frame :
Vpcc_c    = Vlcl * exp(-1i*theta_ref); 
% Conv voltage in the rotating reference frame:
Vconv_c   = Vconv * exp(-1i*theta_ref);
% Grid current in the rotating reference frame:
Ipcc_c      = Ic * exp(-1i*theta_ref);                          % Initial Value of current that goes to the grid      
igc         = Ig * exp(-1i*theta_ref); 
kfi    = 0;  
kffi   = 0 ;
fac    = 0;


YL       = diag((bus(:,6)-1i*bus(:,7))./V.^2)    ;%Constant Impedence Load model
Zload_pu = inv(YL(2,2));
I_load   = Vpcc0/Zload_pu;
I_loadc  = I_load * exp(-1i*theta_ref); 

disp(1/abs(Rg_pu+1i*Lg_pu));

disp(Rg_pu/Lg_pu)

% outer loop states (GFL)
PsiP0    = real(Ipcc_c)-wCpu*imag(Vpcc_c)*fac+imag(Ipcc_c)*kfi;                          % (Old GFL)initial value of outer loop GFL (for P and Q)(not used)
PsiV0    = imag(Ipcc_c)+wCpu*real(Vpcc_c)*fac+real(Ipcc_c)*kfi;

% inner current loop states
PsiId0=real(Vconv_c)-real(Vpcc_c)+X*imag(Ipcc_c);              % Initial value of Id in the current loop (inside the integrator)
PsiIq0=imag(Vconv_c)-imag(Vpcc_c)-X*real(Ipcc_c);              % Initial value of Iq in the current loop (inside the integrator)
  
% inner voltage loop states 
psiVd0 = real(Ipcc_c)-(kffi*real(I_loadc))+imag(Vpcc_c)*wCpu;            % Initial value of Vd in the voltage loop (inside the integrator)
psiVq0 = imag(Ipcc_c) -(kffi*imag(I_loadc))-real(Vpcc_c)*wCpu;            % Initial value of Vq in the voltage loop (inside the integrator)


% initial controller delay values for converters
% Just used when we use abc controller (in this case we dont use this at all)
wt0=0;
Matrix= [sin(wt0) cos(wt0) 1;
        sin(wt0-2*pi/3) cos(wt0-2*pi/3) 1;
        sin(wt0+2*pi/3) cos(wt0+2*pi/3) 1];      % dq to abc frame matrix (inverse park transform)
uabc0 = Vb*sqrt(2/3)*Matrix*[real(Vconv);imag(Vconv);0]/Vdc/2;
%% Part 2nd
bus = [...
    01 1.0       0.00   0.3    0.00    0.00   0.00    0.00      0.00       1  999  -999;  % Type 2 (PV)(Inverter Bus)
    02 1.0       0.00   0.0    0.00    0.8   0.20    real(Ypu) imag(Ypu)  3  999  -999;  % LCL Filter Bus
    03 1.0       0.00   0.0    0.00    0.00   0.00    0.00      0.00       3  999  -999]; % Slack(SMIB Grid) Bus
%************************ BUS DATA ENDS *********************************

line =[...
    01   2    Rc_pu     Lc_pu     0    1     0;
    02   3    Rg_pu     Lg_pu     0    1     0;  % Saluran 1
    02   3    Rg_pu     Lg_pu     0    1     0]; % Saluran 2

deg_rad  = pi/180.0;                              % degree to radian,
rad_deg  = 180.0/pi;                              % radian to degree.
tol      = 1e-12;
iter_max = 50;
vmin     = 0.5; 
vmax     = 1.3; 
acc      = 1.0;
disply   ='y';
flag     = 2;
svolt    = bus(:,2); stheta = bus(:,3)*deg_rad;
bus_type = round(bus(:,10));

swing_index=find(bus_type==1);
    [bus_sol,line_sol,line_flow,Y1,y,tps,chrg] = ...
        loadflow(bus,line,tol,iter_max,acc,disply,flag);
%%%%%%%%%%%Load Flow End%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

Pref2        = -line_flow(4,4);
Qref2        = -line_flow(4,5);
kp_PLL = 60; ki_PLL = 1400; 
%% Debugging Section
fprintf('\n---------------- DebugGING INFORMATION ----------------\n');

% Base Values
fprintf('\n--------- Base Values ---------------------------------------------------------\n');
fprintf('Sb  = %g\n', Sb);
fprintf('Vb  = %g\n', Vb);
fprintf('wb  = %g\n', wb);
fprintf('wsw = %g\n', wsw);
fprintf('Zb  = %g\n', Zb);
fprintf('Ib  = %g\n', Ib);
fprintf('Lb  = %g\n', Lb);
fprintf('Cb  = %g\n', Cb);

% LC and CF Calculations
fprintf('\n--------- Inductive & Capacitive Components ------------------------------------\n');
fprintf('Imax  = %g\n', Imax);
fprintf('DImax = %g\n', DImax);
fprintf('Lc    = %g\n', Lc);
fprintf('Lc_pu = %g\n', Lc_pu);
fprintf('Cf_pu = %g\n', Cf_pu);
fprintf('Cf    = %g\n', Cf);

% LG, Resonant Frequency, and Rf
fprintf('\n--------- Additional Circuit Parameters ---------------------------------------\n');
fprintf('Lg    = %g\n', Lg);
fprintf('Lg_pu = %g\n', Lg_pu);
fprintf('wres  = %g\n', wres);
fprintf('Rf    = %g\n', Rf);
fprintf('Rf_pu = %g\n', Rf_pu);

% Control (Current Loop) Parameters
fprintf('\n--------- Inner Current Control ------------------------------------------------\n');
fprintf('Rc     = %g\n', Rc);
fprintf('Rc_pu  = %g\n', Rc_pu);
fprintf('X      = %g\n', X);
fprintf('wLpu   = %g\n', wLpu);
fprintf('w0     = %g\n', w0);
fprintf('L      = %g\n', L);
fprintf('Current loop gains:\n');
fprintf('kpi    = %g\n', kpi);
fprintf('kii    = %g\n', kii);

% Voltage Control Parameters
fprintf('\n--------- Inner Voltage Control --------------------------------------------------\n');
fprintf('wCpu  = %g\n', wCpu);
fprintf('Delay constant (trc) = %g\n', trc);
% Droop Coefficients
fprintf('\n--------- Droop Coefficients -------------------------------------------------------\n');
fprintf('Active Power Droop (md) = %g\n', Dp);
fprintf('Reactive Power Droop (nd) = %g\n', Dq);

% Load Flow Parameters
fprintf('\n--------- Load Flow Components -------------------------------------------------------\n');
fprintf('Zr  = %g\n', Zr);
fprintf('Zc  = %g + %gi\n', real(Zc), imag(Zc));
fprintf('Zcf = %g + %gi\n', real(Zcf), imag(Zcf));
fprintf('Ycf = %g + %gi\n', real(Ycf), imag(Ycf));
fprintf('Ypu = %g + %gi\n', real(Ypu), imag(Ypu));

% Network Initialization
fprintf('\n--------- Network Initialization ------------------------------------------------------\n');
fprintf('Bus Voltages (V):\n');
disp(V);
fprintf('Bus Angles (theta, in rad):\n');
disp(theta);
fprintf('First Bus Angle (first_theta) = %g\n', first_theta);
fprintf('Complex Bus Voltages (V0):\n');
disp(V0);
fprintf('Power References: Pref = %g, Qref = %g\n', Pref, Qref);
fprintf('Vref = %g\n', Vref);
% Control States Initialization
fprintf('\n--- Control States Initialization -------------------------------------------------------\n');
fprintf('Vconv     = %g + %gi\n', real(Vconv), imag(Vconv));
fprintf('Vlcl      = %g + %gi\n', real(Vlcl), imag(Vlcl));
fprintf('Vpcc      = %g + %gi\n', real(Vinf), imag(Vinf));
fprintf('Ic        = %g + %gi\n', real(Ic), imag(Ic));
fprintf('Ig        = %g + %gi\n', real(Ig), imag(Ig));
fprintf('Icf       = %g + %gi\n', real(Icf), imag(Icf));
fprintf('Vcf0      = %g + %gi\n', real(Vcf0), imag(Vcf0));
fprintf('Theta_ref = %g\n', theta_ref);
fprintf('Vpcc_c    = %g + %gi\n', real(Vpcc_c), imag(Vpcc_c));
fprintf('Vconv_c   = %g + %gi\n', real(Vconv_c), imag(Vconv_c));
fprintf('Ig_c      = %g + %gi\n', real(Ipcc_c), imag(Ipcc_c));
fprintf('Outer Loop States: PsiP0    = %g, PsiV0 = %g\n', PsiP0, PsiV0);
fprintf('Inner Loop States: PsiId0   = %g, PsiIq0 = %g\n', PsiId0, PsiIq0);
fprintf('Voltage Loop States: psiVd0 = %g, psiVq0 = %g\n', psiVd0, psiVq0);

fprintf('\n---------------- End of DebugGING INFORMATION --------------------------------------------\n');



%% ================= SMALL-SIGNAL MODAL ANALYSIS ========================
%  - linearise Simulink model
%  - cetak eigenvalue, damping, top-N participation
%  - plot mode-shape polar dengan panah ber-warna + legend
% =======================================================================

% model_name = 'GFM_finale';
% 
% % 1.  Linearise model ---------------------------------------------------
% load_system(model_name);
% op = operpoint(model_name);            % titik operasi
% io = getlinio(model_name);             % I/O linearisation ports
% sys_linearize = linearize(model_name,op,io);
% 
% % 2.  Parameter tampilan -----------------------------------------------
% topN         = 10;      % berapa state dicetak di console
% th_plot      = 0.05;    % threshold mode-shape (5 % dari |v|max)
% useMagnitude = false;   % true ⇒ |P|, false ⇒ bertanda (kompleks)
% tol_pair     = 1e-10;   % toleransi pencocokan λ & λ★
% 
% % 3.  Matriks-A & eigen-analysis ---------------------------------------
% A   = sys_linearize.A;
% xnm = sys_linearize.StateName(:);
% 
% right eigenvector & eigenvalues
% [Vr,Dr] = eig(A);
% lam     = diag(Dr);
% 
% left eigenvector via A' dan penskalaan wᵀv = 1
% [Ul,~]  = eig(A.');      Vl = conj(Ul);
% for i = 1:numel(lam)
%     alpha    = Vl(:,i).' * Vr(:,i);
%     Vl(:,i)  = Vl(:,i) / alpha;
% end
% 
% participation (Σ = 1 per kolom)
% P = Vr .* (Vl.');                % bilinear
% if useMagnitude,  P = abs(P); end
% P = P ./ sum(P,1);
% 
% % 4.  Cetak & plot mode-shape ------------------------------------------
% processed = false(numel(lam),1);
% fprintf('\nEigenvalue (ζ%% | f_Hz) & Top-%d State Participation\n',topN);
% fprintf('--------------------------------------------------------------\n');
% 
% mode_cnt = 0;               % penomoran plot
% for k = 1:numel(lam)
%     if processed(k), continue; end
% 
%     lam_k = lam(k);   pair = [];
%     if abs(imag(lam_k)) > tol_pair
%         idx_pair = find(abs(lam - conj(lam_k))<tol_pair & (1:numel(lam))' > k,1);
%         if ~isempty(idx_pair), pair = idx_pair; end
%     end
% 
%     ------ gabung pasangan -------------------------------------------
%     if isempty(pair)                         % eigenvalue real / tak berpasangan
%         Pmode = P(:,k);
%         lam_mode  = lam_k;
%         processed(k) = true;
%     else                                     
%         Pmode = P(:,k) + P(:,pair);          
%         Pmode = Pmode / sum(Pmode);          % normalisasi ulang
%         lam_mode  = lam_k;                   
%         processed([k pair]) = true;
%     end
% 
%     data numerik
%     zeta = -real(lam_mode)/abs(lam_mode)*100;     % persen
%     freq = abs(imag(lam_mode))/(2*pi);            % Hz
%     if isempty(pair)
%         mode_str = sprintf('% .4f + j% .4f',real(lam_mode),imag(lam_mode));
%     else
%         mode_str = sprintf('% .4f ± j%.4f',real(lam_mode),abs(imag(lam_mode)));
%     end
% 
%     ------ console print ---------------------------------------------
%     [Ps,idx] = sort(Pmode,'descend');
%     fprintf('Mode λ = %s   (ζ = %.2f%% | f = %.2f Hz)\n',mode_str,zeta,freq);
%     for m = 1:min(topN,numel(Ps))
%         fprintf('   %-25s : %7.2f %%\n',xnm{idx(m)},Ps(m)*100);
%     end
%     fprintf('--------------------------------------------------------------\n');
% 
%     ------ MODE-SHAPE POLAR PLOT -------------------------------------
%     mode_cnt = mode_cnt + 1;
%     fig = figure('Name',sprintf('Mode-Shape %d (%.2f Hz)',mode_cnt,freq));
%     ax  = polaraxes(fig); hold(ax,'on');
%     title(ax,sprintf('Mode-Shape %d   λ = %s   f = %.2f Hz', ...
%                      mode_cnt, mode_str, freq));
% 
%     pilih state signifikan
%     sel = find( abs(Vr(:,k)) >= th_plot * max(abs(Vr(:,k))) );
%     if isempty(sel)
%         sel = idx(1:min(4,numel(idx)));      % fallback: ambil 4 terbesar
%     end
% 
%     cmap = lines(numel(sel));                % warna unik
%     hLeg = gobjects(numel(sel),1);
%     legStr = cell(numel(sel),1);
% 
%     for s = 1:numel(sel)
%         st   = sel(s);
%         ang  = angle(Vr(st,k));              % sudut (rad)
%         mag  = abs(Vr(st,k));                % radius
%         hLeg(s) = polarplot(ax,[ang ang],[0 mag], ...
%                             'Color',cmap(s,:), ...
%                             'LineWidth',2,    ...
%                             'Marker','>',     ...
%                             'MarkerSize',6);
%         legStr{s} = xnm{st};                 % label legend
%     end
%     rlim(ax,'auto'); rticks(ax,[]);          % rapikan
%     legend(ax,hLeg,legStr,'Location','eastoutside');
% end

% %% ---------- Parameter dasar ----------
% w0 = 2*pi*60;               % rad/s
% % w0 = 2*pi*50; 
% 
% 
% 
% %% ---------- Nilai tetap ----------
% mList     = 0.03;
% deltaList = -angle(Vpcc0);       %
% XpuList   = [0.5 0.75 0.95];
% XList     = XpuList;           
% 
% Kpairs = [0.2 14.0;
%           2 14.0];
% 
% %% Frequency range
% f_min = 1e-2;               % Hz
% w_min = 2*pi*f_min;         % rad/s
% 
% %% Bode Plot Loop with Colors
% s = tf('s');
% figure;
% hold on;
% grid on;
% lgd = {};
% 
% for m = mList
%     for del = deltaList
%         for X = XList
%             for row = 1:size(Kpairs,1)
% 
%                 kp = Kpairs(row,1);
%                 ki = Kpairs(row,2);
% 
%                 % Color: red for row==1, blue for row==2
%                 if row == 1
%                     lineColor = 'r';
%                 else
%                     lineColor = 'b';
%                 end
% 
%                 T  = kp/ki;
%                 T1 = T + (1/(X * ki));
% 
% 
% 
%                 num =  T1*s + 1;
%                 den = (T1/(m*w0))*s^2 + (1/(m*w0) + cos(del)/X*T)*s + cos(del)/X;
%                 L   = num/den;
% 
%                 bode(L, {w_min, 1e4}, lineColor);
%                 lgd{end+1} = sprintf('X=%.2f, kp=%.3g, ki=%.3g', X, kp, ki);
% 
%             end
%         end
%     end
% end
% 
% legend(lgd, 'Location', 'bestoutside');
% title('Bode Plot L(s) – m=0.03, \delta_{PCC}=1 rad');
% xlabel('Frekuensi (rad/s)');
% ylabel('Magnitude (dB) / Phase (°)');
% 

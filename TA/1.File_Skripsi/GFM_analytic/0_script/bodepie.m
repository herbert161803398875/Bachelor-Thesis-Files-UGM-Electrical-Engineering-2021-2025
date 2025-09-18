% clear
% clc
% 
% %% ---------- Parameter dasar ----------
% w0 = 2*pi*60;               % rad/s
% 
% %% ---------- Basis sistem ----------
% Sbase = 20;                 % VA
% VLL   = 17.32;              % V (rms line-to-line)
% Zbase = VLL^2 / Sbase;      % Ohm  →   ≈15 Ω
% 
% %% Known Values
% VLL_n=17.320; % Nominal RMS phase to phase Line Voltage (V) 
% fn=60;     % Nominal frequency (Hz)
% fsw=4e3;   % Swintching Frequency (Hz)
% Sn=20;   % Nominal Appearant Power (VA)
% Vdc=40;
% Ts=1e-6;
% %% Base Values for Filter
% Sb=Sn;
% wb=2*pi*fn;
% wsw=2*pi*fsw;
% Vb=VLL_n;
% Ib=Sb/(sqrt(3)*Vb);
% Zb=Vb^2/Sb;
% Lb=Zb/wb;
% Cb=1/(Zb*wb);
% %% L1 Calculation    
% Imax=sqrt(2/3)*Sn/Vb;
% DImax=Imax/10;
% Lc=Vdc/(6*DImax*fsw);
% 
% Lc_pu=0.0754;
% Lc = Lc_pu * Lb;
% %% C Selection
% Cf_pu=0.2658;
% Cf=Cf_pu*Cb;
% %% L2 Calculation
% Xc2Xg_ratio=0.05;
% Lg_pu=0.2155;
% % Lg_pu=0.0251995;
% Lg= Lg_pu*Lb;
% 
% %% Frequency Check
% 
% Rf_pu= 0.0094;
% Rf = Rf_pu*Zb;
% Rg_pu= 0.0029;
% Rg = Rg_pu*Zb;
% %% summary of all values in actual and perunits
% Lc
% Lg
% Cf
% Rf
% Lc_pu
% Lg_pu
% Cf_pu
% Rf_pu
% %% load flow
% Zcf=Rf-1i*(1/(2*pi*fn*Cf));
% Ycf=1/Zcf;
% Ypu=Ycf*Zb;
% Yload_pu = 1/1.33;
% 
% %************************ BUS DATA STARTS *********************************
% 
% % bus data format
% % bus: number, voltage(pu), angle(degree), p_gen(pu), q_gen(pu),
% %      p_load(pu), q_load(pu),G-shunt (p.u), B shunt (p.u); bus_type
% %      bus_type - 1, swing bus
% %               - 2, generator bus (PV bus)
% %               - 3, load bus (PQ bus)
% % ---------------------------------------------------------------------
% bus = [...
%     01 1.0       0.00   1.0    0.00    0.00   0.00    0.00      0.00       3  999  -999;
%     02 1.0       0.00   0.0    0.00    1.00   0.00    real(Ypu) imag(Ypu)  3  999  -999;
%     03 1.0       0.00   0.0    0.00    0      0.00    0.00      0.00       1  999  -999]; 
% %************************ BUS DATA ENDS *********************************
% 
% %************************ LINE DATA STARTS *******************************
% line =[...
%     01   2         0        Lc_pu                               0    1         0;
%     02   3          Rg_pu            Lg_pu                           0    1         0];  
% %************************ LINE DATA ENDS *******************************
% 
% deg_rad = pi/180.0;    % degree to radian,
% rad_deg = 180.0/pi;  % radian to degree.
% tol = 1e-12;iter_max = 50; vmin = 0.5; vmax = 1.5; acc = 1.0;
% disply='y';flag = 2;
% svolt = bus(:,2); stheta = bus(:,3)*deg_rad;
% bus_type = round(bus(:,10));
% swing_index=find(bus_type==1);
%     [bus_sol,line_sol,line_flow,Y1,y,tps,chrg] = ...
%         loadflow(bus,line,tol,iter_max,acc,disply,flag);
% %%%%%%%%%%Load Flow End%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % Network initialization 
% V=bus_sol(:,2);
% theta=bus_sol(:,3)*deg_rad;
% V0=V.*(cos(theta)+ 1i*sin(theta)); % bus 1 converter, bus 2 pcc, bus 3 infinite bus
% Pref = -line_flow(4,4);
% Qref = -line_flow(4,5);
% Vref=V(3,1);
% 
% Vpcc=V0(2,1);
% 
% %% ---------- Parameter dasar ----------
% % w0 = 2*pi*60;               % rad/s
% w0 = 2*pi*60; 
% 
% %% ---------- Basis sistem ----------
% Sbase = 20;                 % VA
% VLL   = 17.32;              % V (rms line-to-line)
% Zbase = VLL^2 / Sbase;      % Ohm  →   ≈15 Ω
% 
% %% ---------- Nilai tetap ----------
% mList     = 0.03;
% deltaList = angle(Vpcc)*0;       %
% XpuList   = [0.25 0.50 0.75 0.95 2];
% XList     = XpuList;           
% 
% Kpairs = [0.2 14;
%           2.0 14];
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
%                 % T1 = (T + 1)/(X * ki);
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


% Constants
Kp = 0.4;
Ki = 40;
Ts = 25e-3;
R_pu = 1.33;  % Assuming R_pu = 1 for simplicity

% Define the transfer function: PI controller squared
s = tf('s');
pi_controller = (Kp + Ki/s);
Tf = -((pi_controller^2) * (R_pu^2)) / (1 + Ts)^2;

% Plot the Bode plot
bode(Tf);
grid on;
title('Bode Plot for Transfer Function');


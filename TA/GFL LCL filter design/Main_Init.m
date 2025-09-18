clear 
clc

%% Known Values
VLL_n=380; % Nominal RMS phase to phase Line Voltage (V) 
fn=50;     % Nominal frequency (Hz)
fsw=5e3;   % Swintching Frequency (Hz)
Sn=25e3;   % Nominal Appearant Power (VA)
Vdc=800;
Ts=1e-6;
%% Base Values for Filter
Sb=Sn;
wb=2*pi*fn;
wsw=2*pi*fsw;
Vb=VLL_n;
Ib=Sb/(sqrt(3)*Vb);
Zb=Vb^2/Sb;
Lb=Zb/wb;
Cb=1/(Zb*wb);
%% L1 Calculation    
Imax=sqrt(2/3)*Sn/Vb;
DImax=Imax/10;
Lc=Vdc/(6*DImax*fsw);
if Lc>0.2*Lb
    Lc=0.2*Lb;
elseif Lc<0.1*Lb
    Lc=0.1*Lb;
end
Lc_pu=Lc/Lb;
%% C Selection
Cf_pu=0.05;
Cf=Cf_pu*Cb;
%% L2 Calculation
Xc2Xg_ratio=0.05;
Lg=1/(Xc2Xg_ratio*Cf*(wsw^2));
Lg_pu=Lg/Lb;
%% Frequency Check
Lres=(Lc*Lg)/(Lc+Lg);
wres=1/sqrt(Lres*Cf);
if (10*wb<wres<0.5*wsw)
    disp("True");
    disp('10*wb<wres<0.5*wsw')
    text=num2str(10*wb,2)+"<"+num2str(wres,2)+"<"+num2str(0.5*wsw,2)+"\n";
    fprintf(text)
end
%% Rf Calculation
Rf=1/(3*Cf*wres);
Rf_pu=Rf/Zb;
%% summary of all values in actual and perunits
Lc
Lg
Cf
Rf
Lc_pu
Lg_pu
Cf_pu
Rf_pu


%% controller design
Rc =1.0000e-05;
s = tf('s');
% PLL
kp_PLL = 60; ki_PLL = 1400; 
% kp_PLL = 30; ki_PLL = 600; 
Gs_PLL = (kp_PLL/s+ki_PLL/s/s)/(1+kp_PLL/s+ki_PLL/s/s);
bw_PLL = bandwidth(Gs_PLL)/2/pi;


%inner loop
Rc_pu = Rc/Zb; X = Lc_pu+Lg_pu; % choke filter parameters in pu.
w0 = 2*pi*fn; L = X/w0;
plant = 1/(Rc_pu+L*s);
f_bw = 150; % desired bandwidth in Hz.
kpi = 2*pi*f_bw*L;
kii = Rc_pu/L*kpi;

%outer loop P
Kpp=1;
Kip=100;

Kpq=1;
Kiq=100;

%% load flow
Zcf=Rf-1i*(1/(2*pi*fn*Cf));
Ycf=1/Zcf;
Ypu=Ycf*Zb;


%************************ BUS DATA STARTS *********************************

% bus data format
% bus: number, voltage(pu), angle(degree), p_gen(pu), q_gen(pu),
%      p_load(pu), q_load(pu),G-shunt (p.u), B shunt (p.u); bus_type
%      bus_type - 1, swing bus
%               - 2, generator bus (PV bus)
%               - 3, load bus (PQ bus)
% ---------------------------------------------------------------------
bus = [...
    01 1.0       0.00   0.5    0.00    0.00   0.00    0.00      0.00       3  999  -999;
    02 1.0       0.00   0.0    0.00    0.00   0.00    real(Ypu) imag(Ypu)  3  999  -999;
    03 1.0       0.00   0.0    0.00    0.00   0.00    0.00      0.00       1  999  -999]; 
%************************ BUS DATA ENDS *********************************

%************************ LINE DATA STARTS *******************************
line =[...
    01   2          Rc_pu        Lc_pu                               0    1         0;
    02   3          0            Lg_pu                           0    1         0];  
%************************ LINE DATA ENDS *******************************

deg_rad = pi/180.0;    % degree to radian,
rad_deg = 180.0/pi;  % radian to degree.
tol = 1e-12;iter_max = 50; vmin = 0.5; vmax = 1.5; acc = 1.0;
disply='y';flag = 2;
svolt = bus(:,2); stheta = bus(:,3)*deg_rad;
bus_type = round(bus(:,10));
swing_index=find(bus_type==1);
    [bus_sol,line_sol,line_flow,Y1,y,tps,chrg] = ...
        loadflow(bus,line,tol,iter_max,acc,disply,flag);
%%%%%%%%%%Load Flow End%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Network initialization 
V=bus_sol(:,2);
theta=bus_sol(:,3)*deg_rad;
V0=V.*(cos(theta)+ 1i*sin(theta)); % bus 1 converter, bus 2 pcc, bus 3 infinite bus
Pref = -line_flow(4,4);
Qref = -line_flow(4,5);
Vref=V(3,1);

%control states intialization
Vconv=V0(1,1);
Vlcl =V0(2,1);
Vpcc=V0(3,1);
% with this If+Ic=Ig
Ic=(Vconv-Vlcl)/(Rc_pu+1i*Lc_pu);
Ig=(Vlcl-Vpcc)/(1i*Lg_pu);
Icf=-Vlcl*Ypu; %Ig=Ic+Icf

Vcf0=Vlcl+Rf_pu*Icf;
%converting associated variables to control RF


theta_pll=theta(3,1);
Vpcc_c=Vpcc*exp(-1i*theta_pll); 
Vconv_c=Vconv*exp(-1i*theta_pll); 
Ig_c=Ig*exp(-1i*theta_pll);

%outer loop states
PsiP0=real(Ig_c);
PsiV0=imag(Ig_c);

%inner loop states
PsiId0=real(Vconv_c)-real(Vpcc_c)+X*imag(Ig_c);
PsiIq0=imag(Vconv_c)-imag(Vpcc_c)-X*real(Ig_c);

%initial controller delay values for converters
wt0=0;
Matrix=[sin(wt0) cos(wt0) 1;
      sin(wt0-2*pi/3) cos(wt0-2*pi/3) 1;
      sin(wt0+2*pi/3) cos(wt0+2*pi/3) 1];
uabc0=Vb*sqrt(2/3)*Matrix*[real(Vconv);imag(Vconv);0]/Vdc/2;




[A, B, C, D] = linmod('ThreePhaseVSC');

% Compute the eigenvalues of the A matrix
eigenvalues = eig(A);

% Display the eigenvalues in the Command Window
disp('The eigenvalues of the system are:');
disp(eigenvalues);

% Plot the eigenvalues on the complex plane
figure;
plot(real(eigenvalues), imag(eigenvalues), 'x', 'MarkerSize', 8);
xlabel('Real Part');
ylabel('Imaginary Part');
title('Eigenvalues in the Complex Plane');
grid on;

% Load the model (if not already loaded)
load_system('ThreePhaseVSC');

% Define linearization I/O points (if not already set in Simulink)
io = getlinio('ThreePhaseVSC'); % Use this if you've marked I/O in Simulink
% OR manually define I/O:
% io(1) = linio('GFM_droop_linmod/Input', 1, 'input');
% io(2) = linio('GFM_droop_linmod/Output', 1, 'output');

% Linearize the model
sys = linearize('ThreePhaseVSC', io);

% Extract state-space matrices
A = sys.A;
B = sys.B;
C = sys.C;
D = sys.D;

% Compute eigenvalues
eigenvalues = eig(A);

% Display eigenvalues
disp('The eigenvalues of the system (using linearize) are:');
disp(eigenvalues);

% Plot eigenvalues
figure;
plot(real(eigenvalues), imag(eigenvalues), 'x', 'MarkerSize', 8);
xlabel('Real Part');
ylabel('Imaginary Part');
title('Eigenvalues (linearize) in the Complex Plane');
grid on;
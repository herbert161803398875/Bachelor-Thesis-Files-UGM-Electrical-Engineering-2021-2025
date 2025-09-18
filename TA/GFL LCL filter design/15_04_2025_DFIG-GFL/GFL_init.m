%% Droop
% Pdroop=0.05;
% Qdroop=0.3;

%% Reference Value
Pref = -line_flow(3,4);
Qref = -line_flow(3,5);

%% controller design
s = tf('s');
% PLL
kp_PLL = 60; ki_PLL = 1400; 
% kp_PLL = 30; ki_PLL = 600; 
Gs_PLL = (kp_PLL/s+ki_PLL/s/s)/(1+kp_PLL/s+ki_PLL/s/s);
bw_PLL = bandwidth(Gs_PLL)/2/pi;

%inner loop
X = Lc_pu+L2_pu; % choke filter parameters in pu.
L = X/wb;
plant = 1/(Rc_pu+L*s);
f_bw = 150; % desired bandwidth in Hz.
kp_i_inv = 2*pi*f_bw*L;
ki_i_inv = Rc_pu/L*kp_i_inv;

%outer loop P
Kpp=1;
Kip=100;

Kpq=1;
Kiq=100;


%% Control Initialization

Iconv=(Vconv-Vlcl)/(Rc_pu+1i*Lc_pu);
Ic2p=(Vlcl-Vpcc)/(1i*L2_pu);
Icf = -Vlcl*Ypu;

Vcf0 = Vlcl+Rf_pu*Icf;

% Converting to RF
theta_pll=theta(3,1);
Vpcc_c=Vpcc*exp(-1i*theta_pll); 
Vconv_c=Vconv*exp(-1i*theta_pll); 
Ic2p_c=Ic2p*exp(-1i*theta_pll);

%Outer Loop States
PsiP0=real(Ic2p_c);
PsiV0=imag(Ic2p_c);

%inner loop states
PsiId0=real(Vconv_c)-real(Vpcc_c)+X*imag(Ic2p_c);
PsiIq0=imag(Vconv_c)-imag(Vpcc_c)-X*real(Ic2p_c);


% %initial controller delay values for converters
% wt0=0;
% Matrix=[sin(wt0) cos(wt0) 1;
%       sin(wt0-2*pi/3) cos(wt0-2*pi/3) 1;
%       sin(wt0+2*pi/3) cos(wt0+2*pi/3) 1];
% uabc0=Vb*sqrt(2/3)*Matrix*[real(Vconv);imag(Vconv);0]/Vdc/2;
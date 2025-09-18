clear all
Tsim=2;
Tfault=1;

%% System Data
Ts=10e-6;
ws=1;
fb=50;
fsw=5e3; % Switching Frequency (Hz)
wb=2*pi*fb;
Vbase1=690;
Vbase2=161e3;
Mvabase = 100; %for load flow (MVA)
Sn=Mvabase*1e6;
Sdfig=2; %Turbine capacity (MVA)
ngen=50;
Com_level=0.3; %compensation level
% Com_level = 0.4;
Com_level2=0.3; %0.52-0.55 --> slow unstable SSR
Pdfig=0.35; %DFIG output
% Qdfig=0;

sysdata.ngen=ngen;
sysdata.Mvabase=Mvabase;
sysdata.Sdfig=Sdfig;

%Basis for primary-side
Isbase1=Sn/(sqrt(3)*Vbase1);
Psibase1=(Vbase1/sqrt(3))/wb;
Zbase1=(Vbase1/sqrt(3))/Isbase1;
Lbase1=Zbase1/wb;
Cbase1=1/(wb*Zbase1);

%Basis for secondary-side
Isbase2=Sn/(sqrt(3)*Vbase2);
Psibase2=(Vbase2/sqrt(3))/wb;
Zbase2=(Vbase2/sqrt(3))/Isbase2;
Lbase2=Zbase2/wb;
Cbase2=1/(wb*Zbase2);

Vdc_conv = 800;

%% GFL Filter Base Value
Sb=Sn;
wb=2*pi*fb;
wsw=2*pi*fsw;
Vb=Vbase2;              % Converter V base
Ib=Sb/(sqrt(3)*Vb);     % Converter I base
Zb=Vb^2/Sb;             % Converter Z base
Lb=Zb/wb;               % Converter L base
Cb=1/(Zb*wb);           % Converter C base

%% GFL Line 1 Calculation
Imax=sqrt(2/3)*Sn/Vb;
DImax=Imax/10;
Lc=Vdc_conv/(6*DImax*fsw);
if Lc>0.2*Lb
    Lc=0.2*Lb;
elseif Lc<0.1*Lb
    Lc=0.1*Lb;
end
Lc_pu=Lc/Lb;
Rc =1.0000e-05;
Rc_pu = Rc/Zb;

%% C Selection
Cf_pu=0.02;
Cf=Cf_pu*Cb;

%% GFM L2 Calculation
Xc2Xg_ratio=0.5;
% Xc2Xg_ratio=5;
L2=1/(Xc2Xg_ratio*Cf*(wsw^2));
L2_pu=L2/Lb;

%% Frequency Check

Lres=(Lc*L2)/(Lc+L2);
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

%% Network Initialization and Load Flow Parameters
% Shunt Variables for LCL Filter (C)
Zcf=Rf-1i*(1/(2*pi*fb*Cf));
Ycf=1/Zcf;
Ypu=Ycf*Zb;

% Shunt Variables for Bus 3 Line
Zc3 = Zcf;
C3_pu = Cf_pu;
C3 = C3_pu*Cb;
R3 = Rf;
R3_pu = Rf_pu;
Ypu3 = Ypu;

%Shunt Variables for Bus 6 Line
Zc6 = Zcf;
C6_pu = Cf_pu;
C6 = C6_pu*Cb;
R6 = Rf;
R6_pu = Rf_pu;
Ypu6 = Ypu;


%% Perform pre-load-step Loadflow
%% Loadflow_Data
bus=[...
    1, 1.02 ,  0,  ngen*Sdfig*Pdfig/Mvabase,   0,  0    ,   0   ,    0.0       ,  0.1       ,  2;
    2, 1    ,  0,           0.00           ,   0,  0    ,   0   ,      0       ,    0       ,  3;
    3, 1    ,  0,           0              ,   0,  0.8  ,  0.1  ,  real(Ypu3)  , imag(Ypu3) ,  3;
    4, 1.02 ,  0,           0.2            ,   0,  0    ,   0   ,      0       ,    0       ,  1;
    5, 1    ,  0,           0.0            ,   0,  0    ,   0   ,  real(Ypu)   , imag(Ypu)  ,  3;
    6, 1    ,  0,           0.0            , 0.0,  1    ,  0.2  ,  real(Ypu6)  , imag(Ypu6) ,  3];

% Load Step
bus2=[...
    1, 1.02 ,  0,  ngen*Sdfig*Pdfig/Mvabase,   0,  0    ,   0   ,    0.0       ,  0.1       ,  2;
    2, 1    ,  0,           0.00           ,   0,  0    ,   0   ,      0       ,    0       ,  3;
    3, 1    ,  0,           0              ,   0,  1.2  ,  0.3  ,  real(Ypu3)  , imag(Ypu3) ,  3;
    4, 1.02 ,  0,           0.2            ,   0,  0    ,   0   ,      0       ,    0       ,  1;
    5, 1    ,  0,           0.0            ,   0,  0    ,   0   ,  real(Ypu)   , imag(Ypu)  ,  3;
    6, 1    ,  0,           0.0            , 0.0,  1    ,  0.2  ,  real(Ypu6)  , imag(Ypu6) ,  3];

%************************** BUS DATA ENDS ********************************

%************************ LINE DATA STARTS *******************************
% line data format
% line: from bus, to bus, resistance(pu), reactance(pu),
%       line charging(pu), tap ratio

line=[...
    1   ,   2   ,   0.05    ,       0.5     , 0;
    2   ,   3   ,    0      , -0.5*Com_level, 0;
    3   ,   5   ,    0      ,     L2_pu     , 0;
    4   ,   5   ,  Rc_pu    ,     Lc_pu     , 0;
    3   ,   6   ,    0      ,     L2_pu     , 0];
%% DFIG_Data
%% Machine data
Xls_pu=0.09231;
Xm_pu=3.95279;
Xlr_pu=0.09955;
Rs_pu=0.00488;
Rr_pu=0.00549;

Cdc=ngen*14000e-6;
%Xg_pu=0.3;
Vdc=1200;

Xs_pu=Xm_pu+Xls_pu;
Xr_pu=Xm_pu+Xlr_pu;

sigma=1-Xm_pu^2/(Xs_pu*Xr_pu);


%% Drive-train data
Hg=0.9;
Ht=4.29;
Dt=0.0;
Dg=0.0;
Dtg=1.5; %Damping coefficient (c)
Ktg=0.15; %shaft stiffness (k)
% Ktg=50;
npp=1;

%% Grid Side Converter
% Cdc = 80e-3;               % DC bus capacitance
Rg = 0.05*Zbase1;                 % Grid side filter? resistance 1
Lg = 0.3*Zbase1/(2*pi*fb);                % Grid side filter? inductance 1e-3

% DConvert to per unit
Rg_pu = Rg/Zbase1;                 % Grid side filter? resistance 1
Lg_pu =Lg/Lbase1 ;                % Grid side filter? inductance 1e-3

%% Turbine data
Cpmax=0.48;
lamdaOpt=8.1;
vwrated=15;
R=sqrt(Sdfig*1e6/(0.5*pi*1.225*Cpmax*vwrated^3));
wrb=wb/npp;
wtb=vwrated*lamdaOpt/R;
ngb=wrb/wtb;

tol = 1e-12;iter_max = 1000; vmin = 0.5; vmax = 1.5; acc = 1.0;
display='y';flag = 2;
cd load_flow
[bus_sol,line_sol,line_flow]=loadflow_facts(bus,line,tol,iter_max,acc,display,flag);
Y = find_Ybus(bus_sol,line_sol);
cd ..

deg_rad = pi/180.0;
%% Network_Init
%% Series-compensated line model
%% Line data
Bsh_pu=bus_sol(1,9);
Rl_pu=line_sol(1,3);
Xl_pu=line_sol(1,4);
Xcom_pu=-line_sol(2,4);
linedat.param=[Xcom_pu Rl_pu Xl_pu]';

%convert to actual units
Xcsh_pu = 1/Bsh_pu;
Xcsh = Xcsh_pu*Zbase1;
Csh = 1/(wb*Xcsh);
Csh_pu=Csh/Cbase1;

Rl=Rl_pu*Zbase2;
Ll=Xl_pu*Lbase2;
Xcom=Xcom_pu*Zbase2;
Cline = 1/(wb*Xcom);
Cline_pu=Cline/Cbase2;

%2nd compensator
Xcom2=Com_level2*0.5*Zbase2;
Cline2 = 1/(wb*Xcom2);
Cline2_pu=Cline2/Cbase2;

%% Load flow data
Pdfig0=bus_sol(1,4);
Qdfig0=bus_sol(1,5);

V = bus_sol(:,2);
theta = bus_sol(:,3)*deg_rad;
V0 = V.*exp(1i*theta);
Vdfig0 = V0(1,1);
Vpcc = V0(3,1);

%% initialize state
vds0=real(Vdfig0);
vqs0=imag(Vdfig0);

vdinf0=real(Vpcc);
vqinf0=imag(Vpcc);

u0line=[0; 0; vqs0-vqinf0; vds0-vdinf0];
linedat.u0=u0line;
% 
Il0=(Vdfig0-Vpcc)./(Rl_pu+1i*(Xl_pu-Xcom_pu));
Vcom=-1i*Il0*Xcom_pu; %Vcom0=Vpcc0-Vinf0


%% Loadflow Results

% Voltage Results
V = bus_sol(:,2);       % Voltage Magnitude
theta = bus_sol(:,3)*deg_rad;
V0 = V.*exp(1i*theta);
Vref = V(3,1);
Vpcc = V0(3,1);
Vconv = V0(4,1);
Vlcl = V0(5,1);
Vgrid = V0(6,1);

% Bus 3 Shunt Initialization
Icpcc=-Vpcc*Ypu3;
Vc3 = Vpcc+Icpcc*R3_pu;

% Bus 6 Shunt Initialization
Ic6 = -Vgrid*Ypu6;
Vc6 = Vgrid + Ic6*R6_pu;

% Load 1 Initialization
YL=diag((bus(:,6)-1i*bus(:,7))./V.^2);%Constant Impedence Load model
YLS = diag((bus(:,6)-1i*bus(:,7)));
disp(YLS);
disp(YL);
disp(YL(3,3));
disp('YLINV : ');
% disp(inv(YL))
disp(inv(YL(3,3)));
disp(YL(6,6));


YL=diag((bus(:,6)-1i*bus(:,7))./V.^2);%Constant Impedence Load model
Zload_pu = inv(YL(3,3));
I_load = Vpcc/Zload_pu;

% Line Current Initialization
Igrid=(Vpcc-Vgrid)/(1i*L2_pu);

% Load 2 Initializatoin
Zload2_pu = inv(YL(6,6));
I_load_2 = Vgrid/Zload2_pu;


%% Initialize DFIG and Inverter
%% DFIG_Init : 

%% Terminal power and voltage at DFIG
Pdfig0=bus_sol(1,4);
Qdfig0=bus_sol(1,5);
Vdfig0 = bus_sol(1,2).*exp(1i*bus_sol(1,3)*pi/180);
Ibus0 = conj((Pdfig0+1i*Qdfig0)./Vdfig0); %Idfig=Is+Igsc
Vinf0 = bus_sol(3,2).*exp(1i*bus_sol(3,3)*pi/180);

%% Terminal voltage & current in dq components
idst0=real(Ibus0);
iqst0=imag(Ibus0);

%% Initialize DFIG
Vs=Vdfig0;

Pdfig0_temp=Pdfig0;
Qdfig0_temp=Qdfig0;

[x, err1] = fsolve(@(x)init_dfig(x,ws,Xs_pu,Xm_pu,Xr_pu,Rs_pu,Rr_pu,Vs,Rg_pu,Lg_pu,Pdfig0_temp,Qdfig0_temp),...
        0.1*rand(1,11),optimset('TolFun',1e-16,'TolX',1e-16));
    
Vr0=x(1);
theta_vr0=x(2);
Is0=x(3);
theta_is0=x(4);
Ir0=x(5);
theta_ir0=x(6);
wr0=x(7);
Vs0=abs(Vs);
theta_vs0=angle(Vs);
Vc0=x(8);
theta_vc0=x(9);
Ic0=x(10);
theta_ic0=x(11);

%% Calculate variables in dq
Vr0 = Vr0.*exp(1i*theta_vr0);
vdr0=real(Vr0);
vqr0=imag(Vr0);

Is0 = Is0.*exp(1i*theta_is0);
ids0=real(Is0);
iqs0=imag(Is0);

Vs0 = Vdfig0;
vds0=real(Vs0);
vqs0=imag(Vs0);

Ir0 = Ir0.*exp(1i*theta_ir0);
idr0=real(Ir0);
iqr0=imag(Ir0);

Vc0 = Vc0.*exp(1i*theta_vc0);
vdc0=real(Vc0);
vqc0=imag(Vc0);

Ic0 = Ic0.*exp(1i*theta_ic0);
idc0=real(Ic0);
iqc0=imag(Ic0);

%% Define the state-space model

% dx/dt = Ax + Bu            x = [psi_s, psi_r]
% y     = Cx                 y = [is, ir]


dfigdat.param=[Rs_pu Xs_pu Xls_pu  Rr_pu Xr_pu Xlr_pu Xm_pu ws wb]';
s = 1 - wr0;

Agen=[-Rs_pu/(sigma*Xs_pu)       ws                 Rs_pu*Xm_pu/(sigma*Xs_pu*Xr_pu)  0
          -ws                -Rs_pu/(sigma*Xs_pu)       0                   Rs_pu*Xm_pu/(sigma*Xs_pu*Xr_pu)       
          Rr_pu*Xm_pu/(sigma*Xs_pu*Xr_pu)  0                  -Rr_pu/(sigma*Xr_pu)        s
          0                   Rr_pu*Xm_pu/(sigma*Xs_pu*Xr_pu) -s                 -Rr_pu/(sigma*Xr_pu)];

dfigdat.agen=Agen;


Curr=[1/(sigma*Xs_pu)              0                 -Xm_pu/(sigma*Xs_pu*Xr_pu)        0;
      0                        1/(sigma*Xs_pu)        0                     -Xm_pu/(sigma*Xs_pu*Xr_pu)
       -Xm_pu/(sigma*Xs_pu*Xr_pu)        0                 1/(sigma*Xr_pu)             0
       0                       -Xm_pu/(sigma*Xs_pu*Xr_pu)   0                      1/(sigma*Xr_pu)];

dfigdat.x0 = inv(Curr)*[ids0;iqs0;idr0;iqr0];
dfigdat.u0 = [vds0;vqs0;vdr0;vqr0];

%fluxes
psi_s=dfigdat.x0(1,1)+1i*dfigdat.x0(2,1);
psi_r=dfigdat.x0(3,1)+1i*dfigdat.x0(4,1);

psi_qm0=Xm_pu*(iqs0+iqr0);
psi_dm0=Xm_pu*(ids0+idr0);
psi_ds0=Xs_pu*ids0+Xm_pu*idr0;
psi_qs0=Xs_pu*iqs0+Xm_pu*iqr0;
psi_dr0=Xr_pu*idr0+Xm_pu*ids0;
psi_qr0=Xr_pu*iqr0+Xm_pu*iqs0;
 
steady_dfig = wb*(Agen*dfigdat.x0+dfigdat.u0);

omegat=0;
Trans_init=[sin(omegat)         cos(omegat)            1
            sin(omegat-2*pi/3) cos(omegat-2*pi/3)      1
            sin(omegat+2*pi/3) cos(omegat+2*pi/3)      1];

Irabc0=Trans_init*[idr0;iqr0;0];
%Irabc0_ang=[theta_ir0+pi/2; theta_ir0-2*pi/3+pi/2 ;theta_ir0+2*pi/3+pi/2].*180/pi;
Irabc0_ang=[theta_ir0; theta_ir0-2*pi/3;theta_ir0+2*pi/3].*180/pi;
Isabc0=Trans_init*[ids0;iqs0;0];
%Isabc0_ang=[theta_is0+pi/2; theta_is0-2*pi/3+pi/2 ;theta_is0+2*pi/3+pi/2].*180/pi;
Isabc0_ang=[theta_is0; theta_is0-2*pi/3;theta_is0+2*pi/3].*180/pi;

%[ s,0,  Isabc0',  Isabc0_ang',Irabc0',  Irabc0_ang']

Te0 = psi_qm0*idr0 - psi_dm0*iqr0;
Tm0 = -Te0;

dfigdat.param=[Rs_pu Xs_pu Xls_pu  Rr_pu Xr_pu Xlr_pu Xm_pu ws wb]';

Ps0=vqs0*iqs0+vds0*ids0;
Qs0=vqs0*ids0-vds0*iqs0;
%% RSC current controller
sigma = 1-Xm_pu^2/(Xs_pu*Xr_pu);

%%inner loop constants
f_bw_in = 10; % desired bandwidth in Hz.
wn = 2*pi*f_bw_in;
ki_i = wn^2*sigma*Xr_pu/wb;
kp_i = 2*wn*1.2*sigma*Xr_pu/wb-Rr_pu;

mult_i = 0.3;
% mult_i=1;
kp_i = kp_i*mult_i;

% convert variables to voltage RF

Vr0_rsc = Vr0*exp(-1i*theta_vs0);
Vs0_rsc = Vs0*exp(-1i*theta_vs0);
Ir0_rsc = Ir0*exp(-1i*theta_vs0);
Is0_rsc = Is0*exp(-1i*theta_vs0);

vdr0_rsc=real(Vr0_rsc);
vqr0_rsc=imag(Vr0_rsc);

vds0_rsc=real(Vs0_rsc);
vqs0_rsc=imag(Vs0_rsc);

idr0_rsc=real(Ir0_rsc);
iqr0_rsc=imag(Ir0_rsc);

ids0_rsc=real(Is0_rsc);
iqs0_rsc=imag(Is0_rsc);

% inner-loop
%d-axis
cc_d_rsc = s*(sigma*Xr_pu*iqr0_rsc - vds0_rsc*Xm_pu/(Xs_pu*1));
init_vdr0 = vdr0_rsc+cc_d_rsc;

%q-axis
cc_q_rsc=s*sigma*Xr_pu*idr0_rsc;

init_vqr0=vqr0_rsc-cc_q_rsc;

%outer loop
mq=Xm_pu/Xs_pu;
tau=0.1;
kpki=0.01;
ki_qs=1/((tau-kpki)*mq);
kp_qs=kpki*ki_qs;
nrq=[kpki 1];
drq=[tau 1];

%outerloop for wr
H = Hg+Ht;
f_bw_out=f_bw_in/10;
wn=2*pi*f_bw_out;
KT=Xm_pu/Xs_pu;
ki_wr=wn^2*H/KT;
kp_wr=4*wn*H/KT;
ki_wr=3;
kp_wr=0;

%% Grid Side Converter
%variable transformation
Vs0_gsc=Vs0*exp(-1i*theta_vs0);
Ic0_gsc=Ic0*exp(-1i*theta_vs0);
Vc0_gsc=Vc0*exp(-1i*theta_vs0);

vdc0_gsc=real(Vc0_gsc);
vqc0_gsc=imag(Vc0_gsc);

idc0_gsc=real(Ic0_gsc);
iqc0_gsc=imag(Ic0_gsc);

vds0_gsc=real(Vs0_gsc);
vqs0_gsc=imag(Vs0_gsc);

Sg=Vs0*conj(Ic0);
Sc=Vc0*conj(Ic0);

% initialize GSC dynamic

Agsc = (wb/Lg_pu)*[-Rg_pu ws*Lg_pu;-ws*Lg_pu -Rg_pu];
Bgsc = [wb/Lg_pu 0;0 wb/Lg_pu];

gscdat.x0=[idc0;iqc0];
gscdat.param=[Lg_pu Rg_pu ws wb]';

gscdat.afil=Agsc;
gscdat.bfil=Bgsc;

gscdat.u0=[vds0-vdc0;vqs0-vqc0];

steady_gsc = gscdat.afil*gscdat.x0+gscdat.bfil*gscdat.u0;


%%inner loop
f_bw_in = 10; % desired bandwidth in Hz.
wn=2*pi*f_bw_in;
ki_ig=wn^2*Lg_pu/wb;
kp_ig = 2*wn*1.2*Lg_pu/wb-Rg_pu;

%d-axis
cc_d_gsc = ws*Lg_pu*iqc0_gsc+vds0_gsc;
init_vdc0 = -vdc0_gsc+cc_d_gsc;

%q-axis
cc_q_gsc = -ws*Lg_pu*idc0_gsc+vqs0_gsc;
init_vqc0 = -vqc0_gsc+cc_q_gsc;

nr = [kp_ig/(Lg_pu/wb) ki_ig/(Lg_pu/wb)];
dr = [1 (Rg_pu+kp_ig)/(Lg_pu/wb) ki_ig/(Lg_pu/wb)];

%DC voltage
TauDC = Cdc*Vdc^2/(Mvabase*1e6);
f_bw_out=f_bw_in/10;
wn=2*pi*f_bw_out;


kp_qg=0;
ki_qg=30;

ki_pg=wn^2*TauDC;
kp_pg=2*wn*TauDC;


nvdc=[kp_pg/(TauDC) ki_pg/(TauDC)];
dvdc=[1 kp_pg/(TauDC) ki_pg/(TauDC)];

%% PLL
kp_PLL = 60; ki_PLL = 1400; 



%% Drive-train 
%Define the system diff equations


Ashaft=[-wb*(Dtg)/(2*Ht)     wb*Dtg/(2*Ht)        -Ktg/(2*Ht)
        wb*Dtg/(2*Hg)          -wb*Dtg/(2*Hg)    Ktg/(2*Hg)
        wb                     -wb                   0];
    
    
Bshaft=[1/(2*Ht)  0         0
        0        1/(2*Hg)  0
        0         0         0];
    
 %initialize drive train state
 wt0=wr0;
 Ttw0=-Te0/Ktg;

shaftdat.x0=[wt0;wr0;Ttw0];
shaftdat.param=[Hg Ht Dt Dg Dtg Ktg]';
shaftdat.u0=[Tm0;Te0;0];

shaftdat.Ashaft=Ashaft;
shaftdat.Bshaft=Bshaft;

steady_shaft=Ashaft*shaftdat.x0+shaftdat.Bshaft*shaftdat.u0;

%% calculate wind speed
Pt = Tm0.*wt0;
[Vw0, error] = fsolve(@(x)find_wind_speed(x,R,Cpmax,Pt*Sdfig*1e6),10,optimset('TolFun',1e-16,'TolX',1e-16));

%% GFL_init:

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
disp('theta : ');
disp(theta);
disp('theta_pll');
disp(theta_pll);
Vpcc_c=Vpcc*exp(-1i*theta_pll); 
Vconv_c=Vconv*exp(-1i*theta_pll); 
Ic2p_c=Ic2p*exp(-1i*theta_pll);

%Outer Loop States
PsiP0=real(Ic2p_c);
PsiV0=imag(Ic2p_c);

%inner loop states
PsiId0=real(Vconv_c)-real(Vpcc_c)+X*imag(Ic2p_c);
PsiIq0=imag(Vconv_c)-imag(Vpcc_c)-X*real(Ic2p_c);

%% PLL
kp_PLL = 60;
ki_PLL = 1400;




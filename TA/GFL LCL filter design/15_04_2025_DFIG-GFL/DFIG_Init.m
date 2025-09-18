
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


 

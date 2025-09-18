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





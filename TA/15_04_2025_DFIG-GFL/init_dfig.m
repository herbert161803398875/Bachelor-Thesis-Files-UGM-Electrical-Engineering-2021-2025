function F = init_dfig(x,ws,Xs_pu,Xm_pu,Xr_pu,Rs_pu,Rr_pu,Vs,Rg_pu,Xg_pu,Pdfig,Qdfig)
%x(1)=|Vr|
%x(2)=theta_vr
%x(3)=|Is|
%x(4)=theta_is
%x(5)=|Ir|
%x(6)=theta_ir
%x(7)=wr
%% Define algebraic variables
Vr=x(1);
theta_vr=x(2);
Is=x(3);
theta_is=x(4);
Ir=x(5);
theta_ir=x(6);
wr=x(7);
Vc=x(8);
theta_vc=x(9);
Ic=x(10);
theta_ic=x(11);

theta_vs=angle(Vs);
Vs=abs(Vs);
s=(ws-wr);
%% Define the function
F = [ Vs*cos(theta_vs)-Rs_pu*Is*cos(theta_is)+Xs_pu*Is*sin(theta_is)+Xm_pu*Ir*sin(theta_ir); %Vs
    Vs*sin(theta_vs)-Rs_pu*Is*sin(theta_is)-Xs_pu*Is*cos(theta_is)-Xm_pu*Ir*cos(theta_ir);
    
    Vr*cos(theta_vr)+s*Xm_pu*Is*sin(theta_is)-Rr_pu*Ir*cos(theta_ir)+s*Xr_pu*Ir*sin(theta_ir); %Vr
    Vr*sin(theta_vr)-s*Xm_pu*Is*cos(theta_is)-Rr_pu*Ir*sin(theta_ir)-s*Xr_pu*Ir*cos(theta_ir);
    
   Pdfig+Vs*Is*cos(theta_vs-theta_is)+Vs*Ic*cos(theta_vs-theta_ic); % Pdfig=Ps+Pc
   Qdfig+Vs*Is*sin(theta_vs-theta_is); %Qdfig=Qs
   Vs*Ic*sin(theta_vs-theta_ic); %Qgsc=0
   
   Pdfig+Is^2*Rs_pu+Ir^2*Rr_pu+Ic^2*Rg_pu-(1-s)^3; %Pmech=Pdfig+losses
   
   Vc*Ic*cos(theta_vc-theta_ic)-Vr*Ir*cos(theta_vr-theta_ir); %Pr=Pc


   Vs*cos(theta_vs)-Vc*cos(theta_vc)-Ic*cos(theta_ic)*Rg_pu+Ic*sin(theta_ic)*Xg_pu;
   Vs*sin(theta_vs)-Vc*sin(theta_vc)-Ic*sin(theta_ic)*Rg_pu-Ic*cos(theta_ic)*Xg_pu;

    ];
end  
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






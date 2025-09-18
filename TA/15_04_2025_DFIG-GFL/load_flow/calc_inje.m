kc = 0.5;
Bkm = 1/0.11;
k = 8;
m = 6;
K = kc/(kc-1);
Vk = bus_sol(k,2);
Vm = bus_sol(m,2);
Ak = bus_sol(k,3)*pi/180;
Am = bus_sol(m,3)*pi/180;


Pk = K*Vk*Vm*Bkm*sin(Ak-Am);
Qk = K*Bkm*(Vk^2-Vk*Vm*cos(Ak-Am));

Pm = K*Vm*Vk*Bkm*sin(Am-Ak);
Qm = K*Bkm*(Vm^2-Vm*Vk*cos(Am-Ak));

[Pk Pm Qk Qm];

yk = conj(Pk+j*Qk)/Vk^2;
ym = conj(Pm+j*Qm)/Vm^2;
return

bus(8,6) = bus(8,6) - Pk;
bus(6,6) = bus(6,6) - Pm;
bus(8,7) = bus(8,7) - Qk;
bus(6,7) = bus(6,7) - Qm;
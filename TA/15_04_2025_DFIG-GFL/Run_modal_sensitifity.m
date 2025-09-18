clear 
clc
Tsim=1.5;
Tfault=1;
mult=0.3:.2:1.3;
% mult=-1:.2:1;

for ii=1:length(mult)
mult_i=mult(1,ii);
%% Linearization
main_simulation
timeop=0;
io = getlinio('DFIG_dq');
opt = linearizeOptions('StoreAdvisor',true);
op = findop('DFIG_dq',timeop);
[sys, linop, info]=linearize('DFIG_dq',op,io,opt);
Afull=sys.a;
Bfull=sys.b;
Cfull=sys.c;
Dfull=sys.d;
x_state=sys.StateName;
eigen=eig(Afull);
eigen=real(eigen)+1i*(imag(eigen)./(2*pi));
hold on
plot(eigen,'x','LineWidth',2)
end
hold off



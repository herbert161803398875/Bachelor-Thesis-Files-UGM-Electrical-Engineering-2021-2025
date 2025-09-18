Tsim=3;
Tfault=1;
%% Linearization
timeop=0;
io = getlinio('DFIG_dq')
opt = linearizeOptions('StoreAdvisor',true);
op = findop('DFIG_dq',timeop);
[sys, linop, info]=linearize('DFIG_dq',op,io,opt);
Afull=sys.a;
Bfull=sys.b;
Cfull=sys.c;
Dfull=sys.d;
x_state=sys.StateName;

%% Modal Analysis
[eigen,damp,freq,par,aa_infosum]=cal_modal(Afull,x_state);
plot(eigen,'x','LineWidth',2)

% Participation
fname1='modal_report.txt';
foutput=fopen(fname1,'w');
fprintf(foutput,'%6.150s\n','---------------------------------------------------------------------------------------------------------------------------------------------------------------------------');
fprintf(foutput,'%5.5s  %5.15s %15.15s %15.15s %20.15s %20.15s\n','|','Eigenvalues','Frequency','Damping','Participation','States');
fprintf(foutput,'%6.150s\n','---------------------------------------------------------------------------------------------------------------------------------------------------------------------------');
for ii=1:length(aa_infosum)
fprintf(foutput,' %5.5s %6.30s %5.5s %6.4f %5.5s%6.4f %5.5s %10.4f %5.5s %5.40s\n','|',num2str(aa_infosum{ii,1}),'|',abs(imag(aa_infosum{ii,1})/(2*pi)),'|',(-real(aa_infosum{ii,1})*100)./abs(aa_infosum{ii,1}),'|',aa_infosum{ii,2},'|',aa_infosum{ii,3}); 
end
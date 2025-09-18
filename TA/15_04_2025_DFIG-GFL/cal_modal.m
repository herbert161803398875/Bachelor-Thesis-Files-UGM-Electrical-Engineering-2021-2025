function[eigen,damp,freq,par,infosum] = cal_modal(a,states)
%input = matrix a
%%  eigenvalues
[R,X] = eig(a);
e=diag(X);
eigen = e;%l = length(e);
%%  frequencies
freq=abs(imag(e)/(2*pi));

%%  damping ratios
damp= (-real(e)*100)./abs(e);

%%  participation matrix
 L = inv(R);
 P=R.*L.';
 l = length(P);
par=abs(P);
par = par./max(par);
ver_po=ones(l,1);

for ii=1:length(eigen)
    states{ii}=strrep(states{ii},sprintf('\n'),'');
end

for n=1:l
    temp=par(:,n);
    [temp1 idx]=sort(temp,'descend');
    idx2=find(temp1>=0.01);
    temp1=temp1(idx2);
    idx=idx(idx2);
    states_temp=states(idx);
    states_temp=states_temp(idx2);
    B{n}=states_temp;
    A{n}=num2cell(temp1);
    e_tem=e(n)*ver_po(idx2);
    E{n}=num2cell(e_tem);
end
C = {E{:}; A{:} ;B{:}};
D=[];
for n=1:l
  D=[D ;C{:,n}];
end
infosum=D;


function [Jac11,Jac12,Jac21,Jac22]=form_jac_facts(bus,V,ang,ang_red,volt_red)
% Syntax:  [Jac] = form_jac(V,ang,Y,ang_red,volt_red)
%          [Jac11,Jac12,Jac21,Jac22] = form_jac(V,ang,Y,...
%                                      ang_red,volt_red)
%
% Purpose: form the Jacobian matrix using sparse matrix techniques
%
% Input:   V        - magnitude of bus voltage
%          ang      - angle(rad) of bus voltage
%          Y        - admittance matrix
%          ang_red  - matrix to eliminate swing bus  voltage magnitude and angle 
%                     entries
%          volt_red - matrix to eliminate generator bus voltage magnitude
%                     entries
% Output:  Jac      - jacobian matrix
%          Jac11,Jac12,Jac21,Jac22 - submatrices of 
%                                      jacobian matrix  
% See also:   
%
% Calls:
%
% Called By:   vsdemo loadflow

% (c) Copyright 1991-1996 Joe H. Chow - All Rights Reserved
%
% History (in reverse chronological order)
% Version:   2.0
% Author:    Graham Rogers
% Date:      March 1994
% Purpose:   eliminated do loops to improve speed
% Version:   1.0
% Author:    Kwok W. Cheung, Joe H. Chow
% Date:      March 1991
%
% ***********************************************************

bcp_var,
volt = svolt; theta = stheta;
jay = sqrt(-1);
exp_ang = exp(jay*ang);
% Voltage rectangular coordinates
V_rect = V.*exp_ang;
CV_rect=conj(V_rect);
Y_con = conj(Y);
%vector of conjugate currents
i_c=Y_con*CV_rect;
% complex power vector
S=V_rect.*i_c;
S=sparse(diag(S));
Vdia=sparse(diag(V_rect));
CVdia=conj(Vdia);
Vmag=sparse(diag(abs(V)));
S1=Vdia*Y_con*CVdia;
[J11_fact,J12_fact,J21_fact,J22_fact]= jac_facts(bus);

%  
% J11_f = sparse(J11_fact);
% J12_f = sparse(J12_fact);
% J21_f = sparse(J21_fact);
% J22_f = sparse(J22_fact);

J11_fact = sparse(ang_red*J11_fact*ang_red');
J12_fact = sparse(ang_red*J12_fact*volt_red');
J21_fact = sparse(volt_red*J21_fact*ang_red');
J22_fact = sparse(volt_red*J22_fact*volt_red');


% J11_n15 = sparse(-imag(S-S1));
% J12_n15 = sparse(real(S+S1));
% J21_n15 = sparse(real(S-S1));
% J22_n15 = sparse(imag(S+S1));
% 
% 
% J11_00 = J11_n15-J11_f;
% J12_00 = J12_n15-J12_f;
% J21_00 = J21_n15-J21_f;
% J22_00 = J22_n15-J22_f;
% 
% save jac_data00 J11_00 J12_00 J21_00 J22_00;

t1=((S+S1)/Vmag)*volt_red';
t2=(S-S1)*ang_red';

J11=-ang_red*imag(t2);
J12= ang_red*real(t1);
J21= volt_red*real(t2);
J22= volt_red*imag(t1);

if nargout > 3
   Jac11 = J11-J11_fact; clear J11
   Jac12 = J12-J12_fact; clear J12
   Jac21 = J21-J21_fact; clear J21
   Jac22 = J22-J22_fact; clear J22
else
   Jac11 = [J11-J11_fact J12-J12_fact;
	        J21-J21_fact J22-J22_fact];
                   
end

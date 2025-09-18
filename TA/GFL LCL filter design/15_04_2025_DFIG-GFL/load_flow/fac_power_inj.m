
function [Pi_fact,Qi_fact]=fac_power_inj(bus);
    
bcp_var;
   
volt = svolt; theta = stheta;

    % injection model of facts devices
tmp =zeros(size(bus,1),1);

Pik_fact = tmp; Qik_fact = tmp;
Pim_fact = tmp; Qim_fact = tmp;

% ************************* STARTS ***********************************
%                    SMES Power Injection  
if nsms ~= 0  
    m = size(smes_con,1);
    for i = 1:1:m
        if sms_id(i,2) == 1
            fb = smes_con(i,2); tb = smes_con(i,2); 
            % SMES is a shunt device and injection models afffects only one bus
            Pik_fact(fb,1) = Pik_fact(fb,1)+ smes_con(i,10);  % Pk
            Qik_fact(fb,1) = Qik_fact(fb,1)+ smes_con(i,11);  % Qk
             
        end;
    end;
    
else
end;

%                   SMES Power Injection  
% ************************* ENDS *************************************



% ************************* STARTS ***********************************
%                    UPFC Power Injection  


if nupfc ~= 0  
    m = size(upfc_con,1);
    
    for i = 1:1:m
        if upfc_id(i,2) == 1
            fb = upfc_con(i,2); tb = upfc_con(i,12); 
                  
            r = upfc_r(i,1); gama = upfc_g(i,1); bs= upfc_bs(i,1);
            theta_km = theta(fb,1)-theta(tb,1); vk = volt(fb,1); vm = volt(tb,1);
            x = theta_km+gama;
            x1 = r*vk*vm*real(Y(fb,tb)); x2 = r*vk*vm*imag(Y(fb,tb));
            
            x3 = r*r*vk*vk*real(Y(fb,tb))+2*r*vk*vk*real(Y(fb,tb))*cos(x);
            x4 = r*vk*vk*(real(Y(fb,tb))*sin(gama)+imag(Y(fb,tb))*cos(gama));
            
            Pik_fact(fb,1) = Pik_fact(fb,1) + x3 - x1*cos(x)-x2*sin(x);    
            Qik_fact(fb,1) = Qik_fact(fb,1) - x4;
            Pim_fact(tb,1) = Pim_fact(tb,1) - x1*cos(x) + x2*sin(x);
            Qim_fact(tb,1) = Qim_fact(tb,1) + x1*sin(x) + x2*cos(x);
            
            
        end;
    end;
    
    
else
end

%                   UPFC Power Injection  
% ************************* ENDS *************************************


% ************************* STARTS ***********************************
%                    CPS Power Injection  

if ncps ~= 0  
    m = size(cps_con,1);
    for i = 1:1:m
        if cps_id(i,2) == 1
            fb = cps_con(i,2); tb = cps_con(i,12); 
            fai=cps_phi;
            theta_km = theta(fb,1)-theta(tb,1);
            theta_mk = -theta_km;
            cos_theta_km_phi = cos(theta_km)-cos(theta_km+fai);
            sin_theta_km_phi = sin(theta_km)-sin(theta_km+fai);
            cos_theta_mk_phi = cos(theta_mk)-cos(theta_mk-fai);
            sin_theta_mk_phi = sin(theta_mk)-sin(theta_mk-fai);
            
            vk = volt(fb,1); vm = volt(tb,1);
            
            x1 = vk*vm*(real(Y(fb,tb))*cos_theta_km_phi);
            x2 = vk*vm*(imag(Y(fb,tb))*sin_theta_km_phi);
            x3 = vk*vm*(real(Y(fb,tb))*sin_theta_km_phi);
            x4 = vk*vm*(imag(Y(fb,tb))*cos_theta_km_phi);
            
            
            x5 = vm*vk*(real(Y(tb,fb))*cos_theta_mk_phi);
            x6 = vm*vk*(imag(Y(tb,fb))*sin_theta_mk_phi);
            x7 = vm*vk*(real(Y(tb,fb))*sin_theta_mk_phi);
            x8 = vm*vk*(imag(Y(tb,fb))*cos_theta_mk_phi);
            
            
            Pik_fact(fb,1) = Pik_fact(fb,1)+ x1+x2;  % Pk
            Qik_fact(fb,1) = Qik_fact(fb,1)+ x3-x4;  % Qk
            
            Pim_fact(tb,1) = Pim_fact(tb,1)+ x5+x6;  % Pk
            Qim_fact(tb,1) = Qim_fact(tb,1)+ x7-x8;  % Qk
        end;
    end;
else
end;
       
%                   CPS Power Injection  
% ************************* ENDS *************************************


% ************************* STARTS ***********************************
%                    CSC Power Injection                             *

if ncsc ~= 0  
    m = size(csc_con,1);
    for i = 1:1:m
        if csc_id(i,2) == 1
            fb = csc_con(i,2); tb = csc_con(i,6); 
            comp_csc= csc_kc(i,1)/(csc_kc(i,1)-1.0); % with no additional bus
        %    comp_csc= csc_kc(i,1)/(csc_kc(i,1)-0.01); % balu's model additional bus
            theta_km = theta(fb,1)-theta(tb,1);
            theta_mk = -theta_km;
            vk = volt(fb,1); vm = volt(tb,1);
            
            x1 = comp_csc*(imag(Y(fb,tb)))*vk*vm*sin(theta_km);
            x2 = comp_csc*(imag(Y(fb,tb)))*vk*vm*cos(theta_km);
            x3 = comp_csc*vk*vk*(imag(Y(fb,tb)));
            x4 = comp_csc*vm*vm*(imag(Y(tb,fb)));
            
            Pik_fact(fb,1) = Pik_fact(fb,1)+ x1;  % Pk
            Qik_fact(fb,1) = Qik_fact(fb,1)- x2+x3;  % Qk
            
            Pim_fact(tb,1) = Pim_fact(tb,1)-x1;  % Pm
            Qim_fact(tb,1) = Qim_fact(tb,1)-x2+x4;  % Qm
        end;
    end;
else
end;

%                    CSC Power Injection  
% ************************* ENDS *************************************


% ************************* STARTS ***********************************
%                    SVC Power Injection  

if nsvc ~= 0  
    m = size(svc_con,1);
    for i = 1:1:m
        if svc_id(i,2) == 1
            fb = svc_con(i,2);
            
            vk = volt(fb,1); 
            comp_svc = svc_bsvc(i,1);          
            Qik_fact(fb,1) = Qik_fact(fb,1)+comp_svc*vk*vk;  % Qk
                     
        end;
    end;
else
end;

%                    SVC Power Injection  
% ************************* ENDS *************************************

% ************************* STARTS ***********************************
%                    SSSC Power Injection  

if nsssc ~= 0  
    m = size(sssc_con,1);
    for i = 1:1:m
        if sssc_id(i,2) == 1
            fb = sssc_con(i,2); tb = sssc_con(i,6);
            sssc_volt = sssc_vq(i,1);
            theta_km_by_2 = (theta(fb,1)-theta(tb,1))/2;
            theta_mk_by_2 = -theta_km_by_2;
            vk = volt(fb,1); vm = volt(tb,1);
            v_mean = (vk+vm)/2;
                        
            x1 = sssc_volt*(imag(Y(fb,tb)))*v_mean*cos(theta_km_by_2);
            x2 = sssc_volt*(imag(Y(fb,tb)))*v_mean*sin(theta_km_by_2);
            x3 = sssc_volt*(imag(Y(tb,fb)))*v_mean*cos(theta_mk_by_2);
            x4 = sssc_volt*(imag(Y(tb,fb)))*v_mean*sin(theta_mk_by_2);
            
            Pik_fact(fb,1) = Pik_fact(fb,1)- x1;  % Pk
            Qik_fact(fb,1) = Qik_fact(fb,1)- x2;  % Qk
            
            Pim_fact(tb,1) = Pim_fact(tb,1)+x3;  % Pm
            Qim_fact(tb,1) = Qim_fact(tb,1)+x4;  % Qm
        end;
    end;
else
end;

%                    SSSC Power Injection  
% ************************* ENDS *************************************


% ************************* STARTS ***********************************
%                    SSSCES Power Injection  


if nsssces ~= 0  
    m = size(sssces_con,1);
    
    for i = 1:1:m
        if sssces_id(i,2) == 1
            fb = sssces_con(i,2); tb = sssces_con(i,9); 
                  
            r = sssces_r(i,1); gama = sssces_g(i,1); bs= sssces_bs(i,1);
            theta_km = theta(fb,1)-theta(tb,1); vk = volt(fb,1); vm = volt(tb,1);
            x = theta_km+gama;
            x1 = r*vk*vm*real(Y(fb,tb)); x2 = r*vk*vm*imag(Y(fb,tb));
            
            x3 = r*vk*vk*(real(Y(fb,tb))*cos(gama)-imag(Y(fb,tb))*sin(gama));
            x4 = r*vk*vk*(real(Y(fb,tb))*sin(gama)+imag(Y(fb,tb))*cos(gama));
            
            Pik_fact(fb,1) = Pik_fact(fb,1) + x3;    
            Qik_fact(fb,1) = Qik_fact(fb,1) - x4;
            Pim_fact(tb,1) = Pim_fact(tb,1) - x1*cos(x) + x2*sin(x);
            Qim_fact(tb,1) = Qim_fact(tb,1) + x1*sin(x) + x2*cos(x);
            
            
        end;
    end;
    
    
else
end

%                   sssces Power Injection  
% ************************* ENDS *************************************

% ************************* STARTS ***********************************
%                    STATCOM Power Injection  

if nstatcom ~= 0  
    m = size(statcom_con,1);
    for i = 1:1:m
        if  statcom_id(i,2) == 1
            fb = statcom_con(i,2);
            
            vk = volt(fb,1); 
            comp_statcom = statcom_vstat(i,1);
            x1=(vk^2*statcom_bs(i,1))-(vk*statcom_vstat(i,1)*statcom_bs(i,1));
            Qik_fact(fb,1) = Qik_fact(fb,1)-x1;  % Qk
                     
        end;
    end;
else
end;

%                    STATCOM Power Injection  
% ************************* ENDS *************************************



Pi_fact = Pik_fact + Pim_fact;
Qi_fact = Qik_fact + Qim_fact;

return
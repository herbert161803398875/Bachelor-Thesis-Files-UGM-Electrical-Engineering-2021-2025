function [J11,J12,J21,J22]= jac_facts(bus)

bcp_var;

   
volt = svolt; theta = stheta;

% fb from bus at which facts connected
% tb to bus   at which facts connected
    % injection model of facts devices
tmp =zeros(size(bus,1),size(bus,1));

J11 = tmp; J12 = tmp; J21 = tmp; J22 = tmp;

% ************************* STARTS ***********************************
%                    Jacobian relating SMES Power Injection  
if nsms ~= 0  
    m = size(smes_con,1);
    
    for i = 1:1:m
        if sms_id(i,2) == 1
            fb = smes_con(i,2); tb = smes_con(i,2); 
            % SMES is a shunt device and injection models afffects only one bus
            
            J11(fb,fb)= J11(fb,fb)+0.0; % SMES modelled as a constant power device;
            
            
            J12(fb,fb)= J12(fb,fb)+0.0; % SMES modelled as a constant power device;
            
            
            J21(fb,fb)= J21(fb,fb)+0.0; % SMES modelled as a constant power device;
            
            
            J22(fb,fb)= J22(fb,fb)+0.0; % SMES modelled as a constant power device;
            
        end;
    end;
    
else
end;

%                   Jacobian relating SMES Power Injection  
% ************************* ENDS *************************************



% ************************* STARTS ***********************************
%                    Jacobian relating UPFC Power Injection  

if nupfc ~= 0  
    m = size(upfc_con,1);
    
    for i = 1:1:m
        if upfc_id(i,2) == 1
            fb = upfc_con(i,2); tb = upfc_con(i,12); 
            
            r = upfc_r(i,1); gama = upfc_g(i,1); bs= upfc_bs(i,1);
            theta_km = theta(fb,1)-theta(tb,1); vk = volt(fb,1); vm = volt(tb,1);
            x = theta_km+gama;
            x1 = r*vk*vm*real(Y(fb,tb)); x2 = r*vk*vm*imag(Y(fb,tb));
            x3 = 2*r*r*vk*real(Y(fb,tb))+4*r*vk*real(Y(fb,tb))*cos(gama);
            x4 = 2*r*vk*(real(Y(fb,tb))*sin(gama)+imag(Y(fb,tb))*cos(gama));
            
            J11(fb,fb)= J11(fb,fb) + x1*sin(x)-x2*cos(x);
            J11(fb,tb)= J11(fb,tb) - x1*sin(x)+x2*cos(x);  
            J11(tb,fb)= J11(tb,fb) + x1*sin(x)+x2*cos(x);  
            J11(tb,tb)= J11(tb,tb) - x1*sin(x)-x2*cos(x);  
            
            J12(fb,fb)= J12(fb,fb) + x3 - (x1*cos(x)+x2*sin(x))/vk; 
            J12(fb,tb)= J12(fb,tb) - (x1*cos(x)+x2*sin(x))/vm; 
            J12(tb,fb)= J12(tb,fb) - (x1*cos(x)-x2*sin(x))/vk; 
            J12(tb,tb)= J12(tb,tb) - (x1*cos(x)-x2*sin(x))/vm; 
            
            J21(fb,fb)= J21(fb,fb) + 0.0;
            J21(fb,tb)= J21(fb,tb) + 0.0;
            J21(tb,fb)= J21(tb,fb) + x1*cos(x)-x2*sin(x); 
            J21(tb,tb)= J21(tb,tb) - x1*cos(x)+x2*sin(x); 
            
            J22(fb,fb)= J22(fb,fb) - x4; 
            J22(fb,tb)= J22(fb,tb) + 0.0;
            J22(tb,fb)= J22(tb,fb) + (x1*sin(x)+x2*cos(x))/vk ; 
            J22(tb,tb)= J22(tb,tb) + (x1*sin(x)+x2*cos(x))/vm ;          
        end;
    end;
    
else
end

%                   Jacobian relating UPFC Power Injection  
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
              
               J11(fb,fb)= J11(fb,fb)+x4-x3;
               J11(fb,tb)= J11(fb,tb)+x3-x4;
               J11(tb,fb)= J11(tb,fb)+x7-x8;
               J11(tb,tb)= J11(tb,tb)+x8-x7;
                      
               J12(fb,fb)= J12(fb,fb)+(x1+x2)/vk; 
               J12(fb,tb)= J12(fb,tb)+(x1+x2)/vm; 
               J12(tb,fb)= J12(tb,fb)+(x5+x6)/vk; 
               J12(tb,tb)= J12(tb,tb)+(x5+x6)/vm; 
   
               J21(fb,fb)= J21(fb,fb)+x1+x2;
               J21(fb,tb)= J21(fb,tb)-x1-x2;
               J21(tb,fb)= J21(tb,fb)-x5-x6; 
               J21(tb,tb)= J21(tb,tb)+x5+x6; 
   
               J22(fb,fb)= J22(fb,fb)+(x3-x4)/vk ;
               J22(fb,tb)= J22(fb,tb)+(x3-x4)/vm ;
               J22(tb,fb)= J22(tb,fb)+(x7-x8)/vk ; 
               J22(tb,tb)= J22(tb,tb)+(x7-x8)/vm ;  
               
               
           end;
       end;
       
else
end

               
%                   CPS Power Injection  
% ************************* ENDS *************************************


% ************************* STARTS ***********************************
%                    CSC Power Injection  

if ncsc ~= 0  
   m = size(csc_con,1);

       for i = 1:1:m
           if csc_id(i,2) == 1
               
            fb = csc_con(i,2); tb = csc_con(i,6); 
             comp_csc= csc_kc(i,1)/(csc_kc(i,1)-1.0); % with no additional bus
           % comp_csc= csc_kc(i,1)/(csc_kc(i,1)-0.01); % balu's model additional bus
            theta_km = theta(fb,1)-theta(tb,1);
            theta_mk = -theta_km;
            vk = volt(fb,1); vm = volt(tb,1);
            
            x1 = comp_csc*(imag(Y(fb,tb)))*vk*vm*sin(theta_km);
            x2 = comp_csc*(imag(Y(fb,tb)))*vk*vm*cos(theta_km);
            x3 = comp_csc*vk*vk;
            x4 = comp_csc*vm*vm;
            x5 = comp_csc*imag(Y(fb,tb));   
                     
               J11(fb,fb)= J11(fb,fb) + x2;
               J11(fb,tb)= J11(fb,tb) - x2;
               J11(tb,fb)= J11(tb,fb) - x2;
               J11(tb,tb)= J11(tb,tb) + x2;
                      
               J12(fb,fb)= J12(fb,fb) + x1/vk; 
               J12(fb,tb)= J12(fb,tb) + x1/vm; 
               J12(tb,fb)= J12(tb,fb) - x1/vk; 
               J12(tb,tb)= J12(tb,tb) - x1/vm; 
   
               J21(fb,fb)= J21(fb,fb) + x1;
               J21(fb,tb)= J21(fb,tb) - x1;
               J21(tb,fb)= J21(tb,fb) + x1; 
               J21(tb,tb)= J21(tb,tb) - x1; 
   
               J22(fb,fb)= J22(fb,fb) + x5*(2*vk-vm*cos(theta_km)) ;
               J22(fb,tb)= J22(fb,tb) - x2/vm ;
               J22(tb,fb)= J22(tb,fb) - x2/vk ; 
               J22(tb,tb)= J22(tb,tb) + x5*(2*vm-vk*cos(theta_km)) ;  
               
               
           end;
       end;
       
else
end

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
            J22(fb,fb) = J22(fb,fb)+2.0*vk*comp_svc;  % Qk                   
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
                     
               J11(fb,fb)= J11(fb,fb)+ 0.5*x2;
               J11(fb,tb)= J11(fb,tb)- 0.5*x2;
               J11(tb,fb)= J11(tb,fb)+ 0.5*x4;
               J11(tb,tb)= J11(tb,tb)- 0.5*x4;
                      
               J12(fb,fb)= J12(fb,fb)-x1/vk; 
               J12(fb,tb)= 0; 
               J12(tb,fb)= 0; 
               J12(tb,tb)= J12(tb,tb)+x3/vm; 
   
               J21(fb,fb)= J21(fb,fb)- 0.5*x1;
               J21(fb,tb)= J21(fb,tb)+ 0.5*x1;
               J21(tb,fb)= J21(tb,fb)- 0.5*x3; 
               J21(tb,tb)= J21(tb,tb)+ 0.5*x3; 
   
               J22(fb,fb)= J22(fb,fb)- x2/vk ;
               J22(fb,tb)= 0 ;
               J22(tb,fb)= 0 ; 
               J22(tb,tb)= J22(tb,tb)+ x4/vm ;  
               
               
           end;
       end;
       
else
end

%                    SSSC Power Injection  
% ************************* ENDS *************************************


% ************************* STARTS ***********************************
%                    Jacobian relating SSSCES Power Injection  

if nsssces ~= 0  
    m = size(sssces_con,1);
    
    for i = 1:1:m
        if sssces_id(i,2) == 1
            fb = sssces_con(i,2); tb = sssces_con(i,9); 
            
            r = sssces_r(i,1); gama = sssces_g(i,1); bs= sssces_bs(i,1);
            theta_km = theta(fb,1)-theta(tb,1); vk = volt(fb,1); vm = volt(tb,1);
            x = theta_km+gama;
            x1 = r*vk*vm*real(Y(fb,tb)); x2 = r*vk*vm*imag(Y(fb,tb));
            x3 = 2*r*vk*(real(Y(fb,tb))*cos(gama)-imag(Y(fb,tb))*sin(gama));
            x4 = 2*r*vk*(real(Y(fb,tb))*sin(gama)+imag(Y(fb,tb))*cos(gama));
            
            J11(fb,fb)= J11(fb,fb) + 0.0;
            J11(fb,tb)= J11(fb,tb) + 0.0;  
            J11(tb,fb)= J11(tb,fb) + x1*sin(x)+x2*cos(x);  
            J11(tb,tb)= J11(tb,tb) - x1*sin(x)-x2*cos(x);  
            
            J12(fb,fb)= J12(fb,fb) + x3; 
            J12(fb,tb)= J12(fb,tb) - (x1*cos(x)+x2*sin(x))/vm; 
            J12(tb,fb)= J12(tb,fb) - (x1*cos(x)-x2*sin(x))/vk; 
            J12(tb,tb)= J12(tb,tb) - (x1*cos(x)-x2*sin(x))/vm; 
            
            J21(fb,fb)= J21(fb,fb) + 0.0;
            J21(fb,tb)= J21(fb,tb) + 0.0;
            J21(tb,fb)= J21(tb,fb) + x1*cos(x)-x2*sin(x); 
            J21(tb,tb)= J21(tb,tb) - x1*cos(x)+x2*sin(x); 
            
            J22(fb,fb)= J22(fb,fb) - x4; 
            J22(fb,tb)= J22(fb,tb) + 0.0;
            J22(tb,fb)= J22(tb,fb) + (x1*sin(x)+x2*cos(x))/vk ; 
            J22(tb,tb)= J22(tb,tb) + (x1*sin(x)+x2*cos(x))/vm ;          
        end;
    end;
    
else
end

%                   Jacobian relating sssces Power Injection  
% ************************* ENDS *************************************

% ************************* STARTS ***********************************
%                    STATCOM Power Injection  

if nstatcom ~= 0  
    m = size(statcom_con,1);
    for i = 1:1:m
        if statcom_id(i,2) == 1
            fb = statcom_con(i,2);       
            vk = volt(fb,1); 
            comp_stat = statcom_vstat(i,1);
            x1=-(2*vk-comp_stat)*statcom_bs(i,1);
            J22(fb,fb) = J22(fb,fb) + x1;  % Qk                   
        end;
    end;
else
end;
%                    STATCOM Power Injection  
% ************************* ENDS *************************************




return;




      
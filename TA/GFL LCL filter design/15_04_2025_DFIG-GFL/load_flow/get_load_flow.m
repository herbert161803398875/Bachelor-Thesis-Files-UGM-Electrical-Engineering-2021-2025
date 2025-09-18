% program for generating various random operating conditions

clear all

load C:/Work/Simulation/wind_speed_data/synch_rand_var
load C:/Work/Simulation/wind_speed_data/wind_speed_output
load C:/Work/Simulation/wind_speed_data/sixteen_mac_data_01 'bus' 'line'

BUS = bus;


global lf_conv_stat
lf_conv_stat = 0;   % load flow convergance status 0-converged, 1-not
                % status changes at loadflow_facts_mp.m
                % used in this file and paidlmi_mp.m

                
                case_num = 1;
                
for trial_num = 1:2000
    bus(1:5,4) = wind_speed_output(:,trial_num);
    bus(6:16,4) = (1 + 0.1333*Vrand(6:16,trial_num)).*BUS(6:16,4);
    bus(17:end,6) = (1 + 0.1333*Vrand(17:end,trial_num)).*BUS(17:end,6);
    bus(17:end,7) = (1 + 0.1333*Vrand(17:end,trial_num)).*BUS(17:end,7);

    tol = 1e-12;iter_max = 50; vmin = 0.5; vmax = 1.5; acc = 1.0;
    display='y';flag = 2;
    tol = 1e-3;
%     svolt = bus(:,2); stheta = bus(:,3)*deg_rad;
    [bus_sol,line_sol,line_flow, lf_conv_stat] = ...
            loadflow_facts_mp(bus,line,tol,iter_max,acc,'n',2);
    if lf_conv_stat == 0
        
        fname=sprintf('C:/Work/Simulation/Cases/case_%d',case_num);
        save (fname,'bus', 'line', 'bus_sol', 'line_sol', 'line_flow')
        case_num = case_num + 1
    end   
end
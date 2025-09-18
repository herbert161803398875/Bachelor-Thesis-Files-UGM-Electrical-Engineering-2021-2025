function  [Y] =  find_Ybus(bus_sol,line_sol)
    [Y,nSW,nPV,nPQ,SB] = ybus(bus_sol,line_sol);
    PL = bus_sol(:,6);
    QL = bus_sol(:,7);
    V = bus_sol(:,2);
    YPL = PL./V.^2;
    YQL = QL./V.^2;
    Y = Y + diag(YPL-1i*YQL);  
    Y = full(Y);
end

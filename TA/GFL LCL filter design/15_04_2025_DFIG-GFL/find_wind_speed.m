function Vw = find_wind_speed(x,R,Cpmax,Pt)
    Vw=Cpmax*0.5.*1.225.*pi.*R.^2*x.^3-Pt;
return
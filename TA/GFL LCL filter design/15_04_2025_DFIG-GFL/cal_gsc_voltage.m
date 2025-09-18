function F = cal_gsc_voltage(x, Pgsc,Qgsc,Igsc,Vdfig,Xtg,w0,ws)
%x(1)=vd_gsc
%x(2)=vq_gsc
id_gsc=real(Igsc);
iq_gsc=imag(Igsc);
Vds=real(Vdfig);
Vqs=imag(Vdfig);
% F = [x(1)*id_gsc+x(2)*iq_gsc-Pgsc;
%     x(2)*id_gsc-x(1)*iq_gsc-Qgsc
% %     x(1)-Vds+ws*w0*Xtg*iq_gsc;
% %     x(2)-Vqs-ws*w0*Xtg*id_gsc;
%     ];

F=[(x(2)-Vqs)*x(1)/Xtg+(Vds-x(1))*x(2)/Xtg-Pgsc;
    (x(2)-Vqs)*x(2)/Xtg+(x(1)-Vds)*x(1)/Xtg-Qgsc;];

end  
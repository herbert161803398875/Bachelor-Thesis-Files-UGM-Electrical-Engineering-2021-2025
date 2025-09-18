function F = init_gsc(x,Rg,Xg,vds,vqs,Pg,Qg)
%x(1)=vqg
%x(2)=vdg
%x(3)=iqg
%x(4)=idg
%% Define algebraic variables
vdc=x(1);
vqc=x(2);
idc=x(3);
iqc=x(4);

%% Define the function
F=[ vds-vdc-Rg*idc+Xg*iqc;
    vqs-vqc-Rg*iqc-Xg*idc;
    Pg-(vqs*iqc+vds*idc);
    Qg-(vqs*idc-vds*iqc);
    ];
end  


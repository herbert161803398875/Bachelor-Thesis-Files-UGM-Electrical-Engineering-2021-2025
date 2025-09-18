clear;
clc;

% Matriks admitansi (Y)
y = [20 - 52j, -10 + 20j, -10 + 30j;
     -10 + 20j, 26 - 53j, -16 + 32j;
     -10 + 30j, -16 + 32j, 28 - 63j];

% Invers dari Y (Impedance Matrix Z)
z = inv(y);

% Arus injeksi (I)
I = [1.38 - 2.72j; 
     0.69 - 1.36j; 
     0];

% Tegangan pada setiap bus
v = z * I;
disp('Tegangan pada setiap bus:')
disp(v)

% Besar tegangan (Magnitudo)
Vm = abs(v);
disp('Magnitudo Tegangan (pu):')
disp(Vm)

% Sudut fase tegangan dalam derajat
phase = angle(v) * (180/pi);
disp('Sudut Fase Tegangan (derajat):')
disp(phase)

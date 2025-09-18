%************************ BUS DATA STARTS ********************************
% bus data format
% bus: number, voltage(pu), angle(degree), p_gen(pu), q_gen(pu),
%      p_load(pu), q_load(pu),G-shunt (p.u), B shunt (p.u); bus_type
%      bus_type - 1, swing bus
%               - 2, generator bus (PV bus)
%               - 3, load bus (PQ bus)
% ---------------------------------------------------------------------

% bus=[...
%     1, 1,  0,  ngen*Sdfig*Pdfig/Mvabase,   0,  0,   0   ,    0.0       ,     0.1     ,  3;
%     2, 1,  0,           0.00           ,   0,  0,   0   ,      0       ,     0       ,  3;
%     3, 1,  0,           0              ,   0,  0,  0.0  ,  real(Ypu)   ,  imag(Ypu)  ,  1;
%     4, 1,  0,           0.2            ,   0,  0,   0   ,      0       ,    0        ,  3;
%     5, 1,  0,           0.0            ,   0,  0,   0   ,  real(Ypu)   ,  imag(Ypu)  ,  3];

% Before Load Step
bus=[...
    1, 1.02 ,  0,  ngen*Sdfig*Pdfig/Mvabase,   0,  0    ,   0   ,    0.0       ,  0.1       ,  2;
    2, 1    ,  0,           0.00           ,   0,  0    ,   0   ,      0       ,    0       ,  3;
    3, 1    ,  0,           0              ,   0,  0.8  ,  0.1  ,  real(Ypu3)  , imag(Ypu3) ,  3;
    4, 1.02 ,  0,           0.2            ,   0,  0    ,   0   ,      0       ,    0       ,  1;
    5, 1    ,  0,           0.0            ,   0,  0    ,   0   ,  real(Ypu)   , imag(Ypu)  ,  3;
    6, 1    ,  0,           0.0            , 0.0,  1    ,  0.2  ,  real(Ypu6)  , imag(Ypu6) ,  3];

% Load Step
bus2=[...
    1, 1.02 ,  0,  ngen*Sdfig*Pdfig/Mvabase,   0,  0    ,   0   ,    0.0       ,  0.1       ,  2;
    2, 1    ,  0,           0.00           ,   0,  0    ,   0   ,      0       ,    0       ,  3;
    3, 1    ,  0,           0              ,   0,  1.2  ,  0.3  ,  real(Ypu3)  , imag(Ypu3) ,  3;
    4, 1.02 ,  0,           0.2            ,   0,  0    ,   0   ,      0       ,    0       ,  1;
    5, 1    ,  0,           0.0            ,   0,  0    ,   0   ,  real(Ypu)   , imag(Ypu)  ,  3;
    6, 1    ,  0,           0.0            , 0.0,  1    ,  0.2  ,  real(Ypu6)  , imag(Ypu6) ,  3];

%************************** BUS DATA ENDS ********************************

%************************ LINE DATA STARTS *******************************
% line data format
% line: from bus, to bus, resistance(pu), reactance(pu),
%       line charging(pu), tap ratio

line=[...
    1   ,   2   ,   0.05    ,       0.5     , 0;
    2   ,   3   ,    0      , -0.5*Com_level, 0;
    3   ,   5   ,    0      ,     L2_pu     , 0;
    4   ,   5   ,  Rc_pu    ,     Lc_pu     , 0;
    3   ,   6   ,    0      ,     L2_pu     , 0];

% line=[...
%     1   ,   2   ,   0.05    ,       0.5     , 0;
%     2   ,   3   ,    0      , -0.5*Com_level, 0;
%     3   ,   5   ,    0      ,     L2_pu     , 0;
%     4   ,   5   ,  Rc_pu    ,     Lc_pu     , 0];



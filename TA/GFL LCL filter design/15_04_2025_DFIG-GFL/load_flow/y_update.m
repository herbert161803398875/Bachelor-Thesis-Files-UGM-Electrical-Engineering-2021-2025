function y_update(block)
% Level-2 M file S-Function for times two demo.
%   Copyright 1990-2004 The MathWorks, Inc.
%   $Revision: 1.1.6.1 $ 

  setup(block);
  
%endfunction

function setup(block)
  
  %% Register number of input and output ports
  block.NumInputPorts  = 4;
  block.NumOutputPorts = 1;

  %% Setup functional port properties to dynamically
  %% inherited.
  block.SetPreCompInpPortInfoToDynamic;
  block.SetPreCompOutPortInfoToDynamic;

  block.InputPort(2).DatatypeID  = 0;  % double
  block.InputPort(2).Complexity  = 'Real';
  block.InputPort(2).Dimensions  = 1;    

  block.InputPort(3).DatatypeID  = 0;  % double
  block.InputPort(3).Complexity  = 'complex';
  block.InputPort(3).Dimensions  = 1;    

  block.InputPort(4).DatatypeID  = 0;  % double
  block.InputPort(4).Complexity  = 'Real';
  block.InputPort(4).Dimensions  = 1;    

  
  block.InputPort(1).DirectFeedthrough = true;
  
  %% Set block sample time to inherited
  block.SampleTimes = [-1 0];
  
  %% Run accelerator on TLC
  block.SetAccelRunOnTLC(true);
  
  %% Register methods
  block.RegBlockMethod('Outputs',                 @Output);  
  
%endfunction

function Output(block)

%   block.OutputPort(1).Data = 10*block.InputPort(1).Data;
 Ytemp = block.InputPort(1).Data;
 y_svc = block.InputPort(2).Data;
 y_tcsc = block.InputPort(3).Data;
 pi_tcpar = block.InputPort(4).Data;
 
%  update for svc
 Ytemp(18,18) = Ytemp(18,18) + i*y_svc;
 
%  update for tcsc
 
 Ytemp(18,18) = Ytemp(18,18) +  y_tcsc;
 Ytemp(50,18) = Ytemp(50,18) -  y_tcsc;
 Ytemp(18,50) = Ytemp(18,50) -  y_tcsc;
 Ytemp(50,50) = Ytemp(50,50) +  y_tcsc;
 
%  update for cpc
 Ytemp(17,13) = Ytemp(17,13) * exp(j*pi_tcpar);
 Ytemp(13,17) = Ytemp(13,17) * exp(-j*pi_tcpar);
 
 block.OutputPort(1).Data = inv(Ytemp);
  
%endfunction


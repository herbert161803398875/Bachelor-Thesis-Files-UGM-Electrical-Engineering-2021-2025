Tsim=2;
Tfault=1;
%% run simulation dq model
out_dq=sim("DFIG_dq");
out_abc=sim("DFIG_abc");

hold on
plot(out_dq.Ps_dq.time,out_dq.Ps_dq.signals.values,'r','LineWidth',2)
plot(out_abc.Ps_abc.time,out_abc.Ps_abc.signals.values,'--b','LineWidth',2)
legend('dq','abc')
hold off
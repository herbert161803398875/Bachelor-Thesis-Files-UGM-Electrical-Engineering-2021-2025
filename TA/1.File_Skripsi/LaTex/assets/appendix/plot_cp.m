figure(1)
plot(NACA0012(:,1), NACA0012(:,2));
title('NACA 0012');
figure(1)
plot(NACA4412(:,1), NACA4412(:,2));
title('NACA 4412');
figure(1)
plot(NRELS833(:,1), NRELS833(:,2));
title('NREL S833');
figure(1)
plot(S1210(:,1), S1210(:,2));
title("S1210");
figure(1)
plot(SD7062(:,1), SD7062(:,2));
title("SD7062");
figure(1)
plot(SG6041(:,1), SG6041(:,2));
title("SG6041");
figure(1)
plot(SG6043(:,1), SG6043(:,2));
title("SG6043");
ylabel('Cp', 'FontWeight','bold');
xlabel('Tip Speed Ratio (\lambda)', 'FontWeight','bold');
grid on
data = load('S833.txt'); 
[i,j] = size(data); 
m = 1:i; 
data_x = data(m,1);
data_y = data(m,2);

plot(data_x, data_y);
ylabel('Y', 'FontWeight','bold');
xlabel('X', 'FontWeight','bold');
title('S833');
axis equal;
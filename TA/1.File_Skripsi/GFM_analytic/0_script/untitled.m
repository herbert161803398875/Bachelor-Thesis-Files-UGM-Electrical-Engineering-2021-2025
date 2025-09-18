function run_pf_with_matpower(max_iter)
    % System parameters
    Rc_pu = 0.025;  % Line resistance (pu)
    Lc_pu = 0.025;  % Line reactance (pu)
    Lg_pu = 0.05;   % Grid reactance (pu)
    Rf_pu = 0.01;   % Filter resistance (pu)
    Cf_pu = 0.1;    % Filter capacitance (pu)
    fn = 50;        % Frequency (Hz)
    Zb = 1;         % Base impedance (pu)

    % Admittance calculations
    Zr = Rf_pu;
    Zc = 1i * (1 / (2 * pi * fn * Cf_pu));
    Zcf = Zr - Zc;
    Ycf = 1 / Zcf;  % Admittance of RC filter
    Ypu = Ycf * Zb; % Shunt admittance (Gshunt + jBshunt p.u.)

    %************************ BUS DATA STARTS *********************************
    % bus data format
    % bus: number, voltage(pu), angle(degree), p_gen(pu), q_gen(pu), p_load(pu), q_load(pu),
    % G-shunt/Shunt Conductance (pu), B shunt/Shunt Susceptance  (p.u); bus_type
    %      bus_type - 1, swing bus
    %               - 2, generator bus (PV bus)
    %               - 3, load bus (PQ bus)
    % ---------------------------------------------------------------------
    bus = [...
        1   1.0    0.00   0.5    0.00    0.00   0.00    0.00      0.00       2;  % Type 2 (PV)(Inverter Bus)
        2   1.0    0.00   0.0    0.00    0.00   0.00    real(Ypu) imag(Ypu)  3;  % PCC Bus
        3   1.0    0.00   0.0    0.00    0.00   0.00    0.00      0.00       1]; % Slack(SMIB Grid) Bus
    %************************ BUS DATA ENDS *********************************

    %************************ LINE DATA STARTS *******************************
    % line data format
    % from_bus, to_bus, resistance (pu), reactance (pu), charging (pu), tap ratio, phase shift
    % ---------------------------------------------------------------------
    line = [...
        1   2   Rc_pu   Lc_pu   0    1     0;  % Line 1-2
        2   3   0       Lg_pu   0    1     0]; % Line 2-3
    %************************ LINE DATA ENDS *******************************

    %************************ POWER FLOW SETTINGS ***************************
    mpopt = mpoption; % Get default MATPOWER options
    mpopt.pf.alg = 'NR'; % Use Newton-Raphson method
    mpopt.pf.nr.max_it = max_iter; % Set maximum number of iterations
    mpopt.verbose = 2; % Display detailed output

    % Run power flow
    results = runpf(bus, line, mpopt);

    % Display results
    printpf(results);

    %************************ DEBUGGING AND INTERMEDIATE RESULTS ************
    fprintf('\nDebugging Information:\n');
    fprintf('Shunt Admittance (Ypu) = %.4f + j%.4f p.u.\n', real(Ypu), imag(Ypu));
    fprintf('Ybus Matrix:\n');
    Ybus = makeYbus(bus, line); % Compute Ybus matrix
    disp(Ybus);

    % Extract bus voltages and angles
    V = results.bus(:, 8); % Voltage magnitude (p.u.)
    theta = results.bus(:, 9); % Voltage angle (degrees)

    fprintf('\nBus Voltages and Angles:\n');
    for i = 1:size(bus, 1)
        fprintf('Bus %d: V = %.4f p.u., theta = %.4f degrees\n', bus(i, 1), V(i), theta(i));
    end

    % Extract line flows
    fprintf('\nLine Flows:\n');
    for i = 1:size(line, 1)
        fprintf('Line %d-%d: P = %.4f p.u., Q = %.4f p.u.\n', ...
                line(i, 1), line(i, 2), results.branch(i, 14), results.branch(i, 15));
    end
end
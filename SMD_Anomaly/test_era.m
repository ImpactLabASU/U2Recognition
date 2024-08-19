clear all
clc
    % Define a known state-space system
    A_true = [0.9 0.1; -0.1 0.9];
    B_true = [1; 0];
    C_true = [1 0];
    D_true = 0;

    % Define the system using the ss function
    sys_true = ss(A_true, B_true, C_true, D_true, 1); % Sample time = 1 second

    % Generate input data
    N = 100; % Number of samples
    u = randn(N, 1); % Input: white noise

    % Simulate the system to get output data
    y = lsim(sys_true, u, (0:N-1)');

    % Create data matrices
    U = u';
    Y = y';

    % Define parameters
    s = 10;  % Number of block rows
    m = 1;   % Number of inputs
    n = 1;   % Number of outputs

    % Perform system identification using ERA
    [A, B, C, D] = era_custom(Y, U, s, m, n);

    % Display the identified system matrices
    disp('Identified A =');
    disp(A);
    disp('Identified B =');
    disp(B);
    disp('Identified C =');
    disp(C);
    disp('Identified D =');
    disp(D);

    % Compare the identified matrices with the true matrices
    disp('True A =');
    disp(A_true);
    disp('True B =');
    disp(B_true);
    disp('True C =');
    disp(C_true);
    disp('True D =');
    disp(D_true);

    % Optionally, create state-space systems for comparison
    sys_identified = ss(A, B, C, D, 1); % Identified system
    sys_true = ss(A_true, B_true, C_true, D_true, 1); % True system

    % Simulate the identified system with the same input
    y_identified = lsim(sys_identified, u, (0:N-1)');

    % Plot the true output vs identified output
    figure;
    plot(0:N-1, y, 'b', 'DisplayName', 'True Output');
    hold on;
    plot(0:N-1, y_identified, 'r--', 'DisplayName', 'Identified Output');
    xlabel('Time (s)');
    ylabel('Output');
    legend;
    title('True Output vs Identified Output');
    grid on;

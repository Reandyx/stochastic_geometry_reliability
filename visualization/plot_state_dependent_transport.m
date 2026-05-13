function plot_state_dependent_transport()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('PLOT STATE-DEPENDENT TRANSPORT\n');
fprintf('=====================================\n');

S = load( ...
'results/blockH/state_dependent_transport.mat');

R = S.result;

gamma = R.gamma;

T = R.T;

Psi = R.Psi;

PiC = R.PiC;

N = length(Psi);

% =====================================
% FIGURE 1
% =====================================

figure;

plot(Psi,'LineWidth',2);

hold on;

plot(gamma,'LineWidth',2);

plot(T,'LineWidth',2);

plot(PiC,'LineWidth',2);

xlabel('Evolution step');

ylabel('Descriptor intensity');

title('State-Dependent Descriptor Dynamics');

legend('\Psi','\gamma','T','\Pi_C');

grid on;

% =====================================
% FIGURE 2
% =====================================

figure;

scatter3( ...
    T, ...
    gamma, ...
    Psi, ...
    30, ...
    PiC, ...
    'filled');

xlabel('T');

ylabel('\gamma');

zlabel('\Psi');

title('State-Dependent Transport Cloud');

grid on;
colorbar;

view(45,30);

% =====================================
% FIGURE 3
% =====================================

figure;

scatter3( ...
    PiC, ...
    Psi, ...
    gamma, ...
    25, ...
    Psi, ...
    'filled');

xlabel('\Pi_C');

ylabel('\Psi');

zlabel('\gamma');

title('Instability-Dependent Transport');

grid on;
colorbar;

view(45,30);

fprintf('\n');
fprintf('Plots complete.\n');

end
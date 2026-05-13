function plot_hysteretic_transport()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('PLOT HYSTERETIC TRANSPORT\n');
fprintf('=====================================\n');

S = load( ...
'results/blockH/hysteretic_transport.mat');

R = S.result;

gamma = R.gamma;

T = R.T;

Psi = R.Psi;

PiC = R.PiC;

Hmem = R.Hmem;

% =====================================
% FIGURE 1
% MEMORY EVOLUTION
% =====================================

figure;

plot(Hmem,'LineWidth',2);

xlabel('Evolution step');

ylabel('Memory intensity');

title('Accumulated Instability Memory');

grid on;

% =====================================
% FIGURE 2
% HYSTERETIC DYNAMICS
% =====================================

figure;

plot(Psi,'LineWidth',2);

hold on;

plot(Hmem,'LineWidth',2);

plot(PiC,'LineWidth',2);

xlabel('Evolution step');

ylabel('Descriptor intensity');

title('Hysteretic Descriptor Dynamics');

legend('\Psi','H_{mem}','\Pi_C');

grid on;

% =====================================
% FIGURE 3
% MEMORY TRANSPORT CLOUD
% =====================================

figure;

scatter3( ...
    Hmem, ...
    Psi, ...
    PiC, ...
    30, ...
    gamma, ...
    'filled');

xlabel('H_{mem}');

ylabel('\Psi');

zlabel('\Pi_C');

title('Memory-Dependent Transport');

grid on;
colorbar;

view(45,30);

% =====================================
% FIGURE 4
% HYSTERETIC COLLAPSE ORGANIZATION
% =====================================

figure;

scatter3( ...
    T, ...
    gamma, ...
    Hmem, ...
    30, ...
    Psi, ...
    'filled');

xlabel('T');

ylabel('\gamma');

zlabel('H_{mem}');

title('Hysteretic Collapse Organization');

grid on;
colorbar;

view(45,30);

fprintf('\n');
fprintf('Plots complete.\n');

end
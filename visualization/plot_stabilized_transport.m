function plot_stabilized_transport()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('PLOT STABILIZED TRANSPORT\n');
fprintf('=====================================\n');

% =====================================
% LOAD
% =====================================

S = load( ...
'results/blockH/stabilized_transport.mat');

R = S.result;

X = R.X;

beta = R.beta;

collapse = R.collapse_metric;

events = R.collapse_events;

% =====================================
% VARIABLES
% =====================================

gamma = X(:,1);

T = X(:,2);

Psi = X(:,4);

PiC = X(:,5);

% =====================================
% FIGURE 1
% STABILIZED COLLAPSE DYNAMICS
% =====================================

figure;

plot(collapse,'LineWidth',2);

hold on;

yline(0.9,'r--','LineWidth',2);

xlabel('Evolution step');

ylabel('Collapse metric');

title('Stabilized Collapse Dynamics');

grid on;

% =====================================
% FIGURE 2
% INTERMITTENT EVENTS
% =====================================

figure;

stairs(events,'LineWidth',2);

xlabel('Evolution step');

ylabel('Collapse event');

title('Intermittent Collapse Events');

grid on;

% =====================================
% FIGURE 3
% STABILIZED TRANSPORT CLOUD
% =====================================

figure;

scatter3( ...
gamma, ...
T, ...
Psi, ...
45, ...
collapse, ...
'filled');

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Stabilized Stochastic Transport');

view(45,30);

grid on;

colorbar;

% =====================================
% FIGURE 4
% RECOVERY-COLLAPSE ORGANIZATION
% =====================================

figure;

scatter3( ...
Psi, ...
PiC, ...
collapse, ...
45, ...
beta, ...
'filled');

xlabel('\Psi');

ylabel('\Pi_C');

zlabel('Collapse metric');

title('Recovery-Collapse Organization');

view(45,30);

grid on;

colorbar;

% =====================================
% FIGURE 5
% TRANSPORT TRAJECTORY
% =====================================

figure;

plot3( ...
gamma, ...
T, ...
Psi, ...
'LineWidth',2);

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Stabilized Transport Trajectory');

view(45,30);

grid on;

fprintf('\nPlots complete.\n');

end
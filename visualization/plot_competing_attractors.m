function plot_competing_attractors()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('PLOT COMPETING ATTRACTORS\n');
fprintf('=====================================\n');

% =====================================
% LOAD
% =====================================

S = load( ...
'results/blockH/competing_attractors.mat');

R = S.result;

X = R.X;

collapse = R.collapse_metric;

regime = R.regime_id;

A_stable = R.A_stable;

A_collapse = R.A_collapse;

% =====================================
% VARIABLES
% =====================================

gamma = X(:,1);

T = X(:,2);

Psi = X(:,4);

PiC = X(:,5);

% =====================================
% FIGURE 1
% COLLAPSE ORGANIZATION
% =====================================

figure;

plot(collapse,'LineWidth',2);

hold on;

yline(0.8,'k--','LineWidth',2);

yline(1.6,'r--','LineWidth',2);

xlabel('Evolution step');

ylabel('Collapse metric');

title('Competing Collapse Dynamics');

grid on;

% =====================================
% FIGURE 2
% REGIME SWITCHING
% =====================================

figure;

stairs(regime,'LineWidth',2);

xlabel('Evolution step');

ylabel('Regime');

title('Stochastic Regime Switching');

ylim([0.5 3.5]);

grid on;

% =====================================
% FIGURE 3
% ATTRACTOR ORGANIZATION
% =====================================

figure;

scatter3( ...
gamma, ...
T, ...
Psi, ...
35, ...
regime, ...
'filled');

hold on;

scatter3( ...
A_stable(1), ...
A_stable(2), ...
A_stable(4), ...
500, ...
'g', ...
'filled');

scatter3( ...
A_collapse(1), ...
A_collapse(2), ...
A_collapse(4), ...
500, ...
'r', ...
'filled');

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Competing Attractor Organization');

view(45,30);

grid on;

colorbar;

% =====================================
% FIGURE 4
% TRANSPORT CLOUD
% =====================================

figure;

scatter3( ...
Psi, ...
PiC, ...
collapse, ...
35, ...
collapse, ...
'filled');

xlabel('\Psi');

ylabel('\Pi_C');

zlabel('Collapse metric');

title('Recovery-Collapse Transport');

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
'LineWidth',1.5);

hold on;

scatter3( ...
A_stable(1), ...
A_stable(2), ...
A_stable(4), ...
500, ...
'g', ...
'filled');

scatter3( ...
A_collapse(1), ...
A_collapse(2), ...
A_collapse(4), ...
500, ...
'r', ...
'filled');

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Competing Transport Trajectory');

view(45,30);

grid on;

fprintf('\nPlots complete.\n');

end
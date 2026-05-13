function plot_rare_event_transport()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('PLOT RARE-EVENT TRANSPORT\n');
fprintf('=====================================\n');

% =====================================
% LOAD
% =====================================

S = load( ...
'results/blockH/rare_event_transport.mat');

R = S.result;

X = R.X;

beta = R.beta;

collapse = R.collapse_metric;

% =====================================
% VARIABLES
% =====================================

gamma = X(:,1);

T = X(:,2);

Psi = X(:,4);

PiC = X(:,5);

% =====================================
% FIGURE 1
% RARE-EVENT ESCALATION
% =====================================

figure;

plot(beta,'LineWidth',3);

xlabel('Evolution step');

ylabel('\beta');

title('Rare-Event Escalation');

grid on;

% =====================================
% FIGURE 2
% COLLAPSE EVOLUTION
% =====================================

figure;

plot(collapse,'LineWidth',3);

hold on;

yline(1.0,'r--','LineWidth',2);

xlabel('Evolution step');

ylabel('Collapse metric');

title('Collapse Transition Dynamics');

grid on;

% =====================================
% FIGURE 3
% RARE-EVENT TRANSPORT CLOUD
% =====================================

figure;

scatter3( ...
gamma, ...
T, ...
Psi, ...
45, ...
beta, ...
'filled');

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Rare-Event Driven Transport');

view(45,30);

grid on;

colorbar;

% =====================================
% FIGURE 4
% COLLAPSE TRANSPORT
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

title('Rare-Event Collapse Organization');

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

title('Rare-Event Transport Trajectory');

grid on;

view(45,30);

fprintf('\nPlots complete.\n');

end
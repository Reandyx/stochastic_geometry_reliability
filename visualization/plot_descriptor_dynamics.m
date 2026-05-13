function plot_descriptor_dynamics()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('PLOT DESCRIPTOR DYNAMICS\n');
fprintf('=====================================\n');

% =====================================
% LOAD
% =====================================

S = load( ...
'results/blockH/descriptor_dynamics.mat');

R = S.result;

X = R.X;

% =====================================
% VARIABLES
% =====================================

gamma = X(:,1);

T = X(:,2);

Sspec = X(:,3);

Psi = X(:,4);

PiC = X(:,5);

% =====================================
% FIGURE 1
% =====================================

figure;

plot(gamma,'LineWidth',2);

hold on;

plot(T,'LineWidth',2);

plot(Sspec,'LineWidth',2);

plot(Psi,'LineWidth',2);

plot(PiC,'LineWidth',2);

xlabel('Evolution step');

ylabel('Descriptor intensity');

title('Descriptor Evolution');

legend( ...
'\gamma', ...
'T', ...
'S', ...
'\Psi', ...
'\Pi_C');

grid on;

% =====================================
% FIGURE 2
% =====================================

figure;

plot3( ...
gamma, ...
T, ...
Psi, ...
'LineWidth',3);

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Descriptor Trajectory');

grid on;

view(45,30);

% =====================================
% FIGURE 3
% =====================================

figure;

scatter3( ...
gamma, ...
T, ...
PiC, ...
120, ...
Psi, ...
'filled');

xlabel('\gamma');

ylabel('T');

zlabel('\Pi_C');

title('Collapse Transport');

grid on;

view(45,30);

colorbar;

fprintf('\nPlots complete.\n');

end
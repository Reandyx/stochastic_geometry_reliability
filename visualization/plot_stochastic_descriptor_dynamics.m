function plot_stochastic_descriptor_dynamics()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('PLOT STOCHASTIC DYNAMICS\n');
fprintf('=====================================\n');

% =====================================
% LOAD
% =====================================

S = load( ...
'results/blockH/stochastic_descriptor_dynamics.mat');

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
% STOCHASTIC EVOLUTION
% =====================================

figure;

plot(gamma,'LineWidth',1.5);

hold on;

plot(T,'LineWidth',1.5);

plot(Psi,'LineWidth',2);

plot(PiC,'LineWidth',2);

xlabel('Evolution step');

ylabel('Descriptor intensity');

title('Stochastic Descriptor Evolution');

legend( ...
'\gamma', ...
'T', ...
'\Psi', ...
'\Pi_C');

grid on;

% =====================================
% FIGURE 2
% STOCHASTIC CLOUD
% =====================================

figure;

scatter3( ...
gamma, ...
T, ...
Psi, ...
40, ...
PiC, ...
'filled');

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Stochastic Instability Cloud');

grid on;

view(45,30);

colorbar;

% =====================================
% FIGURE 3
% COLLAPSE TRANSPORT
% =====================================

figure;

scatter3( ...
Psi, ...
PiC, ...
gamma, ...
50, ...
T, ...
'filled');

xlabel('\Psi');

ylabel('\Pi_C');

zlabel('\gamma');

title('Collapse Transport Dynamics');

grid on;

view(45,30);

colorbar;

% =====================================
% FIGURE 4
% OCCUPATION DENSITY
% =====================================

figure;

histogram(Psi,40);

xlabel('\Psi');

ylabel('Frequency');

title('Occupation Density of Instability');

grid on;

fprintf('\nPlots complete.\n');

end
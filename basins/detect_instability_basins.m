function basins = detect_instability_basins()
% DETECT_INSTABILITY_BASINS
%
% BLOCK H — H3
%
% Detects metastable descriptor-space
% basins from stochastic occupation clouds.

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK H — INSTABILITY BASINS\n');
fprintf('=====================================\n');

% =====================================
% LOAD STOCHASTIC DATA
% =====================================

S = load( ...
'results/blockH/stochastic_descriptor_dynamics.mat');

R = S.result;

X = R.X;

% =====================================
% EXTRACT VARIABLES
% =====================================

gamma = X(:,1);

T = X(:,2);

Sspec = X(:,3);

Psi = X(:,4);

PiC = X(:,5);

% =====================================
% BUILD FEATURE MATRIX
% =====================================

F = [ ...
    gamma ...
    T ...
    Psi ...
    PiC ];

% =====================================
% KMEANS BASIN DETECTION
% =====================================

n_basins = 3;

[idx,C] = kmeans( ...
    F, ...
    n_basins, ...
    'Replicates',10);

% =====================================
% BASIN TYPES
% =====================================

basin_type = strings(n_basins,1);

for i = 1:n_basins

    psi_mean = mean(Psi(idx==i));

    pic_mean = mean(PiC(idx==i));

    score = 0.6*psi_mean + 0.4*pic_mean;

    if score < 0.15

        basin_type(i) = "STABLE";

    elseif score < 0.30

        basin_type(i) = "PRECURSOR";

    else

        basin_type(i) = "COLLAPSE";

    end

end

% =====================================
% RESIDENCE FRACTIONS
% =====================================

residence = zeros(n_basins,1);

for i = 1:n_basins

    residence(i) = mean(idx==i);

end

% =====================================
% TRANSITION MATRIX
% =====================================

P = zeros(n_basins);

for k = 2:length(idx)

    i = idx(k-1);

    j = idx(k);

    P(i,j) = P(i,j) + 1;

end

% normalize rows
for i = 1:n_basins

    s = sum(P(i,:));

    if s > 0

        P(i,:) = P(i,:) / s;

    end

end

% =====================================
% STORE
% =====================================

basins = struct();

basins.idx = idx;

basins.centers = C;

basins.types = basin_type;

basins.residence = residence;

basins.transition_matrix = P;

% =====================================
% FIGURE 1
% BASIN CLOUD
% =====================================

figure;

scatter3( ...
gamma, ...
T, ...
Psi, ...
50, ...
idx, ...
'filled');

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Instability Basin Organization');

grid on;

view(45,30);

colorbar;

% =====================================
% FIGURE 2
% COLLAPSE ATTRACTOR
% =====================================

figure;

scatter3( ...
Psi, ...
PiC, ...
gamma, ...
50, ...
idx, ...
'filled');

xlabel('\Psi');

ylabel('\Pi_C');

zlabel('\gamma');

title('Collapse Basin Structure');

grid on;

view(45,30);

colorbar;

% =====================================
% FIGURE 3
% BASIN CENTERS
% =====================================

figure;

colors = linspace(0,1,n_basins)';

scatter3( ...
    C(:,1), ...
    C(:,2), ...
    C(:,3), ...
    500, ...
    colors, ...
    'filled');

hold on;

text( ...
    C(:,1), ...
    C(:,2), ...
    C(:,3), ...
    basin_type, ...
    'FontSize',12, ...
    'FontWeight','bold');

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Metastable Basin Centers');

grid on;

view(45,30);

colorbar;

% =====================================
% FIGURE 4
% TRANSITION MATRIX
% =====================================

figure;

imagesc(P);

colorbar;

xlabel('To basin');

ylabel('From basin');

title('Basin Transition Matrix');

axis square;

% =====================================
% PRINT SUMMARY
% =====================================

fprintf('\n');

for i = 1:n_basins

    fprintf('Basin %d\n', i);

    fprintf('Type       : %s\n', ...
        basin_type(i));

    fprintf('Residence  : %.4f\n', ...
        residence(i));

    fprintf('\n');

end

fprintf('Transition matrix:\n');

disp(P);

% =====================================
% SAVE
% =====================================

save( ...
'results/blockH/instability_basins.mat', ...
'basins');

fprintf('\n');
fprintf('INSTABILITY BASINS COMPLETE\n');

end
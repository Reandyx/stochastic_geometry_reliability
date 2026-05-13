function corridors = extract_transport_corridors()
% EXTRACT_TRANSPORT_CORRIDORS
%
% BLOCK H — H4
%
% Extracts stochastic transport
% corridors from descriptor evolution.

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK H — TRANSPORT CORRIDORS\n');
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

Psi = X(:,4);

PiC = X(:,5);

% =====================================
% TRANSPORT VELOCITIES
% =====================================

V = diff(X);

vx = V(:,1);

vy = V(:,2);

vz = V(:,4);

speed = sqrt(vx.^2 + vy.^2 + vz.^2);

% =====================================
% DENSITY FIELD
% =====================================

nbins = 40;

[xi,yi] = meshgrid( ...
linspace(min(gamma),max(gamma),nbins), ...
linspace(min(T),max(T),nbins));

density = zeros(size(xi));

for i = 1:length(gamma)

    d2 = ...
    (xi - gamma(i)).^2 + ...
    (yi - T(i)).^2;

    density = density + ...
        exp(-d2/0.002);

end

density = density / max(density(:));

% =====================================
% CORRIDOR EXTRACTION
% =====================================

threshold = 0.55;

corridor_mask = density > threshold;

% =====================================
% CORRIDOR RESIDENCE
% =====================================

residence = mean(corridor_mask(:));

% =====================================
% COLLAPSE TRANSPORT
% =====================================

collapse_drive = ...
0.6*Psi + 0.4*PiC;

% =====================================
% OUTPUT
% =====================================

corridors = struct();

corridors.density = density;

corridors.mask = corridor_mask;

corridors.residence = residence;

corridors.collapse_drive = collapse_drive;

% =====================================
% FIGURE 1
% DENSITY FIELD
% =====================================

figure;

surf( ...
xi, ...
yi, ...
density, ...
'EdgeColor','none');

xlabel('\gamma');

ylabel('T');

zlabel('Density');

title('Transport Density Field');

view(45,40);

colorbar;

% =====================================
% FIGURE 2
% CORRIDOR MASK
% =====================================

figure;

imagesc(corridor_mask);

axis square;

title('Transport Corridor Structure');

colorbar;

% =====================================
% FIGURE 3
% STOCHASTIC TRANSPORT CLOUD
% =====================================

figure;

scatter3( ...
gamma(1:end-1), ...
T(1:end-1), ...
Psi(1:end-1), ...
40, ...
speed, ...
'filled');

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Stochastic Transport Corridors');

view(45,30);

grid on;

colorbar;

% =====================================
% FIGURE 4
% COLLAPSE TRANSPORT FIELD
% =====================================

figure;

scatter3( ...
gamma, ...
T, ...
collapse_drive, ...
50, ...
collapse_drive, ...
'filled');

xlabel('\gamma');

ylabel('T');

zlabel('Collapse drive');

title('Collapse Transport Field');

view(45,30);

grid on;

colorbar;

% =====================================
% SUMMARY
% =====================================

fprintf('\n');

fprintf('Corridor residence: %.4f\n', ...
residence);

fprintf('\n');

fprintf('TRANSPORT CORRIDORS COMPLETE\n');

% =====================================
% SAVE
% =====================================

save( ...
'results/blockH/transport_corridors.mat', ...
'corridors');

end
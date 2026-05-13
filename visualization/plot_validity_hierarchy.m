function plot_validity_hierarchy()
% PLOT_VALIDITY_HIERARCHY
%
% Block C:
% Unified geometry-validity hierarchy figure
%
% Candidate:
% - thesis figure
% - conceptual framework figure
% - paper synthesis figure

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('PLOTTING VALIDITY HIERARCHY\n');
fprintf('=====================================\n');

figure;

axis off;

hold on;

% =====================================
% LEVEL POSITIONS
% =====================================

x = 0.5;

y_levels = [0.90 0.72 0.54 0.36 0.18];

% =====================================
% BOXES
% =====================================

labels = { ...
sprintf('Level 1: Local Curvature\nGovernance: Asymptotic Fidelity'), ...
sprintf('Level 2: Global Topology\nGovernance: Probability Completeness'), ...
sprintf('Level 3: Numerical Conditioning\nGovernance: Numerical Robustness'), ...
sprintf('Level 4: Rare-Event Scale\nGovernance: Computational Feasibility'), ...
sprintf('Level 5: Catastrophic Transitions\nGovernance: Validity Breakdown')};

for i = 1:5

    rectangle( ...
        'Position', ...
        [0.2 y_levels(i)-0.05 0.6 0.09], ...
        'Curvature', 0.02, ...
        'LineWidth', 2);

    text( ...
        x, ...
        y_levels(i), ...
        labels{i}, ...
        'HorizontalAlignment', 'center', ...
        'FontSize', 11, ...
        'FontWeight', 'bold');

end

% =====================================
% CONNECTING ARROWS
% =====================================

for i = 1:4

    annotation( ...
        'arrow', ...
        [0.5 0.5], ...
        [y_levels(i)-0.05 y_levels(i+1)+0.05], ...
        'LineWidth', 2);

end

% =====================================
% TITLE
% =====================================

title( ...
'Unified Geometry-Validity Hierarchy', ...
'FontSize', 14, ...
'FontWeight', 'bold');

fprintf('\n');
fprintf('Hierarchy figure complete.\n');

end
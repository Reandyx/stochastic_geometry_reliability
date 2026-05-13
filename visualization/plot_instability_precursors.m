function plot_instability_precursors()
% PLOT_INSTABILITY_PRECURSORS
%
% BLOCK E — E7
% Predictive transition indicators
%
% Studies:
% - instability precursors
% - conditioning escalation
% - topology acceleration
% - transition derivatives
% - catastrophic approach
%
% Produces:
% 1. Instability precursor evolution
% 2. Derivative escalation structure
% 3. Conditioning precursor maps
% 4. Topology acceleration analysis
% 5. Catastrophic approach indicators

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK E — INSTABILITY PRECURSORS\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATA
% =====================================

S = load( ...
    'results/blockE/trajectory_descriptors.mat');

descriptors = S.descriptors;

traj_colors = lines(length(descriptors));

% =====================================
% FIGURE 1
% INSTABILITY PRECURSOR EVOLUTION
% =====================================

figure;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    instability = ...
        D.gamma + ...
        D.topology + ...
        log10(1 + abs(D.condH));

    plot( ...
        D.lambda, ...
        instability, ...
        '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 6, ...
        'Color', traj_colors(i,:));

    % ---------------------------------
    % Catastrophic onset marker
    % ---------------------------------

    if D.catastrophic_onset

        idx = D.catastrophic_step;

        scatter( ...
            D.lambda(idx), ...
            instability(idx), ...
            150, ...
            'r', ...
            'filled');

    end

end

xlabel('\lambda');

ylabel('Instability precursor');

title('Instability Precursor Evolution');

grid on;

legend( ...
    'Curvature evolution', ...
    'Topology evolution', ...
    'Rare-event evolution', ...
    'Coupled evolution', ...
    'Catastrophic onset', ...
    'Location', 'best');

% =====================================
% FIGURE 2
% ERROR DERIVATIVE ESCALATION
% =====================================

figure;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    if length(D.form_error) < 2
        continue;
    end

    derror = diff(D.form_error);

    lambda_mid = D.lambda(2:end);

    plot( ...
        lambda_mid, ...
        derror, ...
        '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 6, ...
        'Color', traj_colors(i,:));

end

xlabel('\lambda');

ylabel('d(error)/d\lambda');

title('Dynamic Error Escalation Derivatives');

grid on;

legend( ...
    'Curvature evolution', ...
    'Topology evolution', ...
    'Rare-event evolution', ...
    'Coupled evolution', ...
    'Location', 'best');

% =====================================
% FIGURE 3
% CONDITIONING ESCALATION
% =====================================

figure;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    plot( ...
        D.lambda, ...
        D.condH, ...
        '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 6, ...
        'Color', traj_colors(i,:));

    % ---------------------------------
    % Catastrophic onset
    % ---------------------------------

    if D.catastrophic_onset

        idx = D.catastrophic_step;

        scatter( ...
            D.lambda(idx), ...
            D.condH(idx), ...
            150, ...
            'r', ...
            'filled');

    end

end

xlabel('\lambda');

ylabel('cond(H)');

title('Conditioning Escalation Precursors');

grid on;

legend( ...
    'Curvature evolution', ...
    'Topology evolution', ...
    'Rare-event evolution', ...
    'Coupled evolution', ...
    'Catastrophic onset', ...
    'Location', 'best');

% =====================================
% FIGURE 4
% TOPOLOGY ACCELERATION
% =====================================

figure;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    if length(D.topology) < 2
        continue;
    end

    dT = diff(D.topology);

    lambda_mid = D.lambda(2:end);

    plot( ...
        lambda_mid, ...
        dT, ...
        '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 6, ...
        'Color', traj_colors(i,:));

end

xlabel('\lambda');

ylabel('dT/d\lambda');

title('Topology Fragmentation Acceleration');

grid on;

legend( ...
    'Curvature evolution', ...
    'Topology evolution', ...
    'Rare-event evolution', ...
    'Coupled evolution', ...
    'Location', 'best');

% =====================================
% FIGURE 5
% PRECURSOR PHASE SPACE
% =====================================

figure;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    instability = ...
        D.gamma + ...
        D.topology + ...
        log10(1 + abs(D.condH));

    scatter( ...
        instability, ...
        D.form_error, ...
        80, ...
        D.lambda, ...
        'filled');

end

xlabel('Instability precursor');

ylabel('FORM relative error');

title('Precursor-to-Instability Phase Space');

cb = colorbar;

ylabel(cb, '\lambda');

grid on;

% =====================================
% FIGURE 6
% CATASTROPHIC APPROACH STRUCTURE
% =====================================

figure;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    if ~D.catastrophic_onset
        continue;
    end

    idx = D.catastrophic_step;

    idx_start = max(1, idx-5);

    local_lambda = ...
        D.lambda(idx_start:idx);

    local_error = ...
        D.form_error(idx_start:idx);

    plot( ...
        local_lambda, ...
        local_error, ...
        '-o', ...
        'LineWidth', 3, ...
        'MarkerSize', 8, ...
        'Color', traj_colors(i,:));

    scatter( ...
        D.lambda(idx), ...
        D.form_error(idx), ...
        200, ...
        'r', ...
        'filled');

end

xlabel('\lambda');

ylabel('FORM relative error');

title('Catastrophic Transition Approach');

grid on;

legend( ...
    'Curvature evolution', ...
    'Topology evolution', ...
    'Rare-event evolution', ...
    'Coupled evolution', ...
    'Catastrophic onset', ...
    'Location', 'best');

% =====================================
% FIGURE 7
% UNIFIED PRECURSOR FIELD
% =====================================

figure;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    precursor = ...
        0.5*D.gamma + ...
        0.5*D.topology + ...
        0.25*log10(1 + abs(D.condH));

    plot( ...
        D.lambda, ...
        precursor, ...
        '-o', ...
        'LineWidth', 2.5, ...
        'MarkerSize', 6, ...
        'Color', traj_colors(i,:));

end

xlabel('\lambda');

ylabel('Unified precursor score');

title('Unified Geometry Instability Precursors');

grid on;

legend( ...
    'Curvature evolution', ...
    'Topology evolution', ...
    'Rare-event evolution', ...
    'Coupled evolution', ...
    'Location', 'best');

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('INSTABILITY PRECURSOR ANALYSIS COMPLETE\n');
fprintf('=====================================\n');

fprintf('Generated figures:\n');

fprintf('  1 - Instability precursor evolution\n');

fprintf('  2 - Error derivative escalation\n');

fprintf('  3 - Conditioning escalation\n');

fprintf('  4 - Topology acceleration\n');

fprintf('  5 - Precursor-instability phase space\n');

fprintf('  6 - Catastrophic approach structure\n');

fprintf('  7 - Unified precursor field\n');

end
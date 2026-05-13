function plot_failure_manifold_topology()
% PLOT_FAILURE_MANIFOLD_TOPOLOGY
%
% Block B:
% Visualization of failure manifold topology
%
% Shows:
% - failure boundary g(U)=0
% - disconnected branches
% - probability geometry
% - FORM MPP
% - multipoint FORM structure

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('FAILURE MANIFOLD TOPOLOGY VISUALIZATION\n');
fprintf('=====================================\n');

% =====================================
% CONFIGURATION
% =====================================

c_values = [0.5 1.0 2.0 3.0];

target_pf = 0.15;

% =====================================
% OUTPUT DIRECTORY
% =====================================

if ~exist('results/final/manifold_figures', 'dir')
    mkdir('results/final/manifold_figures');
end

% =====================================
% LOOP OVER TOPOLOGY CASES
% =====================================

for k = 1:length(c_values)

    c = c_values(k);

    fprintf('\n');
    fprintf('Processing topology case c = %.2f\n', c);

    % =================================
    % BUILD PROBLEM
    % =================================

    b = calibrate_b_disconnected_c(c, target_pf);

    problem = get_problem_disconnected_c(b, c);

    % =================================
    % METHODS
    % =================================

    res_form  = run_form(problem);

    res_multi = run_multipoint_form(problem);

    % =================================
    % GRID IN U-SPACE
    % =================================

    u1 = linspace(-5, 5, 300);

    u2 = linspace(-5, 5, 300);

    [U1,U2] = meshgrid(u1,u2);

    G = zeros(size(U1));

    % =================================
    % EVALUATE LIMIT STATE
    % =================================

    for i = 1:size(U1,1)

        for j = 1:size(U1,2)

            U = [U1(i,j); U2(i,j)];

            g = evaluate_limit_state_u(problem,U);

            G(i,j) = g(1);

        end

    end

    % =================================
    % STANDARD NORMAL DENSITY
    % =================================

    PDF = exp(-0.5*(U1.^2 + U2.^2));

    % =================================
    % FIGURE
    % =================================

    figure;

    hold on;

    % ---------------------------------
    % Probability contours
    % ---------------------------------

    contour( ...
        U1, ...
        U2, ...
        PDF, ...
        12);

    % ---------------------------------
    % Failure region
    % ---------------------------------

    contourf( ...
        U1, ...
        U2, ...
        G, ...
        [-1e6 0], ...
        'LineStyle', ...
        'none');

    alpha(0.35);

    % ---------------------------------
    % Failure boundary
    % ---------------------------------

    contour( ...
        U1, ...
        U2, ...
        G, ...
        [0 0], ...
        'k', ...
        'LineWidth', ...
        2);

    % =================================
    % FORM MPP
    % =================================

    U_form = res_form.U_star;

    scatter( ...
        U_form(1), ...
        U_form(2), ...
        140, ...
        'filled');

    text( ...
        U_form(1), ...
        U_form(2), ...
        '  FORM MPP');

    % =================================
    % MULTIPOINT MPPs
    % =================================

    if isfield(res_multi, 'U_candidates')

        U_multi = res_multi.U_candidates;

        if ~isempty(U_multi)

            for m = 1:size(U_multi,1)

                scatter( ...
                    U_multi(m,1), ...
                    U_multi(m,2), ...
                    120, ...
                    'filled');

                text( ...
                    U_multi(m,1), ...
                    U_multi(m,2), ...
                    sprintf('  MP%d',m));

            end

        end

    end

    % =================================
    % LABELS
    % =================================

    xlabel('u_1');

    ylabel('u_2');

    title(sprintf( ...
        'Failure Manifold Topology (c = %.2f)', ...
        c));

    axis equal;

    grid on;

    % =================================
    % SAVE
    % =================================

    filename = sprintf( ...
        'results/final/manifold_figures/topology_c_%0.2f.png', ...
        c);

    saveas(gcf, filename);

end

fprintf('\n');
fprintf('=====================================\n');
fprintf('MANIFOLD VISUALIZATION COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved to:\n');
fprintf('results/final/manifold_figures/\n');

end
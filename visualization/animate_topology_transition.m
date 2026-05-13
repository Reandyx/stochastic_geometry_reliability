function animate_topology_transition()
% ANIMATE_TOPOLOGY_TRANSITION
%
% Block B:
% Dynamic topology evolution
%
% Visualizes:
% emergence of disconnected
% failure manifold structure

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('TOPOLOGY TRANSITION ANIMATION\n');
fprintf('=====================================\n');

% =====================================
% CONFIGURATION
% =====================================

c_values = linspace(0.25, 3.5, 20);

target_pf = 0.15;

% =====================================
% OUTPUT DIRECTORY
% =====================================

output_dir = ...
    'results/final/topology_transition_frames';

if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

% =====================================
% U-SPACE GRID
% =====================================

u1 = linspace(-5, 5, 300);

u2 = linspace(-5, 5, 300);

[U1,U2] = meshgrid(u1,u2);

% =====================================
% LOOP OVER TOPOLOGY PARAMETER
% =====================================

for k = 1:length(c_values)

    c = c_values(k);

    fprintf('Frame %d / %d   |   c = %.3f\n', ...
        k, length(c_values), c);

    % =================================
    % BUILD PROBLEM
    % =================================

    b = calibrate_b_disconnected_c(c, target_pf);

    problem = get_problem_disconnected_c(b, c);

    % =================================
    % RUN METHODS
    % =================================

    res_form  = run_form(problem);

    res_multi = run_multipoint_form(problem);

    % =================================
    % EVALUATE LIMIT STATE
    % =================================

    G = zeros(size(U1));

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

    figure('Visible','off');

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
        '  FORM');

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
        'Topology Transition   |   c = %.2f', ...
        c));

    axis equal;

    axis([-5 5 -5 5]);

    grid on;

    % =================================
    % SAVE FRAME
    % =================================

    filename = sprintf( ...
        '%s/frame_%03d.png', ...
        output_dir, ...
        k);

    saveas(gcf, filename);

    close(gcf);

end

fprintf('\n');
fprintf('=====================================\n');
fprintf('TRANSITION FRAMES COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved to:\n');
fprintf('%s\n', output_dir);

end
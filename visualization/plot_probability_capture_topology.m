function plot_probability_capture_topology()
% PLOT_PROBABILITY_CAPTURE_TOPOLOGY
%
% Block B:
% Probability fragmentation visualization
%
% Shows:
% - disconnected failure topology
% - Gaussian probability density
% - FORM capture limitation
% - multipoint probability structure

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('PROBABILITY CAPTURE TOPOLOGY\n');
fprintf('=====================================\n');

% =====================================
% CONFIGURATION
% =====================================

c_values = [0.5 1.0 2.0 3.0];

target_pf = 0.15;

% =====================================
% OUTPUT DIRECTORY
% =====================================

output_dir = ...
    'results/final/probability_capture';

if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

% =====================================
% GRID
% =====================================

u1 = linspace(-5,5,350);

u2 = linspace(-5,5,350);

[U1,U2] = meshgrid(u1,u2);

% =====================================
% STANDARD NORMAL PDF
% =====================================

PDF = (1/(2*pi)) * exp( ...
    -0.5*(U1.^2 + U2.^2));

% =====================================
% LOOP OVER TOPOLOGY
% =====================================

for k = 1:length(c_values)

    c = c_values(k);

    fprintf('Processing c = %.2f\n', c);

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
    % FAILURE MASK
    % =================================

    failure_mask = G <= 0;

    % =================================
    % PROBABILITY MASS
    % =================================

    failure_density = PDF .* failure_mask;

    % =================================
    % FIGURE
    % =================================

    figure;

    hold on;

    % ---------------------------------
    % Probability density field
    % ---------------------------------

    contourf( ...
        U1, ...
        U2, ...
        failure_density, ...
        30, ...
        'LineStyle', ...
        'none');

    colorbar;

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
        180, ...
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
                    140, ...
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
        ['Probability Capture Structure' ...
         '   |   c = %.2f'], ...
        c));

    axis equal;

    axis([-5 5 -5 5]);

    grid on;

    % =================================
    % SAVE
    % =================================

    filename = sprintf( ...
        '%s/probability_capture_c_%0.2f.png', ...
        output_dir, ...
        c);

    saveas(gcf, filename);

end

fprintf('\n');
fprintf('=====================================\n');
fprintf('PROBABILITY CAPTURE VISUALIZATION COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved to:\n');
fprintf('%s\n', output_dir);

end
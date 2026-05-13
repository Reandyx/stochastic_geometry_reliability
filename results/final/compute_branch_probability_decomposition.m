function decomposition = compute_branch_probability_decomposition()
% COMPUTE_BRANCH_PROBABILITY_DECOMPOSITION
%
% Block B:
% Quantifies probability fragmentation
% across disconnected topology branches

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BRANCH PROBABILITY DECOMPOSITION\n');
fprintf('=====================================\n');

% =====================================
% CONFIGURATION
% =====================================

c_values = [0.5 1.0 2.0 3.0];

target_pf = 0.15;

% =====================================
% GRID
% =====================================

u1 = linspace(-6,6,500);

u2 = linspace(-6,6,500);

[U1,U2] = meshgrid(u1,u2);

du = u1(2) - u1(1);

% =====================================
% STANDARD NORMAL PDF
% =====================================

PDF = (1/(2*pi)) * exp( ...
    -0.5*(U1.^2 + U2.^2));

% =====================================
% STORAGE
% =====================================

decomposition = struct();

% =====================================
% LOOP
% =====================================

for k = 1:length(c_values)

    c = c_values(k);

    fprintf('\n');
    fprintf('Processing c = %.2f\n', c);

    % =================================
    % BUILD PROBLEM
    % =================================

    b = calibrate_b_disconnected_c(c, target_pf);

    problem = get_problem_disconnected_c(b,c);

    % =================================
    % FORM
    % =================================

    res_form = run_form(problem);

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
    % FAILURE REGION
    % =================================

    failure_mask = G <= 0;

    % =================================
    % LEFT / RIGHT BRANCH SPLIT
    % =================================

    left_mask  = failure_mask & (U1 < 0);

    right_mask = failure_mask & (U1 >= 0);

    % =================================
    % PROBABILITY CONTRIBUTIONS
    % =================================

    Pf_left = sum( ...
        PDF(left_mask), ...
        'all') * du^2;

    Pf_right = sum( ...
        PDF(right_mask), ...
        'all') * du^2;

    Pf_total = Pf_left + Pf_right;

    % =================================
    % DOMINANT BRANCH
    % =================================

    Pf_dominant = max(Pf_left, Pf_right);

    fragmentation_ratio = ...
        Pf_dominant / Pf_total;

    % =================================
    % FORM CAPTURE
    % =================================

    Pf_form = res_form.Pf;

    form_capture = ...
        Pf_form / Pf_total;

    % =================================
    % STORE
    % =================================

    decomposition(k).c = c;

    decomposition(k).Pf_left = Pf_left;

    decomposition(k).Pf_right = Pf_right;

    decomposition(k).Pf_total = Pf_total;

    decomposition(k).Pf_dominant = Pf_dominant;

    decomposition(k).fragmentation_ratio = ...
        fragmentation_ratio;

    decomposition(k).Pf_FORM = Pf_form;

    decomposition(k).form_capture = ...
        form_capture;

    % =================================
    % PRINT
    % =================================

    fprintf('Pf_left              = %.6f\n', ...
        Pf_left);

    fprintf('Pf_right             = %.6f\n', ...
        Pf_right);

    fprintf('Pf_total             = %.6f\n', ...
        Pf_total);

    fprintf('Dominant ratio       = %.4f\n', ...
        fragmentation_ratio);

    fprintf('FORM capture ratio   = %.4f\n', ...
        form_capture);

end

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/branch_probability_decomposition.mat', ...
    'decomposition');

fprintf('\n');
fprintf('=====================================\n');
fprintf('DECOMPOSITION COMPLETE\n');
fprintf('=====================================\n');

end
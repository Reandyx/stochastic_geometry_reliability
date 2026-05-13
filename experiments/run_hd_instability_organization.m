function results = run_hd_instability_organization()

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('F7 — HD INSTABILITY ORGANIZATION\n');
fprintf('=====================================\n');

rng(1);

dims = [2 4 8 16];

beta_values = [2 3 4];

results = [];

row_id = 1;

N_mcs = 5e4;

for didx = 1:length(dims)

    dim = dims(didx);

    for bidx = 1:length(beta_values)

        beta_target = beta_values(bidx);

        fprintf('\n');
        fprintf('-------------------------------------\n');
        fprintf('dim          = %d\n', dim);
        fprintf('beta target  = %.1f\n', beta_target);
        fprintf('-------------------------------------\n');

        try

            % =====================================
            % PARAMETERS
            % =====================================

            params = struct();

            params.beta_scale    = beta_target;
            params.curvature     = 1.2;
            params.interaction   = 0.25;
            params.nonlinear     = 0.40;
            params.fragmentation = 3.0;
            params.branches      = 4;

            % =====================================
            % PROBLEM
            % =====================================

            problem = ...
                get_problem_hd_fragmented(dim, params);

            % =====================================
            % METHODS
            % =====================================

            res_form = run_form(problem);

            res_sorm = run_sorm(problem);

            res_mcs = run_mcs(problem, N_mcs);

            % =====================================
            % FAILURE CLUSTERS
            % =====================================

            clusters = extract_failure_clusters( ...
                problem, ...
                2e4, ...
                4);

            % =====================================
            % FORM ERROR
            % =====================================

            form_error = ...
                abs(res_form.Pf - res_mcs.Pf) ...
                / max(res_mcs.Pf,1e-12);

            % =====================================
            % INSTABILITY AMPLIFICATION
            % =====================================

            instability_amplification = ...
                form_error ...
                * log(1 + dim) ...
                * beta_target;

            % =====================================
            % CONDITIONING ESCALATION
            % =====================================

            conditioning_escalation = ...
                log10(1 + res_form.cond_H);

            % =====================================
            % CATASTROPHIC INDEX
            % =====================================

            catastrophic_index = ...
                instability_amplification ...
                * conditioning_escalation;

            % =====================================
            % PRECURSOR INTENSITY
            % =====================================

            precursor_intensity = ...
                abs(log10(max(res_form.Pf,1e-16)) ...
                - log10(max(res_mcs.Pf,1e-16)));

            % =====================================
            % INSTABILITY BASIN
            % =====================================

            if clusters.valid

                instability_basin = ...
                    clusters.separation ...
                    * clusters.entropy;

                cluster_count = ...
                    clusters.count;

                cluster_entropy = ...
                    clusters.entropy;

            else

                instability_basin = NaN;

                cluster_count = 0;

                cluster_entropy = NaN;

            end

            % =====================================
            % GEOMETRIC ESCALATION
            % =====================================

            geometric_escalation = ...
                instability_basin ...
                * conditioning_escalation;

            % =====================================
            % COLLAPSE POTENTIAL FUNCTIONAL
            % =====================================

            collapse_potential = ...
                  0.35 * conditioning_escalation ...
                + 0.30 * catastrophic_index ...
                + 0.20 * precursor_intensity ...
                + 0.15 * instability_basin;

            % =====================================
            % COLLAPSE REGIME
            % =====================================

            if collapse_potential < 1.0

                collapse_state = 'STABLE';

                collapse_boundary = 0;

            elseif collapse_potential < 2.0

                collapse_state = 'COMPRESSED';

                collapse_boundary = 0;

            elseif collapse_potential < 3.5

                collapse_state = 'PRECURSOR';

                collapse_boundary = 1;

            else

                collapse_state = 'COLLAPSE';

                collapse_boundary = 1;

            end

            % =====================================
            % BOUNDARY DISTANCE
            % =====================================

            boundary_distance = ...
                abs(collapse_potential - 2.0);

            % =====================================
            % STORE
            % =====================================

            row = struct();

            row.row_id = row_id;

            row.dim = dim;

            row.beta_target = beta_target;

            row.FORM = res_form;

            row.SORM = res_sorm;

            row.MCS = res_mcs;

            row.Pf_FORM = res_form.Pf;

            row.Pf_MCS = res_mcs.Pf;

            row.form_error = form_error;

            row.cond_H = res_form.cond_H;

            row.converged = res_form.converged;

            row.instability_amplification = ...
                instability_amplification;

            row.conditioning_escalation = ...
                conditioning_escalation;

            row.catastrophic_index = ...
                catastrophic_index;

            row.precursor_intensity = ...
                precursor_intensity;

            row.instability_basin = ...
                instability_basin;

            row.cluster_count = ...
                cluster_count;

            row.cluster_entropy = ...
                cluster_entropy;

            row.geometric_escalation = ...
                geometric_escalation;

            row.collapse_potential = ...
                collapse_potential;

            row.collapse_state = ...
                collapse_state;

            row.collapse_boundary = ...
                collapse_boundary;

            row.boundary_distance = ...
                boundary_distance;

            results = [results; row];

            % =====================================
            % SUMMARY
            % =====================================

            fprintf('Pf_FORM                  = %.4e\n', ...
                res_form.Pf);

            fprintf('Pf_MCS                   = %.4e\n', ...
                res_mcs.Pf);

            fprintf('FORM error               = %.4f\n', ...
                form_error);

            fprintf('cond(H)                  = %.4e\n', ...
                res_form.cond_H);

            fprintf('instability amplification= %.4f\n', ...
                instability_amplification);

            fprintf('conditioning escalation  = %.4f\n', ...
                conditioning_escalation);

            fprintf('catastrophic index       = %.4f\n', ...
                catastrophic_index);

            fprintf('precursor intensity      = %.4f\n', ...
                precursor_intensity);

            fprintf('instability basin        = %.4f\n', ...
                instability_basin);

            fprintf('cluster count            = %d\n', ...
                cluster_count);

            fprintf('cluster entropy          = %.4f\n', ...
                cluster_entropy);

            fprintf('geometric escalation     = %.4f\n', ...
                geometric_escalation);

            fprintf('collapse potential       = %.4f\n', ...
                collapse_potential);

            fprintf('collapse state           = %s\n', ...
                collapse_state);

            fprintf('boundary distance        = %.4f\n', ...
                boundary_distance);

            fprintf('converged                = %d\n', ...
                res_form.converged);

            row_id = row_id + 1;

        catch ME

            warning(ME.message);

            row = struct();

            row.row_id = row_id;

            row.dim = dim;

            row.beta_target = beta_target;

            row.collapse_potential = NaN;

            row.collapse_state = 'FAILED';

            row.boundary_distance = NaN;

            results = [results; row];

            row_id = row_id + 1;

        end

    end

end

% =====================================
% SAVE
% =====================================

if ~exist('results/blockF/high_dimensional','dir')

    mkdir('results/blockF/high_dimensional');

end

save( ...
    'results/blockF/high_dimensional/hd_instability_organization.mat', ...
    'results');

fprintf('\n');
fprintf('=====================================\n');
fprintf('HD INSTABILITY ORGANIZATION COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved:\n');
fprintf('results/blockF/high_dimensional/hd_instability_organization.mat\n');

end
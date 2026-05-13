function results = run_hd_rare_event_compression()

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('F5 — HD RARE-EVENT COMPRESSION\n');
fprintf('=====================================\n');

rng(1);

dims = [2 4 8 16];

beta_targets = [2 3 4 5 6];

N_mcs = 5e4;

results = struct();

row_id = 1;

for d_i = 1:length(dims)

    dim = dims(d_i);

    for b_i = 1:length(beta_targets)

        beta_target = beta_targets(b_i);

        fprintf('\n');
        fprintf('-------------------------------------\n');
        fprintf('dim = %d | beta = %.1f\n', ...
            dim, beta_target);
        fprintf('-------------------------------------\n');

        try

            % =====================================
            % PARAMETERS
            % =====================================

            params = struct();

            params.beta_scale    = beta_target;

            params.curvature     = 1.0;

            params.interaction   = 0.20;

            params.nonlinear     = 0.30;

            params.fragmentation = 3.0;

            params.branches      = max(3, round(dim/2));

            % =====================================
            % PROBLEM
            % =====================================

            problem = get_problem_hd_rare_calibrated( ...
                dim, ...
                beta_target, ...
                params);

            % =====================================
            % METHODS
            % =====================================

            res_form = run_form(problem);

            res_multi = ...
                run_multipoint_form_hd(problem);

            res_sorm = run_sorm(problem);

            res_mcs = run_mcs(problem, N_mcs);

            % =====================================
            % FORM ERROR
            % =====================================

            form_error = ...
                abs(res_form.Pf - res_mcs.Pf) ...
                / max(res_mcs.Pf,1e-12);

            % =====================================
            % MULTI ERROR
            % =====================================

            multi_error = ...
                abs(res_multi.Pf - res_mcs.Pf) ...
                / max(res_mcs.Pf,1e-12);

            % =====================================
            % CONVERGENCE
            % =====================================

            converged = ...
                res_form.converged;

            % =====================================
            % CONDITIONING
            % =====================================

            if isfield(res_form,'cond_H')

                cond_H = res_form.cond_H;

            else

                cond_H = NaN;

            end

            % =====================================
            % MPP COUNT
            % =====================================

            if isfield(res_multi, ...
                    'design_points')

                mpp_count = ...
                    size( ...
                    res_multi.design_points,1);

            else

                mpp_count = 1;

            end

            % =====================================
            % MPP ENTROPY
            % =====================================

            if isfield(res_multi,'weights')

                w = res_multi.weights(:);

                w = w / sum(w);

                mpp_entropy = ...
                    -sum(w .* log(w + 1e-12));

            else

                mpp_entropy = NaN;

            end

            % =====================================
            % TOPOLOGY INDEX
            % =====================================

            capture_single = min( ...
                res_form.Pf / max(res_mcs.Pf,1e-12), ...
                1.0);

            capture_multi = min( ...
                res_multi.Pf / max(res_mcs.Pf,1e-12), ...
                1.0);

            topology = ...
                compute_topology_index( ...
                capture_single, ...
                capture_multi);

            topo_idx = topology.topology_index;

            % =====================================
            % COMPRESSION INSTABILITY FUNCTIONAL
            % =====================================

            psi_instability = ...
                log10(cond_H + 1) ...
                .* sqrt(form_error + 1e-12) ...
                .* (1 + topo_idx);

            % =====================================
            % CRITICAL REGIME
            % =====================================

            if psi_instability < 0.9

                regime = 'STABLE';

            elseif psi_instability < 1.8

                regime = 'COMPRESSED';

            elseif psi_instability < 3.0

                regime = 'PRECURSOR';

            else

                regime = 'COLLAPSE';

            end

            % =====================================
            % STORE
            % =====================================

            results(row_id).dim = dim;

            results(row_id).beta_target = ...
                beta_target;

            results(row_id).FORM = ...
                res_form;

            results(row_id).MULTI = ...
                res_multi;

            results(row_id).SORM = ...
                res_sorm;

            results(row_id).MCS = ...
                res_mcs;

            results(row_id).form_error = ...
                form_error;

            results(row_id).multi_error = ...
                multi_error;

            results(row_id).cond_H = ...
                cond_H;

            results(row_id).converged = ...
                converged;

            results(row_id).mpp_count = ...
                mpp_count;

            results(row_id).mpp_entropy = ...
                mpp_entropy;

            results(row_id).topology = ...
                topology;

            results(row_id).psi_instability = ...
                psi_instability;

            results(row_id).regime = ...
                regime;

            % =====================================
            % PRINT
            % =====================================

            fprintf('Pf_FORM         = %.4e\n', ...
                res_form.Pf);

            fprintf('Pf_MCS          = %.4e\n', ...
                res_mcs.Pf);

            fprintf('FORM error      = %.4f\n', ...
                form_error);

            fprintf('MULTI error     = %.4f\n', ...
                multi_error);

            fprintf('cond(H)         = %.4e\n', ...
                cond_H);

            fprintf('converged       = %d\n', ...
                converged);

            fprintf('MPP count       = %d\n', ...
                mpp_count);

            fprintf('MPP entropy     = %.4f\n', ...
                mpp_entropy);

            fprintf('topology idx    = %.4f\n', ...
                topo_idx);

            fprintf('psi instability = %.4f\n', ...
                psi_instability);

            fprintf('regime          = %s\n', ...
                regime);

            row_id = row_id + 1;

        catch ME

            warning(ME.message);

            results(row_id).dim = dim;

            results(row_id).beta_target = beta_target;

            results(row_id).FORM = struct();

            results(row_id).MULTI = struct();

            results(row_id).SORM = struct();

            results(row_id).MCS = struct();

            results(row_id).form_error = NaN;

            results(row_id).multi_error = NaN;

            results(row_id).cond_H = NaN;

            results(row_id).converged = 0;

            results(row_id).mpp_count = 0;

            results(row_id).mpp_entropy = NaN;

            results(row_id).topology = NaN;

            results(row_id).psi_instability = NaN;

            results(row_id).regime = 'FAILED';

            row_id = row_id + 1;

        end

    end

end

% =====================================
% CRITICAL BETA SURFACE
% =====================================

critical_surface = struct();

for d_i = 1:length(dims)

    dim = dims(d_i);

    idx = find([results.dim] == dim);

    psi_vals = [results(idx).psi_instability];

    beta_vals = [results(idx).beta_target];

    crit_idx = find(psi_vals > 1.4,1,'first');

    if isempty(crit_idx)

        beta_critical = NaN;

    else

        beta_critical = beta_vals(crit_idx);

    end

    critical_surface(d_i).dim = dim;

    critical_surface(d_i).beta_critical = ...
        beta_critical;

end

% =====================================
% SAVE
% =====================================

save( ...
    'results/blockF/high_dimensional/hd_rare_event_compression.mat', ...
    'results', ...
    'critical_surface');

fprintf('\n');
fprintf('=====================================\n');
fprintf('HD RARE-EVENT COMPRESSION COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved:\n');
fprintf('results/blockF/high_dimensional/hd_rare_event_compression.mat\n');

end
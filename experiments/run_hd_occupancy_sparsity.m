function results = run_hd_occupancy_sparsity()

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('F4 — HD OCCUPANCY SPARSITY\n');
fprintf('=====================================\n');

rng(1);

dims = [2 4 8 16];

rho_values = [0.0 0.3 0.6 0.9];

results = [];

row_id = 1;

for didx = 1:length(dims)

    dim = dims(didx);

    for ridx = 1:length(rho_values)

        rho = rho_values(ridx);

        fprintf('\n');
        fprintf('-------------------------------------\n');
        fprintf('dim = %d\n', dim);
        fprintf('rho = %.2f\n', rho);
        fprintf('-------------------------------------\n');

        try

            % =====================================
            % PARAMETERS
            % =====================================

            params = struct();

            params.beta_scale    = 3.0;
            params.curvature     = 1.0;
            params.interaction   = 0.20;
            params.nonlinear     = 0.30;
            params.fragmentation = 2.5;
            params.branches      = 3;

            % =====================================
            % PROBLEM
            % =====================================

            problem = ...
                get_problem_hd_fragmented(dim, params);

            problem.copula = struct();

            problem.copula.type = 'gaussian';

            problem.copula.rho = rho;

            % =====================================
            % FAILURE CLUSTERS
            % =====================================

            clusters = extract_failure_clusters( ...
                problem, ...
                2e4, ...
                3);

            % =====================================
            % FAILURE OCCUPANCY SAMPLES
            % =====================================
            
            X = sample_inputs(problem, 20000);
            
            G = evaluate_limit_state(problem, X);
            
            X_fail = X(G <= 0,:);
            
            if size(X_fail,1) < 10
            
                occupancy_entropy = NaN;
                
                occupancy_anisotropy = NaN;
                
                spectral_ratio = NaN;
                
                sparsity_index = NaN;
                
                corridor_compression = NaN;
                
                covariance_spectral_entropy = NaN;
                
                spectral_collapse_index = NaN;
                
                effective_rank = NaN;
            
            else
            
                C = cov(X_fail);
            
                eigvals = eig(C);
            
                eigvals = real(eigvals);
            
                eigvals(eigvals < 0) = 0;
            
                eigvals = sort(eigvals,'descend');
            
                eig_prob = ...
                    eigvals / sum(eigvals + 1e-12);
            
                % =====================================
                % COVARIANCE SPECTRAL ENTROPY
                % =====================================
                
                covariance_spectral_entropy = ...
                    -sum( ...
                    eig_prob .* log(eig_prob + 1e-12));
                
                % =====================================
                % EFFECTIVE SPECTRAL RANK
                % =====================================
                
                effective_rank = ...
                    exp(covariance_spectral_entropy);
                
                % =====================================
                % SPECTRAL COLLAPSE INDEX
                % =====================================
                
                spectral_collapse_index = ...
                    1 / max( ...
                    covariance_spectral_entropy, ...
                    1e-12);

                occupancy_entropy = ...
                    -sum(eig_prob .* log(eig_prob + 1e-12));
            
                occupancy_anisotropy = ...
                    std(eigvals) ...
                    / max(mean(eigvals),1e-12);
            
                spectral_ratio = ...
                    max(eigvals) ...
                    / max(min(eigvals),1e-12);
            
                sparsity_index = ...
                    1 / max(sum(eig_prob.^2),1e-12);
            
                corridor_compression = ...
                    max(eigvals) ...
                    / max(sum(eigvals),1e-12);
            
            end
            % =====================================
            % CLUSTER GEOMETRY
            % =====================================

            if clusters.valid

                cluster_count = ...
                    clusters.count;

                cluster_entropy = ...
                    clusters.entropy;

                cluster_separation = ...
                    clusters.separation;

                fragmentation_persistence = ...
                    double(cluster_count >= 2);

            else

                cluster_count = 0;

                cluster_entropy = NaN;

                cluster_separation = NaN;

                fragmentation_persistence = 0;

            end

            % =====================================
            % STORE
            % =====================================

            row = struct();

            row.row_id = row_id;

            row.dim = dim;

            row.rho = rho;

            row.occupancy_entropy = ...
                occupancy_entropy;

            row.occupancy_anisotropy = ...
                occupancy_anisotropy;

            row.spectral_ratio = ...
                spectral_ratio;

            row.sparsity_index = ...
                sparsity_index;

            row.corridor_compression = ...
                corridor_compression;

            row.covariance_spectral_entropy = ...
                covariance_spectral_entropy;
            
            row.spectral_collapse_index = ...
                spectral_collapse_index;
            
            row.effective_rank = ...
                effective_rank;

            row.cluster_count = ...
                cluster_count;

            row.cluster_entropy = ...
                cluster_entropy;

            row.cluster_separation = ...
                cluster_separation;

            row.fragmentation_persistence = ...
                fragmentation_persistence;

            results = [results; row];

            % =====================================
            % SUMMARY
            % =====================================

            fprintf('occupancy entropy      = %.4f\n', ...
                occupancy_entropy);

            fprintf('occupancy anisotropy   = %.4f\n', ...
                occupancy_anisotropy);

            fprintf('spectral ratio         = %.4f\n', ...
                spectral_ratio);

            fprintf('sparsity index         = %.4f\n', ...
                sparsity_index);

            fprintf('corridor compression   = %.4f\n', ...
                corridor_compression);

            fprintf('cov spectral entropy   = %.4f\n', ...
                covariance_spectral_entropy);
            
            fprintf('spectral collapse idx  = %.4f\n', ...
                spectral_collapse_index);
            
            fprintf('effective rank         = %.4f\n', ...
                effective_rank);

            fprintf('cluster count          = %d\n', ...
                cluster_count);

            fprintf('cluster entropy        = %.4f\n', ...
                cluster_entropy);

            fprintf('cluster separation     = %.4f\n', ...
                cluster_separation);

            fprintf('fragment persistence   = %d\n', ...
                fragmentation_persistence);

            row_id = row_id + 1;

        catch ME

            warning(ME.message);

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
    'results/blockF/high_dimensional/hd_occupancy_sparsity.mat', ...
    'results');

fprintf('\n');
fprintf('=====================================\n');
fprintf('HD OCCUPANCY SPARSITY COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved:\n');
fprintf('results/blockF/high_dimensional/hd_occupancy_sparsity.mat\n');

end
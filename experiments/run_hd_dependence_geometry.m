function results = run_hd_dependence_geometry()

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('F6 — HD DEPENDENCE GEOMETRY\n');
fprintf('=====================================\n');

rng(1);

dims = [2 4 8 16];

rho_values = [0.0 0.3 0.6 0.9];

copulas = {'gaussian','t'};

results = [];

row_id = 1;

N_mcs = 5e4;

for cidx = 1:length(copulas)

    copula_type = copulas{cidx};

    fprintf('\n');
    fprintf('=====================================\n');
    fprintf('COPULA: %s\n', upper(copula_type));
    fprintf('=====================================\n');

    for didx = 1:length(dims)

        dim = dims(didx);

        baseline_centroids = [];

        for ridx = 1:length(rho_values)

            rho = rho_values(ridx);

            fprintf('\n');
            fprintf('-------------------------------------\n');
            fprintf('copula = %s\n', copula_type);
            fprintf('dim     = %d\n', dim);
            fprintf('rho     = %.2f\n', rho);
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

                % =====================================
                % COPULA
                % =====================================

                problem.copula = struct();

                problem.copula.type = copula_type;

                problem.copula.rho = rho;

                if strcmpi(copula_type,'t')

                    problem.copula.nu = 4;

                end

                % =====================================
                % METHODS
                % =====================================

                res_form = run_form(problem);

                res_sorm = run_sorm(problem);

                res_mcs = run_mcs(problem, N_mcs);

                % =====================================
                % FAILURE GEOMETRY CLUSTERS
                % =====================================

                clusters = extract_failure_clusters( ...
                    problem, ...
                    2e4, ...
                    3);

                % =====================================
                % GEOMETRIC TOPOLOGY
                % =====================================

                if clusters.valid

                    topology_value = ...
                        clusters.separation ...
                        * clusters.entropy;

                    mpp_count = ...
                        clusters.count;

                    mpp_entropy = ...
                        clusters.entropy;

                    occupancy_anisotropy = ...
                        clusters.anisotropy;

                    spectral_ratio = ...
                        clusters.spectral_ratio;

                    occupancy_entropy = ...
                        clusters.entropy;

                    centroids = ...
                        clusters.centroids;

                else

                    topology_value = NaN;

                    mpp_count = 0;

                    mpp_entropy = NaN;

                    occupancy_anisotropy = NaN;

                    spectral_ratio = NaN;

                    occupancy_entropy = NaN;

                    centroids = [];

                end

                % =====================================
                % FORM ERROR
                % =====================================

                form_error = ...
                    abs(res_form.Pf - res_mcs.Pf) ...
                    / max(res_mcs.Pf,1e-12);

                % =====================================
                % CAPTURE RATIO
                % =====================================

                capture_single = ...
                    res_form.Pf ...
                    / max(res_mcs.Pf,1e-12);

                % =====================================
                % CENTROID MIGRATION
                % =====================================

                if rho == 0

                    baseline_centroids = centroids;

                end

                if ~isempty(baseline_centroids) && ...
                   ~isempty(centroids)

                    nmin = min( ...
                        size(baseline_centroids,1), ...
                        size(centroids,1));

                    migration_sum = 0;

                    for kk = 1:nmin

                        migration_sum = ...
                            migration_sum ...
                            + norm( ...
                            centroids(kk,:) ...
                            - baseline_centroids(kk,:));

                    end

                    centroid_migration = ...
                        migration_sum / nmin;

                else

                    centroid_migration = NaN;

                end

                % =====================================
                % DEPENDENCE DEFORMATION
                % =====================================

                dependence_deformation = ...
                    rho * occupancy_anisotropy;

                % =====================================
                % FRAGMENTATION PERSISTENCE
                % =====================================

                fragmentation_persistence = ...
                    double(mpp_count >= 2);

                % =====================================
                % STORE
                % =====================================

                row = struct();

                row.row_id = row_id;

                row.dim = dim;

                row.copula = copula_type;

                row.rho = rho;

                row.FORM = res_form;

                row.SORM = res_sorm;

                row.MCS = res_mcs;

                row.cluster_data = clusters;

                row.Pf_FORM = res_form.Pf;

                row.Pf_MCS = res_mcs.Pf;

                row.form_error = form_error;

                row.topology_value = topology_value;

                row.capture_single = capture_single;

                row.cond_H = res_form.cond_H;

                row.iterations = res_form.n_iterations;

                row.converged = res_form.converged;

                row.mpp_count = mpp_count;

                row.mpp_entropy = mpp_entropy;

                row.centroid_migration = ...
                    centroid_migration;

                row.fragmentation_persistence = ...
                    fragmentation_persistence;

                row.occupancy_entropy = ...
                    occupancy_entropy;

                row.occupancy_anisotropy = ...
                    occupancy_anisotropy;

                row.spectral_ratio = ...
                    spectral_ratio;

                row.dependence_deformation = ...
                    dependence_deformation;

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

                fprintf('topology idx             = %.4f\n', ...
                    topology_value);

                fprintf('MPP count                = %d\n', ...
                    mpp_count);

                fprintf('MPP entropy              = %.4f\n', ...
                    mpp_entropy);

                fprintf('centroid migration       = %.4f\n', ...
                    centroid_migration);

                fprintf('occupancy entropy        = %.4f\n', ...
                    occupancy_entropy);

                fprintf('occupancy anisotropy     = %.4f\n', ...
                    occupancy_anisotropy);

                fprintf('spectral ratio           = %.4f\n', ...
                    spectral_ratio);

                fprintf('dependence deformation   = %.4f\n', ...
                    dependence_deformation);

                fprintf('fragment persistence     = %d\n', ...
                    fragmentation_persistence);

                fprintf('cond(H)                  = %.4e\n', ...
                    res_form.cond_H);

                fprintf('converged                = %d\n', ...
                    res_form.converged);

                row_id = row_id + 1;

            catch ME

                warning(ME.message);

            end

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
    'results/blockF/high_dimensional/hd_dependence_geometry.mat', ...
    'results');

fprintf('\n');
fprintf('=====================================\n');
fprintf('HD DEPENDENCE GEOMETRY COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved:\n');
fprintf('results/blockF/high_dimensional/hd_dependence_geometry.mat\n');

end
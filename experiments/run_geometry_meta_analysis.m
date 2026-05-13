function dataset = run_geometry_meta_analysis()
% RUN_GEOMETRY_META_ANALYSIS
%
% Unified Block B geometry dataset builder
%
% Collects geometry descriptors from:
% - curvature studies
% - topology studies
% - conditioning studies
% - rare-event studies
% - multipoint studies
%
% Produces:
% geometry_dataset.mat

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK B — GEOMETRY META ANALYSIS\n');
fprintf('=====================================\n');

dataset = [];

% =====================================
% LOAD ALL STUDIES
% =====================================

study_files = { ...
    'results/curvature/raw/data.mat', ...
    'results/topology/raw/data.mat', ...
    'results/conditioning/raw/data.mat', ...
    'results/rare_event/raw/data.mat', ...
    'results/multipoint/raw/data.mat'};

study_names = { ...
    'curvature', ...
    'topology', ...
    'conditioning', ...
    'rare_event', ...
    'multipoint'};

% =====================================
% BUILD DATASET
% =====================================

row_id = 1;

for s = 1:length(study_files)

    file = study_files{s};

    if ~exist(file, 'file')

        warning(['Missing file: ', file]);

        continue;

    end

    load(file);

    fprintf('\n');
    fprintf('Loading study: %s\n', study_names{s});

    for i = 1:length(results)

        if ~isfield(results(i), 'geometry')

            warning('Missing geometry descriptor');

            continue;

        end

        G = results(i).geometry;

        row = struct();

        % =================================
        % IDENTIFIERS
        % =================================
        row.study = study_names{s};

        row.row_id = row_id;

        % =================================
        % CURVATURE
        % =================================
        row.gamma_max  = G.gamma_max;
        row.gamma_rms  = G.gamma_rms;
        row.gamma_mean = G.gamma_mean;
        row.gamma_std  = G.gamma_std;

        row.anisotropy = G.anisotropy;

        % =================================
        % TOPOLOGY
        % =================================
        row.topology_index = G.topology_index;

        row.capture_ratio  = G.capture_ratio;

        row.capture_single = G.capture_single;

        row.capture_multi  = G.capture_multi;

        % =================================
        % RELIABILITY
        % =================================
        row.beta = G.beta;

        row.Pf_FORM = G.Pf_FORM;
        row.Pf_SORM = G.Pf_SORM;
        row.Pf_MCS  = G.Pf_MCS;

        % =================================
        % ERRORS
        % =================================
        row.form_error = G.form_error;

        row.sorm_error = G.sorm_error;

        % =================================
        % CONDITIONING
        % =================================
        row.cond_H = G.cond_H;

        row.iterations = G.iterations;

        row.residual = G.residual;

        % =================================
        % FLAGS
        % =================================
        row.converged = G.converged;

        row.geometry_class = G.geometry_class;

        % =================================
        % APPEND
        % =================================
        dataset = [dataset; row];

        row_id = row_id + 1;

    end

end

% =====================================
% SAVE
% =====================================

if ~exist('results/final', 'dir')
    mkdir('results/final');
end

save('results/final/geometry_dataset.mat', 'dataset');

fprintf('\n');
fprintf('=====================================\n');
fprintf('DATASET COMPLETE\n');
fprintf('=====================================\n');

fprintf('Total rows: %d\n', length(dataset));

end
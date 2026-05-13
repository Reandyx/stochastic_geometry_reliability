function geometry_master = merge_geometry_datasets()
% MERGE_GEOMETRY_DATASETS
%
% Block B:
% Unified geometry manifold assembly
%
% Merges:
% - original benchmark geometry dataset
% - systematic phase-space sampling dataset

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('MERGING GEOMETRY DATASETS\n');
fprintf('=====================================\n');

% =====================================
% LOAD ORIGINAL DATASET
% =====================================

S1 = load('results/final/geometry_dataset.mat');

dataset_original = S1.dataset;

fprintf('Original dataset size: %d\n', ...
    length(dataset_original));

% =====================================
% LOAD PHASE-SPACE DATASET
% =====================================

S2 = load('results/phase_space/raw/data.mat');

dataset_phase = S2.dataset_new;

fprintf('Phase-space dataset size: %d\n', ...
    length(dataset_phase));

% =====================================
% INITIALIZE MASTER DATASET
% =====================================

geometry_master = [];

row_id = 1;

% =====================================
% APPEND ORIGINAL DATASET
% =====================================

for i = 1:length(dataset_original)

    row = dataset_original(i);

    row.row_id = row_id;

    geometry_master = [geometry_master; row];

    row_id = row_id + 1;

end

% =====================================
% APPEND PHASE-SPACE DATASET
% =====================================

for i = 1:length(dataset_phase)

    G = dataset_phase(i).geometry;

    row = struct();

    % ---------------------------------
    % IDENTIFIERS
    % ---------------------------------

    row.study = dataset_phase(i).study;

    row.row_id = row_id;

    % ---------------------------------
    % CURVATURE
    % ---------------------------------

    row.gamma_max  = G.gamma_max;

    row.gamma_rms  = G.gamma_rms;

    row.gamma_mean = G.gamma_mean;

    row.gamma_std  = G.gamma_std;

    row.anisotropy = G.anisotropy;

    % ---------------------------------
    % TOPOLOGY
    % ---------------------------------

    row.topology_index = G.topology_index;

    row.capture_ratio  = G.capture_ratio;

    row.capture_single = G.capture_single;

    row.capture_multi  = G.capture_multi;

    % ---------------------------------
    % RELIABILITY
    % ---------------------------------

    row.beta = G.beta;

    row.Pf_FORM = G.Pf_FORM;

    row.Pf_SORM = G.Pf_SORM;

    row.Pf_MCS  = G.Pf_MCS;

    % ---------------------------------
    % ERRORS
    % ---------------------------------

    row.form_error = G.form_error;

    row.sorm_error = G.sorm_error;

    % ---------------------------------
    % CONDITIONING
    % ---------------------------------

    row.cond_H = G.cond_H;

    row.iterations = G.iterations;

    row.residual = G.residual;

    % ---------------------------------
    % FLAGS
    % ---------------------------------

    row.converged = G.converged;

    row.geometry_class = G.geometry_class;

    % ---------------------------------
    % APPEND
    % ---------------------------------

    geometry_master = [geometry_master; row];

    row_id = row_id + 1;

end

% =====================================
% SAVE MASTER DATASET
% =====================================

save( ...
    'results/final/geometry_master_dataset.mat', ...
    'geometry_master');

fprintf('\n');
fprintf('=====================================\n');
fprintf('MERGE COMPLETE\n');
fprintf('=====================================\n');

fprintf('Total geometry states: %d\n', ...
    length(geometry_master));

end
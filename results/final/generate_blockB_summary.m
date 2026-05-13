function summary = generate_blockB_summary()
% GENERATE_BLOCKB_SUMMARY
%
% Final automated synthesis for Block B
%
% Generates:
% - geometry correlations
% - regime statistics
% - topology fragmentation metrics
% - approximation validity summaries
%
% Main export for architect/report phase.

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK B — FINAL SYNTHESIS SUMMARY\n');
fprintf('=====================================\n');

summary = struct();

% =====================================
% LOAD ANALYSIS FILES
% =====================================

A = load( ...
    'results/final/geometry_correlation_analysis.mat');

R = load( ...
    'results/final/phase_space_regimes.mat');

D = load( ...
    'results/final/branch_probability_decomposition.mat');

G = load( ...
    'results/final/geometry_master_dataset.mat');

analysis = A.analysis;

regimes = R.regimes;

decomposition = D.decomposition;

geometry_master = G.geometry_master;

% =====================================
% REGIME COUNTS
% =====================================

summary.n_asymptotic = ...
    length(regimes.asymptotic_valid);

summary.n_curvature = ...
    length(regimes.curvature_dominated);

summary.n_topology = ...
    length(regimes.topology_dominated);

summary.n_catastrophic = ...
    length(regimes.catastrophic);

summary.total_states = ...
    length(geometry_master);

% =====================================
% CORRELATIONS
% =====================================

summary.gamma_form_corr = ...
    analysis.gamma_form_corr;

summary.gamma_sorm_corr = ...
    analysis.gamma_sorm_corr;

summary.topology_form_corr = ...
    analysis.topology_form_corr;

summary.cond_iteration_corr = ...
    analysis.cond_iteration_corr;

summary.aniso_sorm_corr = ...
    analysis.aniso_sorm_corr;

% =====================================
% TOPOLOGY FRAGMENTATION
% =====================================

fragmentation_ratios = ...
    [decomposition.fragmentation_ratio];

form_capture_ratios = ...
    [decomposition.form_capture];

summary.mean_fragmentation_ratio = ...
    mean(fragmentation_ratios);

summary.min_fragmentation_ratio = ...
    min(fragmentation_ratios);

summary.max_fragmentation_ratio = ...
    max(fragmentation_ratios);

summary.mean_form_capture = ...
    mean(form_capture_ratios);

summary.min_form_capture = ...
    min(form_capture_ratios);

summary.max_form_capture = ...
    max(form_capture_ratios);

% =====================================
% PRINT SUMMARY
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('REGIME DISTRIBUTION\n');
fprintf('-------------------------------------\n');

fprintf('Total geometry states      : %d\n', ...
    summary.total_states);

fprintf('Asymptotically valid       : %d\n', ...
    summary.n_asymptotic);

fprintf('Curvature dominated        : %d\n', ...
    summary.n_curvature);

fprintf('Topology dominated         : %d\n', ...
    summary.n_topology);

fprintf('Catastrophic breakdown     : %d\n', ...
    summary.n_catastrophic);

fprintf('\n');

fprintf('-------------------------------------\n');
fprintf('CORRELATION STRUCTURE\n');
fprintf('-------------------------------------\n');

fprintf('gamma vs FORM error        : %.4f\n', ...
    summary.gamma_form_corr);

fprintf('gamma vs SORM error        : %.4f\n', ...
    summary.gamma_sorm_corr);

fprintf('topology vs FORM error     : %.4f\n', ...
    summary.topology_form_corr);

fprintf('cond(H) vs iterations      : %.4f\n', ...
    summary.cond_iteration_corr);

fprintf('anisotropy vs SORM error   : %.4f\n', ...
    summary.aniso_sorm_corr);

fprintf('\n');

fprintf('-------------------------------------\n');
fprintf('TOPOLOGY FRAGMENTATION\n');
fprintf('-------------------------------------\n');

fprintf('Mean dominant branch ratio : %.4f\n', ...
    summary.mean_fragmentation_ratio);

fprintf('Min dominant branch ratio  : %.4f\n', ...
    summary.min_fragmentation_ratio);

fprintf('Max dominant branch ratio  : %.4f\n', ...
    summary.max_fragmentation_ratio);

fprintf('\n');

fprintf('Mean FORM capture          : %.4f\n', ...
    summary.mean_form_capture);

fprintf('Min FORM capture           : %.4f\n', ...
    summary.min_form_capture);

fprintf('Max FORM capture           : %.4f\n', ...
    summary.max_form_capture);

fprintf('\n');

fprintf('-------------------------------------\n');
fprintf('EMERGING BLOCK B THESIS\n');
fprintf('-------------------------------------\n');

fprintf(['Reliability approximation validity\n' ...
         'depends on both:\n\n']);

fprintf(['1. Local geometry\n' ...
         '   (curvature / asymptotic structure)\n\n']);

fprintf(['2. Global topology\n' ...
         '   (probability fragmentation / disconnected manifolds)\n\n']);

fprintf(['FORM remains locally asymptotically\n' ...
         'valid, but disconnected topology\n' ...
         'induces globally incomplete\n' ...
         'probability capture.\n']);

% =====================================
% SAVE
% =====================================

if ~exist('results/final/report_assets','dir')
    mkdir('results/final/report_assets');
end

save( ...
    'results/final/report_assets/blockB_summary.mat', ...
    'summary');

diary_file = ...
    'results/final/report_assets/blockB_summary.txt';

diary(diary_file);

disp(summary);

diary off;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK B SUMMARY COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved to:\n');
fprintf('results/final/report_assets/\n');

end
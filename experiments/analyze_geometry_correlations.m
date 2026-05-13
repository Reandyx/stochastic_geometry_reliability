function analysis = analyze_geometry_correlations()
% ANALYZE_GEOMETRY_CORRELATIONS
%
% First statistical interrogation of
% Block B geometry dataset

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('GEOMETRY CORRELATION ANALYSIS\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATASET
% =====================================

S = load('results/final/geometry_dataset.mat');

geometry_data = S.dataset;

disp('Loaded variables:');
whos geometry_data

% =====================================
% EXTRACT NUMERICAL ARRAYS
% =====================================

N = length(geometry_data);

gamma_vals      = NaN(N,1);
beta_vals       = NaN(N,1);

condH_vals      = NaN(N,1);
iteration_vals  = NaN(N,1);

form_error_vals = NaN(N,1);
sorm_error_vals = NaN(N,1);

topology_vals   = NaN(N,1);

anisotropy_vals = NaN(N,1);

for i = 1:N

    gamma_vals(i) = geometry_data(i).gamma_max;

    beta_vals(i) = geometry_data(i).beta;

    condH_vals(i) = geometry_data(i).cond_H;

    iteration_vals(i) = geometry_data(i).iterations;

    form_error_vals(i) = geometry_data(i).form_error;

    sorm_error_vals(i) = geometry_data(i).sorm_error;

    topology_vals(i) = geometry_data(i).topology_index;

    anisotropy_vals(i) = geometry_data(i).anisotropy;

end

% =====================================
% VALIDITY MASKS
% =====================================

valid_gamma_vals = ...
    ~isnan(gamma_vals) & ...
    ~isnan(form_error_vals);

valid_topology = ...
    ~isnan(topology_vals) & ...
    ~isnan(form_error_vals);

valid_cond = ...
    ~isnan(condH_vals) & ...
    ~isnan(iteration_vals);

valid_aniso = ...
    ~isnan(anisotropy_vals) & ...
    ~isnan(sorm_error_vals);

% =====================================
% DEBUG INSPECTION
% =====================================

fprintf('\n');
fprintf('DEBUG INSPECTION\n');
fprintf('-----------------------------\n');

fprintf('N = %d\n', N);

fprintf('size(gamma_vals) = ');
disp(size(gamma_vals));

fprintf('First 10 gamma values:\n');
disp(gamma_vals(1:min(10,N)));

fprintf('First 10 FORM errors:\n');
disp(form_error_vals(1:min(10,N)));

fprintf('First 10 cond(H):\n');
disp(condH_vals(1:min(10,N)));

fprintf('First 10 iterations:\n');
disp(iteration_vals(1:min(10,N)));

% =====================================
% CORRELATIONS
% =====================================

analysis = struct();

% -------------------------------------
% GAMMA vs FORM ERROR
% -------------------------------------

x = gamma_vals(valid_gamma_vals);
y = form_error_vals(valid_gamma_vals);

if length(unique(x)) > 1 && ...
   length(unique(y)) > 1

    [R,p] = corrcoef(x,y);

    analysis.gamma_form_corr = R(1,2);
    analysis.gamma_form_p    = p(1,2);

else

    analysis.gamma_form_corr = NaN;
    analysis.gamma_form_p    = NaN;

end

% -------------------------------------
% GAMMA vs SORM ERROR
% -------------------------------------

x = gamma_vals(valid_gamma_vals);
y = sorm_error_vals(valid_gamma_vals);

valid = ~isnan(x) & ~isnan(y);

x = x(valid);
y = y(valid);

if length(unique(x)) > 1 && ...
   length(unique(y)) > 1

    [R,p] = corrcoef(x,y);

    analysis.gamma_sorm_corr = R(1,2);
    analysis.gamma_sorm_p    = p(1,2);

else

    analysis.gamma_sorm_corr = NaN;
    analysis.gamma_sorm_p    = NaN;

end

% -------------------------------------
% TOPOLOGY vs FORM ERROR
% -------------------------------------

x = topology_vals(valid_topology);
y = form_error_vals(valid_topology);

valid = ~isnan(x) & ~isnan(y);

x = x(valid);
y = y(valid);

if length(x) >= 2 && ...
   length(unique(x)) > 1 && ...
   length(unique(y)) > 1

    [R,p] = corrcoef(x,y);

    analysis.topology_form_corr = R(1,2);
    analysis.topology_form_p    = p(1,2);

else

    analysis.topology_form_corr = NaN;
    analysis.topology_form_p    = NaN;

end

% -------------------------------------
% CONDITIONING vs ITERATIONS
% -------------------------------------

x = condH_vals(valid_cond);
y = iteration_vals(valid_cond);

valid = ~isnan(x) & ~isnan(y);

x = x(valid);
y = y(valid);

if length(unique(x)) > 1 && ...
   length(unique(y)) > 1

    [R,p] = corrcoef(x,y);

    analysis.cond_iteration_corr = R(1,2);
    analysis.cond_iteration_p    = p(1,2);

else

    analysis.cond_iteration_corr = NaN;
    analysis.cond_iteration_p    = NaN;

end

% -------------------------------------
% ANISOTROPY vs SORM ERROR
% -------------------------------------

x = anisotropy_vals(valid_aniso);
y = sorm_error_vals(valid_aniso);

valid = ~isnan(x) & ~isnan(y);

x = x(valid);
y = y(valid);

if length(unique(x)) > 1 && ...
   length(unique(y)) > 1

    [R,p] = corrcoef(x,y);

    analysis.aniso_sorm_corr = R(1,2);
    analysis.aniso_sorm_p    = p(1,2);

else

    analysis.aniso_sorm_corr = NaN;
    analysis.aniso_sorm_p    = NaN;

end

% =====================================
% PRINT RESULTS
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('CORRELATION RESULTS\n');
fprintf('-------------------------------------\n');

fprintf('gamma vs FORM error      : %8.4f\n', ...
    analysis.gamma_form_corr);

fprintf('gamma vs SORM error      : %8.4f\n', ...
    analysis.gamma_sorm_corr);

fprintf('topology vs FORM error   : %8.4f\n', ...
    analysis.topology_form_corr);

fprintf('cond(H) vs iterations    : %8.4f\n', ...
    analysis.cond_iteration_corr);

fprintf('anisotropy vs SORM error : %8.4f\n', ...
    analysis.aniso_sorm_corr);

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/geometry_correlation_analysis.mat', ...
    'analysis');

end
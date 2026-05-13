% =====================================================
% FILE:
% results/blockG/fit_scaling_laws.m
%
% BLOCK G — G2
% Emergent Scaling Law Extraction Engine
%
% PURPOSE:
% Extracts generalized instability scaling laws
% from Blocks E and F.
%
% Produces:
% - dimensional scaling fits
% - topology escalation laws
% - spectral compression surfaces
% - critical beta surfaces
% - instability onset maps
% - collapse threshold contours
%
% =====================================================

function scaling = fit_scaling_laws()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK G — SCALING LAW EXTRACTION\n');
fprintf('=====================================\n');

% =====================================================
% OUTPUT DIRECTORY
% =====================================================

if ~exist('results/blockG','dir')
    mkdir('results/blockG');
end

if ~exist('results/blockG/figures','dir')
    mkdir('results/blockG/figures');
end

% =====================================================
% LOAD DATA
% =====================================================

fprintf('\nLoading datasets...\n');

S1 = load( ...
'results/blockF/high_dimensional/hd_rare_event_compression.mat');

S2 = load( ...
'results/blockF/high_dimensional/hd_instability_organization.mat');

S3 = load( ...
'results/blockF/high_dimensional/hd_unified_geometry_atlas.mat');

S4 = load( ...
'results/blockE/trajectory_descriptors.mat');

S5 = load( ...
'results/final/geometryDB_v2.mat');

R5 = S1.results;
critical_surface = S1.critical_surface;

R7 = S2.results;

atlas = S3.results;

descriptors = S4.descriptors;

geometryDB = S5.geometryDB;

fprintf('Datasets loaded.\n');

% =====================================================
% INITIALIZE OUTPUT
% =====================================================

scaling = struct();

% =====================================================
% =====================================================
% SECTION 1
% FORM COLLAPSE SCALING
% =====================================================
% =====================================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('FORM COLLAPSE SCALING\n');
fprintf('-------------------------------------\n');

dims = [R5.dim]';

form_error = [R5.form_error]';

valid = ...
    ~isnan(dims) & ...
    ~isnan(form_error) & ...
    form_error > 0;

dims_fit = dims(valid);
err_fit = form_error(valid);

% -------------------------------------
% POWER LAW FIT
% err = a*d^b
% -------------------------------------

P = polyfit(log(dims_fit), ...
            log(err_fit), 1);

b_power = P(1);

a_power = exp(P(2));

err_power = ...
    a_power * dims_fit.^b_power;

% -------------------------------------
% EXPONENTIAL SATURATION
% err = 1-exp(-a*d)
% -------------------------------------

sat_fun = @(a,x) ...
    1 - exp(-a*x);

obj_fun = @(a) ...
    sum( ...
    (err_fit - sat_fun(a,dims_fit)).^2);

a_exp = fminsearch(obj_fun,0.1);

err_exp = ...
    sat_fun(a_exp,dims_fit);

% -------------------------------------
% STORE
% -------------------------------------

scaling.form.power_a = a_power;
scaling.form.power_b = b_power;

scaling.form.exp_a = a_exp;

% -------------------------------------
% FIGURE
% -------------------------------------

figure;

scatter(dims_fit, ...
        err_fit, ...
        80, ...
        'filled');

hold on;

plot(dims_fit, ...
     err_power, ...
     'LineWidth',3);

plot(dims_fit, ...
     err_exp, ...
     'LineWidth',3);

xlabel('Dimension');

ylabel('FORM relative error');

title('Dimensional FORM Collapse Scaling');

legend( ...
    'Observed', ...
    'Power law', ...
    'Exponential saturation', ...
    'Location','best');

grid on;

saveas(gcf, ...
'results/blockG/figures/form_collapse_scaling.png');

fprintf('Power exponent      = %.4f\n', ...
    b_power);

fprintf('Exponential coeff   = %.4f\n', ...
    a_exp);

% =====================================================
% =====================================================
% SECTION 2
% MPP SCALING
% =====================================================
% =====================================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('MPP SCALING\n');
fprintf('-------------------------------------\n');

dims = [R5.dim]';

mpp = [R5.mpp_count]';

valid = ...
    ~isnan(dims) & ...
    ~isnan(mpp);

dims_mpp = dims(valid);
mpp_fit = mpp(valid);

P = polyfit(log(dims_mpp), ...
            log(mpp_fit),1);

eta = P(1);

a_mpp = exp(P(2));

mpp_model = ...
    a_mpp * dims_mpp.^eta;

scaling.mpp.a = a_mpp;
scaling.mpp.eta = eta;

figure;

scatter(dims_mpp, ...
        mpp_fit, ...
        80, ...
        'filled');

hold on;

plot(dims_mpp, ...
     mpp_model, ...
     'LineWidth',3);

xlabel('Dimension');

ylabel('MPP multiplicity');

title('MPP Fragmentation Scaling');

grid on;

saveas(gcf, ...
'results/blockG/figures/mpp_scaling.png');

fprintf('MPP exponent = %.4f\n', eta);

% =====================================================
% =====================================================
% SECTION 3
% SPECTRAL COLLAPSE SCALING
% =====================================================
% =====================================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('SPECTRAL COLLAPSE\n');
fprintf('-------------------------------------\n');

dims = [atlas.dim]';

rho = [atlas.rho]';

spectral = [atlas.spectral_ratio]';

valid = ...
    ~isnan(dims) & ...
    ~isnan(rho) & ...
    ~isnan(spectral);

dims_s = dims(valid);
rho_s = rho(valid);
spec_s = spectral(valid);

% -------------------------------------
% LOG SURFACE FIT
% log(S)=a+b*log(d)+c*log(rho)
% -------------------------------------

X = [ ...
    ones(length(dims_s),1), ...
    log(dims_s), ...
    log(rho_s + 1e-6)];

Y = log(spec_s + 1e-6);

coeff = X\Y;

a_spec = exp(coeff(1));

b_spec = coeff(2);

c_spec = coeff(3);

scaling.spectral.a = a_spec;
scaling.spectral.dim_exp = b_spec;
scaling.spectral.rho_exp = c_spec;

fprintf('Dimension exponent = %.4f\n', ...
    b_spec);

fprintf('Dependence exponent = %.4f\n', ...
    c_spec);

% -------------------------------------
% SURFACE FIGURE
% -------------------------------------

figure;

scatter3( ...
    dims_s, ...
    rho_s, ...
    spec_s, ...
    80, ...
    spec_s, ...
    'filled');

xlabel('Dimension');

ylabel('\rho');

zlabel('Spectral ratio');

title('Spectral Collapse Surface');

grid on;
view(45,30);

saveas(gcf, ...
'results/blockG/figures/spectral_surface.png');

% =====================================================
% =====================================================
% SECTION 4
% CRITICAL BETA SURFACE
% =====================================================
% =====================================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('CRITICAL BETA SURFACE\n');
fprintf('-------------------------------------\n');

dim_beta = ...
    [critical_surface.dim];

beta_crit = ...
    [critical_surface.beta_critical];

valid = ~isnan(beta_crit);

dim_beta = dim_beta(valid);
beta_crit = beta_crit(valid);

P = polyfit(log(dim_beta), ...
            log(beta_crit),1);

beta_exp = P(1);

beta_coeff = exp(P(2));

beta_model = ...
    beta_coeff * dim_beta.^beta_exp;

scaling.beta.coeff = beta_coeff;
scaling.beta.exponent = beta_exp;

figure;

scatter(dim_beta, ...
        beta_crit, ...
        100, ...
        'filled');

hold on;

plot(dim_beta, ...
     beta_model, ...
     'LineWidth',3);

xlabel('Dimension');

ylabel('\beta_c');

title('Critical Rare-Event Surface');

grid on;

saveas(gcf, ...
'results/blockG/figures/critical_beta_surface.png');

fprintf('Critical beta exponent = %.4f\n', ...
    beta_exp);

% =====================================================
% =====================================================
% SECTION 5
% INSTABILITY ONSET MAP
% =====================================================
% =====================================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('INSTABILITY ONSET MAP\n');
fprintf('-------------------------------------\n');

dims = [R7.dim];

beta = [R7.beta_target];

collapse = [R7.collapse_potential];

figure;

scatter3( ...
    dims, ...
    beta, ...
    collapse, ...
    120, ...
    collapse, ...
    'filled');

xlabel('Dimension');

ylabel('\beta');

zlabel('\Psi');

title('Instability Onset Surface');

grid on;
view(45,30);

saveas(gcf, ...
'results/blockG/figures/instability_onset_surface.png');

% =====================================================
% =====================================================
% SECTION 6
% COLLAPSE THRESHOLD CONTOURS
% =====================================================
% =====================================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('COLLAPSE THRESHOLDS\n');
fprintf('-------------------------------------\n');

d_unique = unique(dims);

b_unique = unique(beta);

[DD,BB] = meshgrid(d_unique,b_unique);

ZZ = NaN(size(DD));

for i = 1:numel(DD)

    idx = ...
        find( ...
        [R7.dim] == DD(i) & ...
        [R7.beta_target] == BB(i), ...
        1);

    if ~isempty(idx)

        ZZ(i) = ...
            R7(idx).collapse_potential;

    end

end

figure;

contourf( ...
    DD, ...
    BB, ...
    ZZ, ...
    20);

colorbar;

xlabel('Dimension');

ylabel('\beta');

title('Collapse Threshold Contours');

grid on;

saveas(gcf, ...
'results/blockG/figures/collapse_thresholds.png');

% =====================================================
% =====================================================
% SECTION 7
% DYNAMIC TRAJECTORY SCALING
% =====================================================
% =====================================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('DYNAMIC TRAJECTORY SCALING\n');
fprintf('-------------------------------------\n');

traj_length = [];

instability = [];

for i = 1:length(descriptors)

    D = descriptors{i};

    traj_length(end+1) = ...
        D.trajectory_length;

    instability(end+1) = ...
        D.max_instability;

end

traj_length = traj_length(:);
instability = instability(:);

% -------------------------------------
% REMOVE INVALID VALUES
% -------------------------------------

valid = ...
    ~isnan(traj_length) & ...
    ~isnan(instability) & ...
    traj_length > 0 & ...
    instability > 0;

traj_fit = traj_length(valid);
inst_fit = instability(valid);

% -------------------------------------
% SAFETY
% -------------------------------------

if length(traj_fit) >= 2

    P = polyfit( ...
        log(traj_fit), ...
        log(inst_fit), ...
        1);

    traj_exp = P(1);

    traj_coeff = exp(P(2));

else

    traj_exp = NaN;

    traj_coeff = NaN;

end

scaling.dynamic.coeff = traj_coeff;
scaling.dynamic.exponent = traj_exp;

figure;

scatter( ...
    traj_fit, ...
    inst_fit, ...
    120, ...
    'filled');

hold on;

if ~isnan(traj_exp)

    xfit = linspace( ...
        min(traj_fit), ...
        max(traj_fit), ...
        100);

    yfit = ...
        traj_coeff * xfit.^traj_exp;

    plot( ...
        xfit, ...
        yfit, ...
        'LineWidth',3);

end

xlabel('Trajectory length');

ylabel('Instability');

title('Dynamic Instability Scaling');

grid on;

saveas(gcf, ...
'results/blockG/figures/dynamic_scaling.png');

fprintf('Dynamic scaling exponent = %.4f\n', ...
    traj_exp);

% =====================================================
% SAVE
% =====================================================

save( ...
'results/blockG/scaling_laws.mat', ...
'scaling');

fprintf('\n');
fprintf('=====================================\n');
fprintf('SCALING LAW EXTRACTION COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved:\n');

fprintf('results/blockG/scaling_laws.mat\n');

fprintf('\nFigures saved to:\n');

fprintf('results/blockG/figures/\n');

end
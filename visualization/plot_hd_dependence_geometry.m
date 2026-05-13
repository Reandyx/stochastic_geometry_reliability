function plot_hd_dependence_geometry()

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('F6 — HD DEPENDENCE GEOMETRY PLOTS\n');
fprintf('=====================================\n');

% =====================================
% LOAD
% =====================================

S = load( ...
    'results/blockF/high_dimensional/hd_dependence_geometry.mat');

results = S.results;

% =====================================
% OUTPUT DIRECTORY
% =====================================

save_dir = ...
    'results/blockF/high_dimensional/figures';

if ~exist(save_dir,'dir')

    mkdir(save_dir);

end

% =====================================
% EXTRACT
% =====================================

copulas = unique({results.copula});

dims = unique([results.dim]);

rho_values = unique([results.rho]);

for cidx = 1:length(copulas)

    copula_type = copulas{cidx};

    idx_c = strcmpi({results.copula}, copula_type);

    Rc = results(idx_c);

    Nd = length(dims);

    Nr = length(rho_values);

    TOPOLOGY   = NaN(Nd,Nr);
    ERROR      = NaN(Nd,Nr);
    MIGRATION  = NaN(Nd,Nr);
    ANISO      = NaN(Nd,Nr);
    SPECTRAL   = NaN(Nd,Nr);
    ENTROPY    = NaN(Nd,Nr);
    CONDH      = NaN(Nd,Nr);
    DEFORM     = NaN(Nd,Nr);
    MPPCOUNT   = NaN(Nd,Nr);
    CONVERGED  = NaN(Nd,Nr);

    for i = 1:length(Rc)

        d = Rc(i).dim;

        rho = Rc(i).rho;

        id = find(dims == d);

        ir = find(abs(rho_values-rho) < 1e-12);

        TOPOLOGY(id,ir) = ...
            Rc(i).topology_value;

        ERROR(id,ir) = ...
            Rc(i).form_error;

        MIGRATION(id,ir) = ...
            Rc(i).centroid_migration;

        ANISO(id,ir) = ...
            Rc(i).occupancy_anisotropy;

        SPECTRAL(id,ir) = ...
            Rc(i).spectral_ratio;

        ENTROPY(id,ir) = ...
            Rc(i).occupancy_entropy;

        CONDH(id,ir) = ...
            Rc(i).cond_H;

        DEFORM(id,ir) = ...
            Rc(i).dependence_deformation;

        MPPCOUNT(id,ir) = ...
            Rc(i).mpp_count;

        CONVERGED(id,ir) = ...
            Rc(i).converged;

    end

    [R,D] = meshgrid(rho_values,dims);

    % =====================================
    % FIGURE 1
    % TOPOLOGY DEFORMATION
    % =====================================

    figure;

    surf(R,D,TOPOLOGY);

    xlabel('\rho');

    ylabel('Dimension');

    zlabel('Topology Index');

    title(sprintf( ...
        '%s Copula Geometry Deformation', ...
        upper(copula_type)));

    grid on;

    saveas(gcf, ...
        fullfile(save_dir, ...
        sprintf('figF6_topology_%s.png', ...
        copula_type)));

    % =====================================
    % FIGURE 2
    % DEPENDENCE INSTABILITY
    % =====================================

    figure;

    surf(R,D,ERROR);

    xlabel('\rho');

    ylabel('Dimension');

    zlabel('FORM Error');

    title(sprintf( ...
        '%s Dependence Instability Surface', ...
        upper(copula_type)));

    grid on;

    saveas(gcf, ...
        fullfile(save_dir, ...
        sprintf('figF6_error_%s.png', ...
        copula_type)));

    % =====================================
    % FIGURE 3
    % CENTROID MIGRATION
    % =====================================

    figure;

    surf(R,D,MIGRATION);

    xlabel('\rho');

    ylabel('Dimension');

    zlabel('Migration');

    title(sprintf( ...
        '%s Geometry Transport Surface', ...
        upper(copula_type)));

    grid on;

    saveas(gcf, ...
        fullfile(save_dir, ...
        sprintf('figF6_transport_%s.png', ...
        copula_type)));

    % =====================================
    % FIGURE 4
    % ANISOTROPY
    % =====================================

    figure;

    surf(R,D,ANISO);

    xlabel('\rho');

    ylabel('Dimension');

    zlabel('Anisotropy');

    title(sprintf( ...
        '%s Occupancy Anisotropy', ...
        upper(copula_type)));

    grid on;

    saveas(gcf, ...
        fullfile(save_dir, ...
        sprintf('figF6_anisotropy_%s.png', ...
        copula_type)));

    % =====================================
    % FIGURE 5
    % SPECTRAL COLLAPSE
    % =====================================

    figure;

    surf(R,D,SPECTRAL);

    set(gca,'ZScale','log');

    xlabel('\rho');

    ylabel('Dimension');

    zlabel('Spectral Ratio');

    title(sprintf( ...
        '%s Spectral Collapse', ...
        upper(copula_type)));

    grid on;

    saveas(gcf, ...
        fullfile(save_dir, ...
        sprintf('figF6_spectral_%s.png', ...
        copula_type)));

    % =====================================
    % FIGURE 6
    % DEFORMATION FIELD
    % =====================================

    figure;

    surf(R,D,DEFORM);

    xlabel('\rho');

    ylabel('Dimension');

    zlabel('Dependence Deformation');

    title(sprintf( ...
        '%s Dependence Deformation Field', ...
        upper(copula_type)));

    grid on;

    saveas(gcf, ...
        fullfile(save_dir, ...
        sprintf('figF6_deformation_%s.png', ...
        copula_type)));

    % =====================================
    % FIGURE 7
    % UNIFIED ATLAS
    % =====================================

    figure;

    scatter3( ...
        TOPOLOGY(:), ...
        ANISO(:), ...
        ERROR(:), ...
        140, ...
        R(:), ...
        'filled');

    xlabel('Topology');

    ylabel('Anisotropy');

    zlabel('FORM Error');

    title(sprintf( ...
        '%s Dependence–Instability Atlas', ...
        upper(copula_type)));

    colorbar;

    grid on;

    saveas(gcf, ...
        fullfile(save_dir, ...
        sprintf('figF6_atlas_%s.png', ...
        copula_type)));

end

fprintf('\n');
fprintf('=====================================\n');
fprintf('F6 PLOTS COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved figures:\n');
fprintf('%s\n', save_dir);

end


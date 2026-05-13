function plot_hd_instability_organization()

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('F7 — HD INSTABILITY PLOTS\n');
fprintf('=====================================\n');

% =====================================
% LOAD
% =====================================

S = load( ...
    'results/blockF/high_dimensional/hd_instability_organization.mat');

results = S.results;

% =====================================
% EXTRACT
% =====================================

dims = unique([results.dim]);

betas = unique([results.beta_target]);

Nd = length(dims);

Nb = length(betas);

CAT = NaN(Nd,Nb);

PREC = NaN(Nd,Nb);

GEOM = NaN(Nd,Nb);

BASIN = NaN(Nd,Nb);

COND = NaN(Nd,Nb);

FORMERR = NaN(Nd,Nb);

CONV = NaN(Nd,Nb);

CPOT = NaN(Nd,Nb);

BDIST = NaN(Nd,Nb);

BOUNDARY = NaN(Nd,Nb);

for i = 1:length(results)

    d = results(i).dim;

    b = results(i).beta_target;

    id = find(dims == d);

    ib = find(betas == b);

    if isfield(results(i),'catastrophic_index')

        CAT(id,ib) = ...
            results(i).catastrophic_index;

    end

    if isfield(results(i),'precursor_intensity')

        PREC(id,ib) = ...
            results(i).precursor_intensity;

    end

    if isfield(results(i),'geometric_escalation')

        GEOM(id,ib) = ...
            results(i).geometric_escalation;

    end

    if isfield(results(i),'instability_basin')

        BASIN(id,ib) = ...
            results(i).instability_basin;

    end

    if isfield(results(i),'conditioning_escalation')

        COND(id,ib) = ...
            results(i).conditioning_escalation;

    end

    if isfield(results(i),'form_error')

        FORMERR(id,ib) = ...
            results(i).form_error;

    end

    if isfield(results(i),'converged')

        CONV(id,ib) = ...
            results(i).converged;

    end

    if isfield(results(i),'collapse_potential')

        CPOT(id,ib) = ...
            results(i).collapse_potential;

    end

    if isfield(results(i),'boundary_distance')

        BDIST(id,ib) = ...
            results(i).boundary_distance;

    end

    if isfield(results(i),'collapse_boundary')

        BOUNDARY(id,ib) = ...
            results(i).collapse_boundary;

    end

end

[B,D] = meshgrid(betas,dims);

% =====================================
% OUTPUT DIRECTORY
% =====================================

save_dir = ...
    'results/blockF/high_dimensional/figures';

if ~exist(save_dir,'dir')

    mkdir(save_dir);

end

% =====================================
% FIGURE 1
% CATASTROPHIC INDEX
% =====================================

figure;

surf(B,D,CAT);

xlabel('\beta');

ylabel('Dimension');

zlabel('Catastrophic Index');

title('Catastrophic Instability Surface');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF7_catastrophic_surface.png'));

% =====================================
% FIGURE 2
% PRECURSOR INTENSITY
% =====================================

figure;

surf(B,D,PREC);

xlabel('\beta');

ylabel('Dimension');

zlabel('Precursor Intensity');

title('Instability Precursor Surface');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF7_precursor_surface.png'));

% =====================================
% FIGURE 3
% GEOMETRIC ESCALATION
% =====================================

figure;

surf(B,D,GEOM);

xlabel('\beta');

ylabel('Dimension');

zlabel('Geometric Escalation');

title('Geometric Escalation Surface');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF7_geometric_escalation.png'));

% =====================================
% FIGURE 4
% INSTABILITY BASIN
% =====================================

figure;

surf(B,D,BASIN);

xlabel('\beta');

ylabel('Dimension');

zlabel('Instability Basin');

title('Instability Basin Organization');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF7_instability_basin.png'));

% =====================================
% FIGURE 5
% CONDITIONING
% =====================================

figure;

surf(B,D,COND);

xlabel('\beta');

ylabel('Dimension');

zlabel('Conditioning Escalation');

title('Conditioning Escalation Surface');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF7_conditioning_surface.png'));

% =====================================
% FIGURE 6
% COLLAPSE POTENTIAL SURFACE
% =====================================

figure;

surf(B,D,CPOT);

xlabel('\beta');

ylabel('Dimension');

zlabel('Collapse Potential');

title('Collapse Boundary Surface');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF7_collapse_potential_surface.png'));

% =====================================
% FIGURE 7
% BOUNDARY DISTANCE
% =====================================

figure;

surf(B,D,BDIST);

xlabel('\beta');

ylabel('Dimension');

zlabel('Boundary Distance');

title('Collapse Boundary Distance');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF7_boundary_distance.png'));

% =====================================
% FIGURE 8
% COLLAPSE BOUNDARY MAP
% =====================================

figure;

imagesc(betas,dims,BOUNDARY);

axis xy;

colorbar;

xlabel('\beta');

ylabel('Dimension');

title('Collapse Boundary Map');

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF7_collapse_boundary_map.png'));

% =====================================
% FIGURE 9
% PHASE MAP
% =====================================

PHASE = zeros(size(CAT));

for i = 1:Nd

    for j = 1:Nb

        if CPOT(i,j) < 1

            PHASE(i,j) = 1;

        elseif CPOT(i,j) < 2

            PHASE(i,j) = 2;

        elseif CPOT(i,j) < 3.5

            PHASE(i,j) = 3;

        else

            PHASE(i,j) = 4;

        end

    end

end

figure;

imagesc(betas,dims,PHASE);

axis xy;

colorbar;

xlabel('\beta');

ylabel('Dimension');

title('Instability Phase Transition Map');

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF7_phase_map.png'));

% =====================================
% FIGURE 10
% UNIFIED ATLAS
% =====================================

figure;

scatter3( ...
    CPOT(:), ...
    GEOM(:), ...
    PREC(:), ...
    140, ...
    D(:), ...
    'filled');

xlabel('Collapse Potential');

ylabel('Geometric Escalation');

zlabel('Precursor Intensity');

title('Unified Collapse Boundary Atlas');

colorbar;

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF7_unified_atlas.png'));

fprintf('\n');
fprintf('=====================================\n');
fprintf('F7 PLOTS COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved figures:\n');
fprintf('%s\n', save_dir);

end
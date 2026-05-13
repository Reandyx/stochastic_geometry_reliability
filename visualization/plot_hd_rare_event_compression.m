function plot_hd_rare_event_compression()

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('F5 — HD RARE-EVENT COMPRESSION PLOTS\n');
fprintf('=====================================\n');

% =====================================
% LOAD
% =====================================

S = load( ...
    'results/blockF/high_dimensional/hd_rare_event_compression.mat');

results = S.results;

critical_surface = S.critical_surface;

N = length(results);

% =====================================
% EXTRACT
% =====================================

dims = unique([results.dim]);

betas = unique([results.beta_target]);

Nd = length(dims);

Nb = length(betas);

FORM_ERR   = NaN(Nd,Nb);
MULTI_ERR  = NaN(Nd,Nb);
CONDH      = NaN(Nd,Nb);
MPP_ENT    = NaN(Nd,Nb);
TOPOLOGY   = NaN(Nd,Nb);
CONVERGED  = NaN(Nd,Nb);
PSI        = NaN(Nd,Nb);

for i = 1:N

    d = results(i).dim;

    b = results(i).beta_target;

    id = find(dims == d);

    ib = find(betas == b);

    FORM_ERR(id,ib) = ...
        results(i).form_error;

    MULTI_ERR(id,ib) = ...
        results(i).multi_error;

    CONDH(id,ib) = ...
        results(i).cond_H;

    MPP_ENT(id,ib) = ...
        results(i).mpp_entropy;

    CONVERGED(id,ib) = ...
        results(i).converged;

    PSI(id,ib) = ...
        results(i).psi_instability;

    topo = results(i).topology;

    if isstruct(topo)

        TOPOLOGY(id,ib) = ...
            topo.topology_index;

    else

        TOPOLOGY(id,ib) = topo;

    end

end

% =====================================
% OUTPUT DIRECTORY
% =====================================

save_dir = ...
    'results/blockF/high_dimensional/figures';

if ~exist(save_dir,'dir')

    mkdir(save_dir);

end

[B,D] = meshgrid(betas,dims);

% =====================================
% FIGURE 1
% FORM ERROR SURFACE
% =====================================

figure;

surf(B,D,FORM_ERR,'EdgeColor','none');

view(135,30);

xlabel('\beta');

ylabel('Dimension');

zlabel('FORM Error');

title('Rare-Event Compression Surface');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF5_form_error_surface.png'));

% =====================================
% FIGURE 2
% MULTIPOINT ERROR
% =====================================

figure;

surf(B,D,MULTI_ERR);

xlabel('\beta');

ylabel('Dimension');

zlabel('MULTIPOINT Error');

title('Multipoint Compression Surface');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF5_multi_error_surface.png'));

% =====================================
% FIGURE 3
% CONDITIONING
% =====================================

figure;

surf(B,D,CONDH);

set(gca,'ZScale','log');

xlabel('\beta');

ylabel('Dimension');

zlabel('cond(H)');

title('Conditioning Blow-Up Surface');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF5_conditioning_surface.png'));

% =====================================
% FIGURE 4
% MPP ENTROPY
% =====================================

figure;

surf(B,D,MPP_ENT);

xlabel('\beta');

ylabel('Dimension');

zlabel('MPP Entropy');

title('MPP Entropy Compression');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF5_mpp_entropy_surface.png'));

% =====================================
% FIGURE 5
% TOPOLOGY
% =====================================

figure;

surf(B,D,TOPOLOGY);

xlabel('\beta');

ylabel('Dimension');

zlabel('Topology Index');

title('Topology Escalation Surface');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF5_topology_surface.png'));

% =====================================
% FIGURE 7
% UNIFIED ATLAS
% =====================================

figure;

scatter3( ...
    CONDH(:), ...
    TOPOLOGY(:), ...
    PSI(:), ...
    120, ...
    PSI(:), ...
    'filled');

set(gca,'XScale','log');

xlabel('cond(H)');

ylabel('Topology Index');

zlabel('psi Instability');

title('Unified Rare-Event Compression Atlas');

colorbar;

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF5_unified_atlas.png'));

% =====================================
% FIGURE 8
% CRITICAL BETA SURFACE
% =====================================

crit_dims = [critical_surface.dim];

crit_beta = [critical_surface.beta_critical];

psi_peak = zeros(size(crit_dims));

for k = 1:length(crit_dims)

    idx = [results.dim] == crit_dims(k);

    psi_peak(k) = ...
        max([results(idx).psi_instability]);

end

figure;

scatter( ...
    crit_dims, ...
    crit_beta, ...
    220, ...
    psi_peak, ...
    'filled');

xlabel('Dimension');

ylabel('\beta_{critical}');

title('Critical Instability Onset Surface');

cb = colorbar;

ylabel(cb,'Peak \psi Instability');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF5_critical_beta_surface.png'));

% =====================================
% FIGURE 9
% INSTABILITY FUNCTIONAL
% =====================================

figure;

surf(B,D,PSI);

xlabel('\beta');

ylabel('Dimension');

zlabel('\Psi');

title('Compression Instability Functional');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF5_instability_functional.png'));

% =====================================
% FIGURE 10
% REGIME MAP
% =====================================

REGIME = zeros(Nd,Nb);

for i = 1:N

    d = results(i).dim;

    b = results(i).beta_target;

    id = find(dims == d);

    ib = find(betas == b);

    r = results(i).regime;

    switch r

        case 'STABLE'
            REGIME(id,ib) = 1;

        case 'COMPRESSED'
            REGIME(id,ib) = 2;

        case 'PRECURSOR'
            REGIME(id,ib) = 3;

        case 'COLLAPSE'
            REGIME(id,ib) = 4;

    end

end

figure;

imagesc(betas,dims,REGIME);

axis xy;

xlabel('\beta');

ylabel('Dimension');

title('Rare-Event Compression Regime Map');

colorbar;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF5_regime_map.png'));

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('F5 PLOTS COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved figures:\n');
fprintf('%s\n', save_dir);

end
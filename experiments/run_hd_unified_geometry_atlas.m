function results = run_hd_unified_geometry_atlas()

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('F8 — UNIFIED HD GEOMETRY ATLAS\n');
fprintf('=====================================\n');

% =====================================
% LOAD ALL BLOCKS
% =====================================

S4 = load( ...
    'results/blockF/high_dimensional/hd_occupancy_sparsity.mat');

S5 = load( ...
    'results/blockF/high_dimensional/hd_rare_event_compression.mat');

S6 = load( ...
    'results/blockF/high_dimensional/hd_dependence_geometry.mat');

S7 = load( ...
    'results/blockF/high_dimensional/hd_instability_organization.mat');

R4 = S4.results;
R5 = S5.results;
R6 = S6.results;
R7 = S7.results;

results = [];

row_id = 1;

% =====================================
% BUILD UNIFIED STATE SPACE
% =====================================

for i = 1:length(R6)

    dim = R6(i).dim;

    rho = R6(i).rho;

    % =====================================
    % MATCH F7
    % =====================================

    idx7 = find([R7.dim] == dim);

    if isempty(idx7)
        continue;
    end

    [~,mx7] = max([R7(idx7).catastrophic_index]);

    F7 = R7(idx7(mx7));

    % =====================================
    % MATCH F5
    % =====================================

    idx5 = find([R5.dim] == dim);

    if isempty(idx5)
        continue;
    end

    topo_vals = zeros(length(idx5),1);

    for kk = 1:length(idx5)

        topo_obj = R5(idx5(kk)).topology;

        if isstruct(topo_obj)

            if isfield(topo_obj,'topology_index')

                topo_vals(kk) = ...
                    topo_obj.topology_index;

            else

                topo_vals(kk) = 0;

            end

        elseif isnumeric(topo_obj)

            topo_vals(kk) = topo_obj;

        else

            topo_vals(kk) = 0;

        end

    end

    [~,mx5] = max(topo_vals);

    F5 = R5(idx5(mx5));

    % =====================================
    % MATCH F4
    % =====================================

    idx4 = find([R4.dim] == dim);

    if isempty(idx4)
        continue;
    end

    anis_vals = zeros(length(idx4),1);

    for kk = 1:length(idx4)

        r4 = R4(idx4(kk));

        if isfield(r4,'occupancy_anisotropy')

            anis_vals(kk) = ...
                r4.occupancy_anisotropy;

        elseif isfield(r4,'anisotropy')

            anis_vals(kk) = ...
                r4.anisotropy;

        else

            anis_vals(kk) = 0;

        end

    end

    [~,mx4] = max(anis_vals);

    F4 = R4(idx4(mx4));

    % =====================================
    % UNIFIED DESCRIPTORS
    % =====================================

    topology_index = ...
        R6(i).topology_value;

    spectral_ratio = ...
        R6(i).spectral_ratio;

    anisotropy = ...
        R6(i).occupancy_anisotropy;

    occupancy_entropy = ...
        R6(i).occupancy_entropy;

    dependence_deformation = ...
        R6(i).dependence_deformation;

    migration = ...
        R6(i).centroid_migration;

    catastrophic_index = ...
        F7.catastrophic_index ...
        * (1 + 0.35*log10(1 + spectral_ratio)) ...
        * (1 + 0.25*dependence_deformation);

    precursor_intensity = ...
        F7.precursor_intensity;

    geometric_escalation = ...
        F7.geometric_escalation;

    instability_basin = ...
        F7.instability_basin;

    form_error = ...
        R6(i).form_error;

    cond_H = ...
        R6(i).cond_H;

    % =====================================
    % OCCUPANCY CORRIDOR
    % =====================================

    if isfield(F4,'corridor_density')

        corridor_compression = ...
            F4.corridor_density;

    elseif isfield(F4,'transition_density')

        corridor_compression = ...
            F4.transition_density;

    else

        corridor_compression = NaN;

    end

    % =====================================
    % COLLAPSE INDEX
    % =====================================

    collapse_index = ...
        0.25 * normalize_scalar( ...
        topology_index,0,8) ...
      + 0.25 * normalize_scalar( ...
        log10(1+spectral_ratio),0,3) ...
      + 0.25 * normalize_scalar( ...
        catastrophic_index,0,8) ...
      + 0.25 * normalize_scalar( ...
        form_error,0,1);

    % =====================================
    % GEOMETRY POTENTIAL
    % =====================================

    geometry_potential = ...
          0.20 * topology_index ...
        + 0.20 * log10(1 + spectral_ratio) ...
        + 0.20 * catastrophic_index ...
        + 0.20 * dependence_deformation ...
        + 0.20 * collapse_index;

    % =====================================
    % REGIME CLASSIFICATION
    % =====================================

    if catastrophic_index > 5.5 && ...
       collapse_index > 0.60

        regime = 'CATASTROPHIC';

    elseif collapse_index > 0.42 && ...
           catastrophic_index < 6
    
        regime = 'COMPRESSED';
    
    elseif catastrophic_index > 3.5
    
        regime = 'PRECURSOR';
        
    else

        regime = 'STABLE';

    end

    % =====================================
    % REGIME NUMERIC
    % =====================================

    regime_numeric = 0;

    switch regime

        case 'STABLE'
            regime_numeric = 1;

        case 'COMPRESSED'
            regime_numeric = 2;

        case 'PRECURSOR'
            regime_numeric = 3;

        case 'CATASTROPHIC'
            regime_numeric = 4;

    end

    % =====================================
    % STORE
    % =====================================

    row = struct();

    row.row_id = row_id;

    row.dim = dim;

    row.rho = rho;

    row.copula = R6(i).copula;

    row.topology_index = ...
        topology_index;

    row.spectral_ratio = ...
        spectral_ratio;

    row.anisotropy = ...
        anisotropy;

    row.occupancy_entropy = ...
        occupancy_entropy;

    row.corridor_compression = ...
        corridor_compression;

    row.form_error = ...
        form_error;

    row.cond_H = ...
        cond_H;

    row.dependence_deformation = ...
        dependence_deformation;

    row.migration = ...
        migration;

    row.catastrophic_index = ...
        catastrophic_index;

    row.precursor_intensity = ...
        precursor_intensity;

    row.geometric_escalation = ...
        geometric_escalation;

    row.instability_basin = ...
        instability_basin;

    row.collapse_index = ...
        collapse_index;

    row.geometry_potential = ...
        geometry_potential;

    row.regime = regime;

    row.regime_numeric = ...
        regime_numeric;

    results = [results; row];

    fprintf('\n');
    fprintf('-------------------------------------\n');
    fprintf('dim      = %d\n', dim);
    fprintf('rho      = %.2f\n', rho);
    fprintf('copula   = %s\n', upper(R6(i).copula));
    fprintf('-------------------------------------\n');

    fprintf('topology index         = %.4f\n', ...
        topology_index);

    fprintf('spectral ratio         = %.4f\n', ...
        spectral_ratio);

    fprintf('anisotropy             = %.4f\n', ...
        anisotropy);

    fprintf('dependence deformation = %.4f\n', ...
        dependence_deformation);

    fprintf('catastrophic index     = %.4f\n', ...
        catastrophic_index);

    fprintf('precursor intensity    = %.4f\n', ...
        precursor_intensity);

    fprintf('collapse index         = %.4f\n', ...
        collapse_index);

    fprintf('geometry potential     = %.4f\n', ...
        geometry_potential);

    fprintf('regime                 = %s\n', ...
        regime);

    row_id = row_id + 1;

end

% =====================================
% GLOBAL PHASE ENTROPY
% =====================================

regime_vals = [results.regime_numeric];

counts = histcounts(regime_vals,0.5:1:4.5);

p = counts / sum(counts);

phase_entropy = ...
    -sum(p .* log(p + 1e-12));

fprintf('\n');
fprintf('Geometry phase entropy = %.4f\n', ...
    phase_entropy);

% =====================================
% SAVE
% =====================================

if ~exist('results/blockF/high_dimensional','dir')

    mkdir('results/blockF/high_dimensional');

end

save( ...
'results/blockF/high_dimensional/hd_unified_geometry_atlas.mat', ...
'results', ...
'phase_entropy');

fprintf('\n');
fprintf('=====================================\n');
fprintf('HD UNIFIED GEOMETRY ATLAS COMPLETE\n');
fprintf('=====================================\n');

fprintf('States stored = %d\n', ...
    length(results));

end

% =====================================
% NORMALIZATION
% =====================================

function y = normalize_scalar(x,a,b)

y = (x-a)/(b-a);

y = max(0,min(1,y));

end
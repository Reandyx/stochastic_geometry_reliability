function occupancy = compute_geometry_occupancy()
% COMPUTE_GEOMETRY_OCCUPANCY
%
% Block D:
% Geometry-state occupancy analysis
%
% Constructs:
% - occupancy density fields
% - transition landscapes
% - catastrophic occupancy maps
% - regime occupancy structure
%
% Output:
% results/final/geometry_occupancy.mat

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK D — GEOMETRY OCCUPANCY\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATABASE
% =====================================

S = load('results/final/blockD_geometryDB.mat');

geometryDB = S.geometryDB;

fprintf('Loaded geometry states: %d\n', ...
    length(geometryDB));

% =====================================
% EXTRACT VARIABLES
% =====================================

gamma = [geometryDB.gamma_max]';

topology = [geometryDB.topology_index]';

form_error = [geometryDB.form_error]';

transition = [geometryDB.transition_score]';

feasibility = [geometryDB.feasibility_index]';

regime_id = [geometryDB.regime_id]';

catastrophic = [geometryDB.is_catastrophic]';

% =====================================
% CLEAN DATA
% =====================================

topology(isnan(topology)) = 0;

valid = ...
    ~isnan(gamma) & ...
    ~isnan(topology);

gamma = gamma(valid);

topology = topology(valid);

form_error = form_error(valid);

transition = transition(valid);

feasibility = feasibility(valid);

regime_id = regime_id(valid);

catastrophic = catastrophic(valid);

% =====================================
% PHASE-SPACE GRID
% =====================================

Ng = 120;

gamma_grid = linspace( ...
    min(gamma), ...
    max(gamma), ...
    Ng);

topology_grid = linspace( ...
    min(topology), ...
    max(topology), ...
    Ng);

[GG, TT] = meshgrid( ...
    gamma_grid, ...
    topology_grid);

grid_points = [GG(:), TT(:)];

sample_points = [gamma topology];

% =====================================
% OCCUPANCY DENSITY
% =====================================

fprintf('\n');
fprintf('Computing occupancy density...\n');

density = ksdensity( ...
    sample_points, ...
    grid_points, ...
    'Function', 'pdf');

density_map = reshape( ...
    density, ...
    size(GG));

% =====================================
% TRANSITION FIELD
% =====================================

fprintf('Computing transition field...\n');

transition_interp = scatteredInterpolant( ...
    gamma, ...
    topology, ...
    transition, ...
    'natural', ...
    'nearest');

transition_map = transition_interp(GG, TT);

% =====================================
% FORM ERROR FIELD
% =====================================

fprintf('Computing validity degradation field...\n');

error_interp = scatteredInterpolant( ...
    gamma, ...
    topology, ...
    form_error, ...
    'natural', ...
    'nearest');

error_map = error_interp(GG, TT);

% =====================================
% FEASIBILITY FIELD
% =====================================

fprintf('Computing feasibility landscape...\n');

feas_interp = scatteredInterpolant( ...
    gamma, ...
    topology, ...
    feasibility, ...
    'natural', ...
    'nearest');

feasibility_map = feas_interp(GG, TT);

% =====================================
% CATASTROPHIC OCCUPANCY
% =====================================

fprintf('Computing catastrophic occupancy...\n');

idx_cat = catastrophic == 1;

if sum(idx_cat) >= 3

    cat_density = ksdensity( ...
        [gamma(idx_cat), topology(idx_cat)], ...
        grid_points, ...
        'Function', 'pdf');

    catastrophic_map = reshape( ...
        cat_density, ...
        size(GG));

else

    catastrophic_map = zeros(size(GG));

end

% =====================================
% REGIME OCCUPANCY FIELDS
% =====================================

fprintf('Computing regime occupancy fields...\n');

regime_maps = struct();

for r = 1:4

    idx_r = regime_id == r;

    if sum(idx_r) < 3

        regime_maps(r).density = ...
            zeros(size(GG));

        continue;

    end

    regime_density = ksdensity( ...
        [gamma(idx_r), topology(idx_r)], ...
        grid_points, ...
        'Function', 'pdf');

    regime_maps(r).density = reshape( ...
        regime_density, ...
        size(GG));

end

% =====================================
% TRANSITION CORRIDOR FIELD
% =====================================

fprintf('Computing transition corridor structure...\n');

transition_corridor = ...
    density_map .* transition_map;

% =====================================
% INSTABILITY FIELD
% =====================================

instability_field = ...
    catastrophic_map .* error_map;

% =====================================
% OCCUPANCY STRUCTURE METRICS
% =====================================

fprintf('Extracting occupancy metrics...\n');

occupancy = struct();

occupancy.gamma_grid = gamma_grid;

occupancy.topology_grid = topology_grid;

occupancy.GG = GG;

occupancy.TT = TT;

occupancy.density_map = density_map;

occupancy.transition_map = transition_map;

occupancy.error_map = error_map;

occupancy.feasibility_map = feasibility_map;

occupancy.catastrophic_map = catastrophic_map;

occupancy.transition_corridor = ...
    transition_corridor;

occupancy.instability_field = ...
    instability_field;

occupancy.regime_maps = regime_maps;

% =====================================
% OCCUPANCY STATISTICS
% =====================================

occupancy.statistics = struct();

occupancy.statistics.max_density = ...
    max(density_map(:));

occupancy.statistics.mean_density = ...
    mean(density_map(:));

occupancy.statistics.catastrophic_fraction = ...
    mean(catastrophic);

occupancy.statistics.mean_transition = ...
    mean(transition, 'omitnan');

occupancy.statistics.mean_feasibility = ...
    mean(feasibility, 'omitnan');

% =====================================
% DENSE REGION EXTRACTION
% =====================================

density_threshold = ...
    prctile(density_map(:), 85);

occupancy.dense_regions = ...
    density_map > density_threshold;

% =====================================
% SPARSE INSTABILITY EXTRACTION
% =====================================

instability_threshold = ...
    prctile(instability_field(:), 90);

occupancy.instability_regions = ...
    instability_field > instability_threshold;

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/geometry_occupancy.mat', ...
    'occupancy');

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('OCCUPANCY ANALYSIS COMPLETE\n');
fprintf('=====================================\n');

fprintf('Peak occupancy density      : %.4f\n', ...
    occupancy.statistics.max_density);

fprintf('Catastrophic occupancy frac : %.4f\n', ...
    occupancy.statistics.catastrophic_fraction);

fprintf('Mean transition score       : %.4f\n', ...
    occupancy.statistics.mean_transition);

fprintf('\n');
fprintf('Saved:\n');
fprintf('results/final/geometry_occupancy.mat\n');

end
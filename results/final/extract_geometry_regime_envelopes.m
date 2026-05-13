function envelopes = extract_geometry_regime_envelopes()
% EXTRACT_GEOMETRY_REGIME_ENVELOPES
%
% Block D:
% Fuzzy geometry regime extraction
%
% Constructs:
% - occupancy regime envelopes
% - transition bands
% - instability regions
% - geometry-validity organization
%
% Output:
% results/final/geometry_regime_envelopes.mat

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK D — REGIME ENVELOPE EXTRACTION\n');
fprintf('=====================================\n');

% =====================================
% LOAD OCCUPANCY
% =====================================

S = load('results/final/geometry_occupancy.mat');

O = S.occupancy;

GG = O.GG;
TT = O.TT;

density_map = O.density_map;

transition_map = O.transition_map;

catastrophic_map = O.catastrophic_map;

error_map = O.error_map;

regime_maps = O.regime_maps;

% =====================================
% INITIALIZE
% =====================================

envelopes = struct();

% =====================================
% GLOBAL OCCUPANCY ENVELOPE
% =====================================

fprintf('\n');
fprintf('Extracting occupancy envelope...\n');

density_threshold = ...
    prctile(density_map(:), 70);

occupancy_envelope = ...
    density_map >= density_threshold;

envelopes.global_occupancy = ...
    occupancy_envelope;

% =====================================
% TRANSITION BAND
% =====================================

fprintf('Extracting transition corridor...\n');

transition_threshold = ...
    prctile(transition_map(:), 75);

transition_band = ...
    transition_map >= transition_threshold;

envelopes.transition_band = ...
    transition_band;

% =====================================
% CATASTROPHIC ENVELOPE
% =====================================

fprintf('Extracting catastrophic envelope...\n');

cat_threshold = ...
    prctile(catastrophic_map(:), 80);

catastrophic_envelope = ...
    catastrophic_map >= cat_threshold;

envelopes.catastrophic = ...
    catastrophic_envelope;

% =====================================
% VALIDITY DEGRADATION ENVELOPE
% =====================================

fprintf('Extracting degradation regions...\n');

error_threshold = ...
    prctile(error_map(:), 80);

degradation_envelope = ...
    error_map >= error_threshold;

envelopes.degradation = ...
    degradation_envelope;

% =====================================
% REGIME-SPECIFIC ENVELOPES
% =====================================

fprintf('Extracting regime occupancy structures...\n');

regime_envelopes = struct();

regime_names = { ...
    'asymptotic', ...
    'curvature', ...
    'topology', ...
    'catastrophic'};

for r = 1:4

    R = regime_maps(r).density;

    if max(R(:)) <= 0

        regime_envelopes(r).mask = ...
            zeros(size(R));

        regime_envelopes(r).name = ...
            regime_names{r};

        continue;

    end

    threshold_r = ...
        0.40 * max(R(:));

    regime_mask = R >= threshold_r;

    regime_envelopes(r).mask = ...
        regime_mask;

    regime_envelopes(r).density = R;

    regime_envelopes(r).threshold = ...
        threshold_r;

    regime_envelopes(r).name = ...
        regime_names{r};

end

envelopes.regimes = regime_envelopes;

% =====================================
% OVERLAP ANALYSIS
% =====================================

fprintf('Computing overlap structure...\n');

overlap_map = zeros(size(GG));

for r = 1:4

    overlap_map = overlap_map + ...
        double(regime_envelopes(r).mask);

end

envelopes.overlap_map = overlap_map;

% =====================================
% REGIME DOMINANCE FIELD
% =====================================

fprintf('Computing regime dominance...\n');

dominance_map = zeros(size(GG));

dominance_strength = zeros(size(GG));

for i = 1:size(GG,1)

    for j = 1:size(GG,2)

        values = zeros(1,4);

        for r = 1:4

            values(r) = ...
                regime_maps(r).density(i,j);

        end

        [maxval, idx] = max(values);

        dominance_map(i,j) = idx;

        dominance_strength(i,j) = maxval;

    end

end

envelopes.dominance_map = ...
    dominance_map;

envelopes.dominance_strength = ...
    dominance_strength;

% =====================================
% FUZZY TRANSITION ZONES
% =====================================

fprintf('Computing fuzzy transition zones...\n');

fuzzy_transition = ...
    overlap_map >= 2;

envelopes.fuzzy_transition = ...
    fuzzy_transition;

% =====================================
% INSTABILITY INTERSECTION
% =====================================

fprintf('Computing instability intersections...\n');

instability_intersection = ...
    catastrophic_envelope & ...
    transition_band;

envelopes.instability_intersection = ...
    instability_intersection;

% =====================================
% METRICS
% =====================================

fprintf('Extracting envelope statistics...\n');

stats = struct();

stats.occupancy_fraction = ...
    mean(occupancy_envelope(:));

stats.transition_fraction = ...
    mean(transition_band(:));

stats.catastrophic_fraction = ...
    mean(catastrophic_envelope(:));

stats.fuzzy_fraction = ...
    mean(fuzzy_transition(:));

stats.instability_fraction = ...
    mean(instability_intersection(:));

envelopes.statistics = stats;

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/geometry_regime_envelopes.mat', ...
    'envelopes');

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('REGIME ENVELOPES COMPLETE\n');
fprintf('=====================================\n');

fprintf('Occupancy fraction      : %.4f\n', ...
    stats.occupancy_fraction);

fprintf('Transition fraction     : %.4f\n', ...
    stats.transition_fraction);

fprintf('Catastrophic fraction   : %.4f\n', ...
    stats.catastrophic_fraction);

fprintf('Fuzzy overlap fraction  : %.4f\n', ...
    stats.fuzzy_fraction);

fprintf('Instability intersection: %.4f\n', ...
    stats.instability_fraction);

fprintf('\n');
fprintf('Saved:\n');
fprintf('results/final/geometry_regime_envelopes.mat\n');

end
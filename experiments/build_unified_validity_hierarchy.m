function build_unified_validity_hierarchy()
% BUILD_UNIFIED_VALIDITY_HIERARCHY
%
% Block C:
% Unified geometry-validity synthesis
%
% Constructs:
% - multi-scale validity hierarchy
% - mechanism organization
% - regime-governance structure
%
% This is primarily:
% - conceptual
% - interpretive
% - synthesis-oriented

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK C — UNIFIED VALIDITY HIERARCHY\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATABASE
% =====================================

S = load('results/final/geometryDB_v2.mat');

geometryDB = S.geometryDB;

% =====================================
% EXTRACT VARIABLES
% =====================================

gamma = [geometryDB.gamma_max];

topology = [geometryDB.topology_index];

form_error = [geometryDB.form_error];

condH = [geometryDB.cond_H];

iterations = [geometryDB.iterations];

beta = [geometryDB.beta];

capture_ratio = [geometryDB.capture_ratio];

regime_id = [geometryDB.regime_id];

% =====================================
% HIERARCHY STRUCTURE
% =====================================

hierarchy = struct();

% =====================================
% LEVEL 1
% LOCAL CURVATURE
% =====================================

level1 = struct();

level1.name = ...
    'Local Curvature';

level1.governs = ...
    'Local asymptotic fidelity';

level1.primary_variables = ...
    {'gamma_max', 'kappa_max'};

level1.primary_effects = ...
    {'FORM accuracy', ...
     'SORM correction quality', ...
     'asymptotic degradation'};

level1.regime_association = ...
    'Connected topology regimes';

hierarchy.level1 = level1;

% =====================================
% LEVEL 2
% TOPOLOGY
% =====================================

level2 = struct();

level2.name = ...
    'Global Topology';

level2.governs = ...
    'Probability completeness';

level2.primary_variables = ...
    {'topology_index', ...
     'capture_ratio', ...
     'branch_count'};

level2.primary_effects = ...
    {'Fragmentation', ...
     'multipoint necessity', ...
     'probability loss'};

level2.regime_association = ...
    'Fragmented geometry regimes';

hierarchy.level2 = level2;

% =====================================
% LEVEL 3
% CONDITIONING
% =====================================

level3 = struct();

level3.name = ...
    'Numerical Conditioning';

level3.governs = ...
    'Numerical robustness';

level3.primary_variables = ...
    {'cond_H', ...
     'iterations', ...
     'residual'};

level3.primary_effects = ...
    {'Optimizer stability', ...
     'convergence difficulty', ...
     'iteration growth'};

level3.regime_association = ...
    'Condition-sensitive regimes';

hierarchy.level3 = level3;

% =====================================
% LEVEL 4
% RARE-EVENT SCALE
% =====================================

level4 = struct();

level4.name = ...
    'Rare-Event Scale';

level4.governs = ...
    'Computational feasibility';

level4.primary_variables = ...
    {'beta', ...
     'feasibility_index'};

level4.primary_effects = ...
    {'Sampling difficulty', ...
     'Monte Carlo collapse', ...
     'variance amplification'};

level4.regime_association = ...
    'Extreme reliability regimes';

hierarchy.level4 = level4;

% =====================================
% LEVEL 5
% CATASTROPHIC TRANSITIONS
% =====================================

level5 = struct();

level5.name = ...
    'Catastrophic Transition Structure';

level5.governs = ...
    'Validity breakdown';

level5.primary_variables = ...
    {'form_error', ...
     'convergence', ...
     'transition states'};

level5.primary_effects = ...
    {'Asymptotic collapse', ...
     'instability onset', ...
     'regime transition'};

level5.regime_association = ...
    'Transition / instability regions';

hierarchy.level5 = level5;

% =====================================
% SYNTHESIS
% =====================================

hierarchy.central_hypothesis = ...
    ['Reliability validity emerges from ', ...
     'interacting multi-scale geometric ', ...
     'mechanisms rather than a single ', ...
     'universal local curvature law.'];

hierarchy.framework_summary = ...
    ['Curvature governs local asymptotic ', ...
     'fidelity, topology governs global ', ...
     'probability completeness, conditioning ', ...
     'governs numerical robustness, and ', ...
     'rare-event scale governs computational ', ...
     'feasibility.'];

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/unified_validity_hierarchy.mat', ...
    'hierarchy');

fprintf('\n');
fprintf('Unified hierarchy constructed.\n');

end
function classifier = build_predictive_geometry_classifier()
% BUILD_PREDICTIVE_GEOMETRY_CLASSIFIER
%
% Block D:
% Predictive geometry-validity classification
%
% Constructs:
% - interpretable geometry rules
% - soft predictive validity regions
% - regime prediction structure
% - geometry-governed validity logic
%
% Output:
% results/final/predictive_geometry_classifier.mat

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK D — PREDICTIVE CLASSIFICATION\n');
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

condH = [geometryDB.cond_H]';

form_error = [geometryDB.form_error]';

beta = [geometryDB.beta]';

feasibility = ...
    [geometryDB.feasibility_index]';

transition = ...
    [geometryDB.transition_score]';

regime_id = ...
    [geometryDB.regime_id]';

% =====================================
% CLEAN DATA
% =====================================

topology(isnan(topology)) = 0;

condH(isnan(condH)) = nanmedian(condH);

valid = ...
    ~isnan(gamma) & ...
    ~isnan(form_error);

gamma = gamma(valid);

topology = topology(valid);

condH = condH(valid);

form_error = form_error(valid);

beta = beta(valid);

feasibility = feasibility(valid);

transition = transition(valid);

regime_id = regime_id(valid);

% =====================================
% FEATURE MATRIX
% =====================================

X = [ ...
    gamma ...
    topology ...
    log10(condH + 1) ...
    beta ...
    transition ...
    feasibility];

% =====================================
% NORMALIZATION
% =====================================

mu = mean(X);

sigma = std(X);

Xn = (X - mu) ./ sigma;

% =====================================
% INITIALIZE
% =====================================

classifier = struct();

classifier.feature_names = { ...
    'gamma_max', ...
    'topology_index', ...
    'log10(condH)', ...
    'beta', ...
    'transition_score', ...
    'feasibility_index'};

classifier.normalization.mu = mu;

classifier.normalization.sigma = sigma;

% =====================================
% REGIME LOGISTIC MODELS
% =====================================

fprintf('\n');
fprintf('Training interpretable regime models...\n');

models = struct();

for r = 1:4

    fprintf('  Regime %d\n', r);

    y = double(regime_id == r);

    try

        B = glmfit( ...
            Xn, ...
            y, ...
            'binomial');

        p = glmval( ...
            B, ...
            Xn, ...
            'logit');

    catch

        warning('GLM failed.');

        B = NaN;

        p = NaN(size(y));

    end

    models(r).coefficients = B;

    models(r).probability = p;

    models(r).mean_probability = ...
        mean(p, 'omitnan');

end

classifier.models = models;

% =====================================
% PREDICTIVE RULE EXTRACTION
% =====================================

fprintf('\n');
fprintf('Extracting interpretable geometry rules...\n');

rules = {};

% -------------------------------------
% RULE 1
% -------------------------------------

idx = ...
    gamma < 0.35 & ...
    topology < 0.05 & ...
    form_error < 0.25;

rules{end+1} = struct( ...
    'description', ...
    'Low curvature + connected topology -> asymptotic validity', ...
    'support_fraction', ...
    mean(idx));

% -------------------------------------
% RULE 2
% -------------------------------------

idx = ...
    gamma >= 0.35 & ...
    gamma < 0.9 & ...
    topology < 0.10;

rules{end+1} = struct( ...
    'description', ...
    'Moderate curvature + connected topology -> SORM beneficial corridor', ...
    'support_fraction', ...
    mean(idx));

% -------------------------------------
% RULE 3
% -------------------------------------

idx = ...
    topology >= 0.10;

rules{end+1} = struct( ...
    'description', ...
    'Topology fragmentation -> multipoint necessity', ...
    'support_fraction', ...
    mean(idx));

% -------------------------------------
% RULE 4
% -------------------------------------

idx = ...
    condH > 20 & ...
    topology > 0.05;

rules{end+1} = struct( ...
    'description', ...
    'Conditioning escalation + fragmentation -> instability risk', ...
    'support_fraction', ...
    mean(idx));

% -------------------------------------
% RULE 5
% -------------------------------------

idx = ...
    transition > 0.25;

rules{end+1} = struct( ...
    'description', ...
    'Elevated transition score -> regime overlap corridor', ...
    'support_fraction', ...
    mean(idx));

classifier.rules = rules;

% =====================================
% SOFT PHASE CLASSIFICATION
% =====================================

fprintf('Constructing soft geometry classification...\n');

soft_class = zeros(length(gamma),4);

for r = 1:4

    soft_class(:,r) = ...
        classifier.models(r).probability;

end

classifier.soft_classification = ...
    soft_class;

% =====================================
% DOMINANT PREDICTION
% =====================================

[confidence, prediction] = ...
    max(soft_class, [], 2);

classifier.prediction = prediction;

classifier.confidence = confidence;

% =====================================
% CLASSIFICATION ACCURACY
% =====================================

accuracy = ...
    mean(prediction == regime_id);

classifier.accuracy = accuracy;

fprintf('\n');
fprintf('Approximate classification accuracy: %.4f\n', ...
    accuracy);

% =====================================
% REGIME CONFUSION
% =====================================

fprintf('Computing regime confusion matrix...\n');

confusion = zeros(4);

for i = 1:length(prediction)

    r_true = regime_id(i);

    r_pred = prediction(i);

    % -----------------------------
    % SAFETY
    % -----------------------------

    if isnan(r_true) || ...
       isnan(r_pred) || ...
       r_true < 1 || ...
       r_true > 4 || ...
       r_pred < 1 || ...
       r_pred > 4

        continue;

    end

    confusion(r_true, r_pred) = ...
        confusion(r_true, r_pred) + 1;

end

classifier.confusion_matrix = confusion;

% =====================================
% PREDICTIVE GEOMETRY SCORE
% =====================================

fprintf('Computing predictive geometry score...\n');

predictive_score = ...
    0.35 * normalize(gamma, 'range') + ...
    0.25 * normalize(topology, 'range') + ...
    0.20 * normalize(log10(condH+1), 'range') + ...
    0.20 * normalize(transition, 'range');

classifier.predictive_score = ...
    predictive_score;

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/predictive_geometry_classifier.mat', ...
    'classifier');

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('PREDICTIVE CLASSIFIER COMPLETE\n');
fprintf('=====================================\n');

fprintf('Classification accuracy : %.4f\n', ...
    accuracy);

fprintf('\n');

fprintf('Interpretable rules:\n');

for i = 1:length(rules)

    fprintf('  %d. %s\n', ...
        i, ...
        rules{i}.description);

end

fprintf('\n');
fprintf('Saved:\n');
fprintf('results/final/predictive_geometry_classifier.mat\n');

end
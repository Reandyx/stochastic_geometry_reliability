function regime = classify_geometry_regime(G)
% CLASSIFY_GEOMETRY_REGIME
%
% Block C:
% Geometry-validity regime classifier
%
% Regimes:
%
% 1 = asymptotically valid
% 2 = curvature dominated
% 3 = topology dominated
% 4 = catastrophic breakdown

% =====================================
% DEFAULT OUTPUT
% =====================================

regime = struct();

regime.id = 0;

regime.name = 'unclassified';

% =====================================
% EXTRACT VARIABLES
% =====================================

gamma = G.gamma_max;

T = G.topology_index;

error = G.form_error;

converged = G.converged;

% =====================================
% SAFETY
% =====================================

if isnan(T)
    T = 0;
end

if isnan(error)
    error = Inf;
end

if isnan(gamma)
    gamma = 0;
end

% =====================================
% THRESHOLDS
% =====================================

gamma_threshold = 0.5;

topology_threshold = 0.10;

error_threshold = 0.50;

catastrophic_threshold = 1.0;

% =====================================
% REGIME 4
% CATASTROPHIC BREAKDOWN
% =====================================

if ~converged || ...
   error >= catastrophic_threshold

    regime.id = 4;

    regime.name = ...
        'catastrophic_breakdown';

    return;

end

% =====================================
% REGIME 3
% TOPOLOGY DOMINATED
% =====================================

if T >= topology_threshold

    regime.id = 3;

    regime.name = ...
        'topology_dominated';

    return;

end

% =====================================
% REGIME 2
% CURVATURE DOMINATED
% =====================================

if gamma >= gamma_threshold

    regime.id = 2;

    regime.name = ...
        'curvature_dominated';

    return;

end

% =====================================
% REGIME 1
% ASYMPTOTICALLY VALID
% =====================================

if gamma < gamma_threshold && ...
   T < topology_threshold && ...
   error < error_threshold

    regime.id = 1;

    regime.name = ...
        'asymptotically_valid';

    return;

end

end
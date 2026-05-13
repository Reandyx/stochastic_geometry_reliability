function result = simulate_competing_attractors(G0)
% SIMULATE_COMPETING_ATTRACTORS
%
% BLOCK H — H7
%
% Descriptor-space competing
% attractor dynamics.

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK H — COMPETING ATTRACTORS\n');
fprintf('=====================================\n');

rng(1);

% =====================================
% SETTINGS
% =====================================

dt = 0.02;

N = 2500;

dim = length(G0);

sigma = 0.08;

% =====================================
% INITIALIZE
% =====================================

X = zeros(N,dim);

X(1,:) = G0(:)';

collapse_metric = zeros(N,1);

regime_id = zeros(N,1);

% =====================================
% ATTRACTORS
% =====================================

% recovery attractor
A_stable = [ ...
0.20
0.15
0.12
0.18
0.10 ];

% collapse attractor
A_collapse = [ ...
2.20
1.80
1.60
2.50
2.80 ];

% =====================================
% RARE-EVENT EVOLUTION
% =====================================

beta_schedule = ...
1 + 4*(1 - exp(-linspace(0,5,N)));

% =====================================
% MAIN LOOP
% =====================================

for k = 2:N

    G = X(k-1,:)';

    beta = beta_schedule(k);

    % ---------------------------------
    % BASE FLOW
    % ---------------------------------

    F = compute_instability_flow(G);

    % ---------------------------------
    % DISTANCES TO ATTRACTORS
    % ---------------------------------

    d_stable = norm(G - A_stable);

    d_collapse = norm(G - A_collapse);

    % ---------------------------------
    % ADAPTIVE COMPETITION
    % ---------------------------------

    stable_strength = ...
    exp(-0.7*d_stable);

    collapse_strength = ...
    exp(-0.5*d_collapse);

    % beta amplifies collapse tendency
    collapse_strength = ...
    collapse_strength * (beta/3);

    % ---------------------------------
    % ATTRACTOR FORCES
    % ---------------------------------

    F_stable = ...
    stable_strength * ...
    (A_stable - G);

    F_collapse = ...
    collapse_strength * ...
    (A_collapse - G);

    % ---------------------------------
    % RECOVERY AMPLIFICATION
    % ---------------------------------

    if G(5) > 1.2

        F_stable = 2.5 * F_stable;

    end

    % ---------------------------------
    % STOCHASTIC SWITCHING
    % ---------------------------------

    dW = sqrt(dt)*randn(dim,1);

    Sigma = diag([ ...
        0.7
        0.8
        0.7
        1.0
        1.2 ]);

    noise = sigma * Sigma * dW;

    % ---------------------------------
    % EVOLUTION
    % ---------------------------------

    Gnew = ...
        G ...
        + dt*F ...
        + 0.8*dt*F_stable ...
        + 1.0*dt*F_collapse ...
        + noise;

    % positivity
    Gnew = max(Gnew,0);

    % bounded organization
    Gnew = min(Gnew,4);

    X(k,:) = Gnew';

    % ---------------------------------
    % COLLAPSE METRIC
    % ---------------------------------

    collapse_metric(k) = ...
        0.6*Gnew(4) ...
      + 0.4*Gnew(5);

    % ---------------------------------
    % REGIME CLASSIFICATION
    % ---------------------------------

    if collapse_metric(k) < 0.8

        regime_id(k) = 1;

    elseif collapse_metric(k) < 1.6

        regime_id(k) = 2;

    else

        regime_id(k) = 3;

    end

end

% =====================================
% TRANSITIONS
% =====================================

transitions = ...
sum(abs(diff(regime_id)) > 0);

% =====================================
% OUTPUT
% =====================================

result = struct();

result.X = X;

result.collapse_metric = collapse_metric;

result.regime_id = regime_id;

result.transitions = transitions;

result.A_stable = A_stable;

result.A_collapse = A_collapse;

% =====================================
% SAVE
% =====================================

save( ...
'results/blockH/competing_attractors.mat', ...
'result');

fprintf('\n');

fprintf('Regime transitions: %d\n', ...
transitions);

fprintf('\n');
fprintf('COMPETING ATTRACTORS COMPLETE\n');

end
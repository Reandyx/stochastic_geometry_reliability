function result = simulate_descriptor_sde(G0)
% SIMULATE_DESCRIPTOR_SDE
%
% BLOCK H — H2
%
% Stochastic descriptor evolution
% with weak instability forcing.

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK H — STOCHASTIC DYNAMICS\n');
fprintf('=====================================\n');

rng(1);

% =====================================
% SETTINGS
% =====================================

dt = 0.02;

N = 1200;

dim = length(G0);

% weak stochastic forcing
sigma = 0.08;

% =====================================
% INITIALIZE
% =====================================

X = zeros(N, dim);

X(1,:) = G0(:)';

% =====================================
% MAIN INTEGRATION
% =====================================

for k = 2:N

    G = X(k-1,:)';

    % deterministic flow
    F = compute_instability_flow(G);

    % stochastic forcing
    dW = sqrt(dt)*randn(dim,1);

    % selective amplification
    Sigma = diag([ ...
        0.7
        0.8
        0.6
        1.0
        1.2 ]);

    noise = sigma * Sigma * dW;

    % evolution
    Gnew = G + dt*F + noise;

    % positivity constraint
    Gnew = max(Gnew,0);

    % clipping
    Gnew = min(Gnew,5);

    X(k,:) = Gnew';

end

% =====================================
% COLLAPSE DETECTION
% =====================================

Psi = X(:,4);

PiC = X(:,5);

collapse_metric = ...
    0.6*Psi + 0.4*PiC;

threshold = 1.2;

idx = find(collapse_metric > threshold,1);

if isempty(idx)

    collapse_detected = false;

    collapse_step = NaN;

else

    collapse_detected = true;

    collapse_step = idx;

end

% =====================================
% OCCUPATION DENSITY
% =====================================

occupation = mean(X,1);

% =====================================
% OUTPUT
% =====================================

result = struct();

result.X = X;

result.dt = dt;

result.N = N;

result.occupation = occupation;

result.collapse_detected = ...
    collapse_detected;

result.collapse_step = ...
    collapse_step;

% =====================================
% SAVE
% =====================================

if ~exist('results/blockH','dir')
    mkdir('results/blockH');
end

save( ...
'results/blockH/stochastic_descriptor_dynamics.mat', ...
'result');

fprintf('\n');

if collapse_detected

    fprintf( ...
    'Collapse detected at step %d\n', ...
    collapse_step);

else

    fprintf('No collapse transition detected.\n');

end

fprintf('\n');
fprintf('STOCHASTIC DYNAMICS COMPLETE\n');

end
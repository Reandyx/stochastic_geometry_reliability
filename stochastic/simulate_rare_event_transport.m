function result = simulate_rare_event_transport(G0)
% SIMULATE_RARE_EVENT_TRANSPORT
%
% BLOCK H — H5
%
% Rare-event forced stochastic
% instability transport.

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK H — RARE-EVENT TRANSPORT\n');
fprintf('=====================================\n');

rng(1);

% =====================================
% SETTINGS
% =====================================

dt = 0.02;

N = 1500;

dim = length(G0);

sigma = 0.08;

% =====================================
% RARE-EVENT ESCALATION
% =====================================

beta_schedule = linspace(1,6,N);

% =====================================
% INITIALIZE
% =====================================

X = zeros(N,dim);

X(1,:) = G0(:)';

beta_history = zeros(N,1);

collapse_metric = zeros(N,1);

% =====================================
% MAIN LOOP
% =====================================

for k = 2:N

    G = X(k-1,:)';

    beta = beta_schedule(k);

    beta_history(k) = beta;

    % ---------------------------------
    % BASE DYNAMICS
    % ---------------------------------

    F = compute_instability_flow(G);

    % ---------------------------------
    % STOCHASTIC FORCING
    % ---------------------------------

    dW = sqrt(dt)*randn(dim,1);

    Sigma = diag([ ...
        0.7
        0.8
        0.6
        1.0
        1.2 ]);

    noise = sigma * Sigma * dW;

    % ---------------------------------
    % RARE-EVENT FORCING
    % ---------------------------------

    R = zeros(dim,1);

    amplification = beta / 6;

    % curvature escalation
    R(1) = 0.4 * amplification;

    % topology fragmentation
    R(2) = 0.3 * amplification;

    % spectral instability
    R(3) = 0.25 * amplification;

    % instability functional
    R(4) = 0.6 * amplification;

    % collapse transport
    R(5) = 0.8 * amplification;

    % ---------------------------------
    % PRECURSOR ACCELERATION
    % ---------------------------------

    if G(4) > 0.35

        R = 1.8 * R;

    end

    % ---------------------------------
    % EVOLUTION
    % ---------------------------------

    Gnew = ...
        G + dt*F + noise + dt*R;

    % positivity
    Gnew = max(Gnew,0);

    % clipping
    Gnew = min(Gnew,5);

    X(k,:) = Gnew';

    collapse_metric(k) = ...
        0.6*Gnew(4) + 0.4*Gnew(5);

end

% =====================================
% COLLAPSE DETECTION
% =====================================

threshold = 1.0;

idx = find(collapse_metric > threshold,1);

if isempty(idx)

    collapse_detected = false;

    collapse_step = NaN;

else

    collapse_detected = true;

    collapse_step = idx;

end

% =====================================
% OUTPUT
% =====================================

result = struct();

result.X = X;

result.beta = beta_history;

result.collapse_metric = collapse_metric;

result.collapse_detected = ...
    collapse_detected;

result.collapse_step = ...
    collapse_step;

% =====================================
% SAVE
% =====================================

save( ...
'results/blockH/rare_event_transport.mat', ...
'result');

fprintf('\n');

if collapse_detected

    fprintf( ...
    'Collapse transition detected at step %d\n', ...
    collapse_step);

else

    fprintf('No collapse transition detected.\n');

end

fprintf('\n');
fprintf('RARE-EVENT TRANSPORT COMPLETE\n');

end
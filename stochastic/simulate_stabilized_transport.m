function result = simulate_stabilized_transport(G0)
% SIMULATE_STABILIZED_TRANSPORT
%
% BLOCK H — H6
%
% Stabilized rare-event stochastic
% transport dynamics.

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK H — STABILIZED TRANSPORT\n');
fprintf('=====================================\n');

rng(1);

% =====================================
% SETTINGS
% =====================================

dt = 0.02;

N = 1800;

dim = length(G0);

sigma = 0.07;

% =====================================
% RARE-EVENT SCHEDULE
% =====================================

beta_schedule = ...
1 + 5*(1 - exp(-linspace(0,4,N)));

% =====================================
% INITIALIZE
% =====================================

X = zeros(N,dim);

X(1,:) = G0(:)';

collapse_metric = zeros(N,1);

beta_history = zeros(N,1);

% =====================================
% MAIN LOOP
% =====================================

for k = 2:N

    G = X(k-1,:)';

    beta = beta_schedule(k);

    beta_history(k) = beta;

    % ---------------------------------
    % BASE TRANSPORT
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
        1.1 ]);

    noise = sigma * Sigma * dW;

    % ---------------------------------
    % RARE-EVENT AMPLIFICATION
    % ---------------------------------

    amplification = beta / 6;

    R = zeros(dim,1);

    R(1) = 0.25*amplification;
    R(2) = 0.20*amplification;
    R(3) = 0.18*amplification;
    R(4) = 0.40*amplification;
    R(5) = 0.45*amplification;

    % precursor amplification
    if G(4) > 0.4

        R = 1.4 * R;

    end

    % ---------------------------------
    % STABILIZATION DYNAMICS
    % ---------------------------------

    D = zeros(dim,1);

    % nonlinear damping
    D(1) = 0.10*G(1)^2;
    D(2) = 0.08*G(2)^2;
    D(3) = 0.07*G(3)^2;

    % Psi stabilization
    D(4) = 0.18*G(4)^2;

    % collapse recovery
    D(5) = 0.22*G(5)^2;

    % enhanced recovery near collapse
    if G(5) > 1.0

        D = 1.8 * D;

    end

    % ---------------------------------
    % EVOLUTION
    % ---------------------------------

    Gnew = ...
        G + dt*F ...
          + dt*R ...
          - dt*D ...
          + noise;

    % positivity
    Gnew = max(Gnew,0);

    % softer clipping
    Gnew = min(Gnew,3);

    X(k,:) = Gnew';

    collapse_metric(k) = ...
        0.6*Gnew(4) + 0.4*Gnew(5);

end

% =====================================
% INTERMITTENT COLLAPSE EVENTS
% =====================================

collapse_events = ...
collapse_metric > 0.9;

n_events = sum(diff(collapse_events)==1);

% =====================================
% OUTPUT
% =====================================

result = struct();

result.X = X;

result.beta = beta_history;

result.collapse_metric = collapse_metric;

result.collapse_events = collapse_events;

result.n_events = n_events;

% =====================================
% SAVE
% =====================================

save( ...
'results/blockH/stabilized_transport.mat', ...
'result');

fprintf('\n');

fprintf('Intermittent collapse events: %d\n', ...
n_events);

fprintf('\n');
fprintf('STABILIZED TRANSPORT COMPLETE\n');

end
function result = run_state_dependent_transport()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK H10 — STATE-DEPENDENT TRANSPORT\n');
fprintf('=====================================\n');

rng(1);

% =====================================
% PARAMETERS
% =====================================

N = 2200;

dt = 0.01;

% =====================================
% INITIAL STATE
% =====================================

gamma = zeros(N,1);

T = zeros(N,1);

Psi = zeros(N,1);

PiC = zeros(N,1);

gamma(1) = 0.20;

T(1) = 0.10;

Psi(1) = 0.15;

PiC(1) = 0.05;

% =====================================
% EVOLUTION
% =====================================

for k = 2:N

    % ---------------------------------
    % STATE-DEPENDENT NOISE
    % ---------------------------------

    sigma = ...
    compute_state_dependent_noise( ...
        Psi(k-1), ...
        T(k-1), ...
        PiC(k-1));

    % ---------------------------------
    % TRANSPORT DRIFT
    % ---------------------------------

    dg = ...
          0.030*Psi(k-1)
        + 0.015*T(k-1);

    dT = ...
          0.020*gamma(k-1)
        + 0.025*PiC(k-1);

    dPsi = ...
          0.040*gamma(k-1)
        + 0.035*T(k-1)
        - 0.010*Psi(k-1);

    dPiC = ...
          0.045*Psi(k-1)
        - 0.015*PiC(k-1);

    % ---------------------------------
    % STOCHASTIC EVOLUTION
    % ---------------------------------

    gamma(k) = ...
        gamma(k-1) ...
        + dg*dt ...
        + sigma*sqrt(dt)*randn;

    T(k) = ...
        T(k-1) ...
        + dT*dt ...
        + sigma*sqrt(dt)*randn;

    Psi(k) = ...
        Psi(k-1) ...
        + dPsi*dt ...
        + sigma*sqrt(dt)*randn;

    PiC(k) = ...
        PiC(k-1) ...
        + dPiC*dt ...
        + sigma*sqrt(dt)*randn;

    % ---------------------------------
    % STABILITY LIMITS
    % ---------------------------------

    gamma(k) = max(gamma(k),0);

    T(k) = max(T(k),0);

    Psi(k) = max(Psi(k),0);

    PiC(k) = max(PiC(k),0);

    % ---------------------------------
    % SATURATION
    % ---------------------------------

    gamma(k) = min(gamma(k),4);

    T(k) = min(T(k),4);

    Psi(k) = min(Psi(k),5);

    PiC(k) = min(PiC(k),4);

end

% =====================================
% STORE
% =====================================

result = struct();

result.gamma = gamma;

result.T = T;

result.Psi = Psi;

result.PiC = PiC;

% =====================================
% SAVE
% =====================================

save( ...
'results/blockH/state_dependent_transport.mat', ...
'result');

fprintf('\n');
fprintf('STATE-DEPENDENT TRANSPORT COMPLETE\n');

end
function result = run_hysteretic_transport()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK H11 — HYSTERETIC TRANSPORT\n');
fprintf('=====================================\n');

rng(1);

% =====================================
% PARAMETERS
% =====================================

N = 2600;

dt = 0.01;

% =====================================
% INITIALIZATION
% =====================================

gamma = zeros(N,1);

T = zeros(N,1);

Psi = zeros(N,1);

PiC = zeros(N,1);

Hmem = zeros(N,1);

% =====================================
% INITIAL CONDITIONS
% =====================================

gamma(1) = 0.20;

T(1) = 0.10;

Psi(1) = 0.15;

PiC(1) = 0.05;

Hmem(1) = 0;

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
    % MEMORY UPDATE
    % ---------------------------------

    Hmem(k) = ...
    compute_instability_memory( ...
        Hmem(k-1), ...
        Psi(k-1), ...
        dt);

    % ---------------------------------
    % MEMORY-AMPLIFIED TRANSPORT
    % ---------------------------------

    dg = ...
          0.030*Psi(k-1)
        + 0.015*T(k-1)
        + 0.020*Hmem(k-1);

    dT = ...
          0.020*gamma(k-1)
        + 0.025*PiC(k-1)
        + 0.015*Hmem(k-1);

    dPsi = ...
          0.040*gamma(k-1)
        + 0.035*T(k-1)
        + 0.030*Hmem(k-1)
        - 0.010*Psi(k-1);

    dPiC = ...
          0.045*Psi(k-1)
        + 0.025*Hmem(k-1)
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
    % LIMITS
    % ---------------------------------

    gamma(k) = max(gamma(k),0);
    T(k) = max(T(k),0);
    Psi(k) = max(Psi(k),0);
    PiC(k) = max(PiC(k),0);

    % ---------------------------------
    % SATURATION
    % ---------------------------------

    gamma(k) = min(gamma(k),5);

    T(k) = min(T(k),5);

    Psi(k) = min(Psi(k),6);

    PiC(k) = min(PiC(k),5);

end

% =====================================
% STORE
% =====================================

result = struct();

result.gamma = gamma;

result.T = T;

result.Psi = Psi;

result.PiC = PiC;

result.Hmem = Hmem;

% =====================================
% SAVE
% =====================================

save( ...
'results/blockH/hysteretic_transport.mat', ...
'result');

fprintf('\n');
fprintf('HYSTERETIC TRANSPORT COMPLETE\n');

end
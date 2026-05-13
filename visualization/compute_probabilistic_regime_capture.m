function capture = compute_probabilistic_regime_capture()
% COMPUTE_PROBABILISTIC_REGIME_CAPTURE
%
% BLOCK H — FINAL EXTENSION
%
% Measures:
% stochastic regime occupation
% and capture persistence

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK H — PROBABILISTIC REGIME CAPTURE\n');
fprintf('=====================================\n');

% =====================================================
% LOAD DATA
% =====================================================

fprintf('\nLoading stochastic dynamics...\n');

S = load( ...
'results/blockH/stochastic_descriptor_dynamics.mat');

D = S.result;

X = D.X;

Psi = X(:,3);

% =====================================================
% REGIME CLASSIFICATION
% =====================================================

N = length(Psi);

regime = zeros(N,1);

for i = 1:N

    if Psi(i) < 0.12

        regime(i) = 1;

    elseif Psi(i) < 0.22

        regime(i) = 2;

    else

        regime(i) = 3;

    end

end

% =====================================================
% OCCUPATION PROBABILITIES
% =====================================================

Pocc = zeros(3,1);

for k = 1:3

    Pocc(k) = mean(regime == k);

end

% =====================================================
% PERSISTENCE TIMES
% =====================================================

persistence = zeros(3,1);

for k = 1:3

    mask = regime == k;

    persistence(k) = mean(mask);

end

% =====================================================
% TRANSITION COUNTS
% =====================================================

Tmat = zeros(3);

for i = 1:N-1

    a = regime(i);

    b = regime(i+1);

    Tmat(a,b) = Tmat(a,b) + 1;

end

% =====================================================
% NORMALIZE
% =====================================================

for i = 1:3

    s = sum(Tmat(i,:));

    if s > 0

        Tmat(i,:) = Tmat(i,:) / s;

    end

end

% =====================================================
% FIGURE 1
% REGIME OCCUPATION
% =====================================================

figure;

bar(Pocc);

xlabel('Regime');

ylabel('Occupation probability');

title('Probabilistic Regime Occupation');

grid on;

saveas(gcf, ...
'results/blockH/figures/regime_occupation_probability.png');

% =====================================================
% FIGURE 2
% REGIME EVOLUTION
% =====================================================

figure;

stairs(regime,'LineWidth',2);

xlabel('Evolution step');

ylabel('Regime');

title('Stochastic Regime Capture');

grid on;

saveas(gcf, ...
'results/blockH/figures/regime_capture_dynamics.png');

% =====================================================
% FIGURE 3
% REGIME TRANSITION MATRIX
% =====================================================

figure;

imagesc(Tmat);

axis square;

colorbar;

xlabel('To regime');

ylabel('From regime');

title('Regime Transition Probability');

saveas(gcf, ...
'results/blockH/figures/regime_transition_probability.png');

% =====================================================
% PRINT SUMMARY
% =====================================================

fprintf('\nOccupation probabilities:\n');

for k = 1:3

    fprintf( ...
        'Regime %d : %.4f\n', ...
        k, Pocc(k));

end

% =====================================================
% STORE
% =====================================================

capture = struct();

capture.regime = regime;

capture.Pocc = Pocc;

capture.Tmat = Tmat;

capture.persistence = persistence;

% =====================================================
% SAVE
% =====================================================

save( ...
'results/blockH/probabilistic_regime_capture.mat', ...
'capture');

fprintf('\n');
fprintf('=====================================\n');
fprintf('PROBABILISTIC REGIME CAPTURE COMPLETE\n');
fprintf('=====================================\n');

end
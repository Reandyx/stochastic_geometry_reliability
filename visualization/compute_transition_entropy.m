function entropy_result = compute_transition_entropy()
% COMPUTE_TRANSITION_ENTROPY
%
% BLOCK H — FINAL EXTENSION
% Transition Entropy Analysis
%
% Measures:
% stochastic migration uncertainty
%
% Interpretation:
% low entropy  -> directed transport
% high entropy -> diffuse instability migration

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK H — TRANSITION ENTROPY\n');
fprintf('=====================================\n');

% =====================================================
% LOAD NETWORK
% =====================================================

fprintf('\nLoading transition graph...\n');

S = load( ...
'results/blockH/transition_network_graph.mat');

Gnet = S.Gnet;

P = Gnet.matrix;

N = size(P,1);

% =====================================================
% COMPUTE ENTROPY
% =====================================================

fprintf('Computing basin entropies...\n');

H = zeros(N,1);

for i = 1:N

    p = P(i,:);

    p = p(p > 0);

    H(i) = -sum( p .* log(p) );

end

% =====================================================
% NORMALIZED ENTROPY
% =====================================================

Hn = H ./ max(H + eps);

% =====================================================
% FIGURE 1
% BASIN ENTROPY
% =====================================================

figure;

bar(H);

xlabel('Basin');

ylabel('Transition entropy');

title('Stochastic Basin Transition Entropy');

grid on;

saveas(gcf, ...
'results/blockH/figures/basin_transition_entropy.png');

% =====================================================
% FIGURE 2
% NORMALIZED ENTROPY MAP
% =====================================================

figure;

scatter( ...
    1:N, ...
    Hn, ...
    250, ...
    Hn, ...
    'filled');

xlabel('Basin');

ylabel('Normalized entropy');

title('Normalized Transition Uncertainty');

colorbar;
grid on;

saveas(gcf, ...
'results/blockH/figures/normalized_transition_entropy.png');

% =====================================================
% FIGURE 3
% ENTROPY NETWORK
% =====================================================

figure;

imagesc(P);

hold on;

for i = 1:N

    text( ...
        i, i, ...
        sprintf('H=%.2f',H(i)), ...
        'Color','w', ...
        'FontWeight','bold', ...
        'HorizontalAlignment','center');

end

axis square;

colorbar;

xlabel('To basin');

ylabel('From basin');

title('Transition Connectivity with Entropy');

saveas(gcf, ...
'results/blockH/figures/entropy_connectivity_map.png');

% =====================================================
% PRINT SUMMARY
% =====================================================

fprintf('\n');
fprintf('Transition entropy summary:\n');

for i = 1:N

    fprintf( ...
        'Basin %d | entropy = %.4f\n', ...
        i, H(i));

end

% =====================================================
% STORE
% =====================================================

entropy_result = struct();

entropy_result.H = H;

entropy_result.Hn = Hn;

entropy_result.P = P;

% =====================================================
% SAVE
% =====================================================

save( ...
'results/blockH/transition_entropy.mat', ...
'entropy_result');

fprintf('\n');
fprintf('=====================================\n');
fprintf('TRANSITION ENTROPY COMPLETE\n');
fprintf('=====================================\n');

end
function Gnet = build_transition_network_graph()
% BUILD_TRANSITION_NETWORK_GRAPH
%
% BLOCK H — H12
% Transition Network Graph
%
% Constructs:
% stochastic instability migration network
%
% Nodes:
% metastable basins
%
% Edges:
% transition probabilities
%
% Purpose:
% formalize descriptor-space transport
% as a stochastic migration graph

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK H — TRANSITION NETWORK GRAPH\n');
fprintf('=====================================\n');

% =====================================================
% LOAD BASIN DATA
% =====================================================

fprintf('\nLoading basin structures...\n');

S = load( ...
'results/blockH/instability_basins.mat');

basins = S.basins;

P = basins.transition_matrix;

centers = basins.centers;

types = basins.types;

N = size(P,1);

fprintf('Loaded %d basins.\n', N);

% =====================================================
% BUILD GRAPH
% =====================================================

fprintf('\nConstructing transition graph...\n');

A = P;

A(logical(eye(size(A)))) = 0;

threshold = 0.01;

A(A < threshold) = 0;

G = digraph(A);

% =====================================================
% NODE POSITIONS
% =====================================================

x = centers(:,1);

y = centers(:,2);

if size(centers,2) >= 4

    z = centers(:,4);

else

    z = zeros(N,1);

end

% =====================================================
% NODE COLORS
% =====================================================

node_colors = zeros(N,3);

for i = 1:N

    if contains(types(i),"STABLE")

        node_colors(i,:) = [0 0.7 0];

    elseif contains(types(i),"PRECURSOR")

        node_colors(i,:) = [0.9 0.6 0];

    elseif contains(types(i),"COLLAPSE")

        node_colors(i,:) = [0.85 0 0];

    else

        node_colors(i,:) = [0.2 0.2 0.8];

    end

end

% =====================================================
% EDGE WEIGHTS
% =====================================================

edge_weights = G.Edges.Weight;

Lw = 5*edge_weights + 0.5;

% =====================================================
% FIGURE 1
% NETWORK GRAPH
% =====================================================

figure;

hold on;

% ---------------------------------
% DRAW EDGES
% ---------------------------------

for e = 1:numedges(G)

    s = G.Edges.EndNodes(e,1);

    t = G.Edges.EndNodes(e,2);

    plot3( ...
        [x(s) x(t)], ...
        [y(s) y(t)], ...
        [z(s) z(t)], ...
        'k-', ...
        'LineWidth', ...
        Lw(e));

end

% ---------------------------------
% DRAW NODES
% ---------------------------------

scatter3( ...
    x, ...
    y, ...
    z, ...
    450, ...
    node_colors, ...
    'filled');

% ---------------------------------
% LABELS
% ---------------------------------

for i = 1:N

    text( ...
        x(i), ...
        y(i), ...
        z(i), ...
        sprintf('  Basin %d',i), ...
        'FontWeight','bold');

end

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Stochastic Transition Network');

grid on;
view(45,30);

saveas(gcf, ...
'results/blockH/figures/transition_network_graph.png');

% =====================================================
% FIGURE 2
% TRANSITION MATRIX
% =====================================================

figure;

imagesc(P);

axis square;

colorbar;

xlabel('To basin');

ylabel('From basin');

title('Basin Transition Connectivity');

saveas(gcf, ...
'results/blockH/figures/transition_connectivity.png');

% =====================================================
% FIGURE 3
% NETWORK IN DESCRIPTOR SPACE
% =====================================================

figure;

scatter3( ...
    x, ...
    y, ...
    z, ...
    300, ...
    1:N, ...
    'filled');

hold on;

for e = 1:numedges(G)

    s = G.Edges.EndNodes(e,1);

    t = G.Edges.EndNodes(e,2);

    quiver3( ...
        x(s), ...
        y(s), ...
        z(s), ...
        x(t)-x(s), ...
        y(t)-y(s), ...
        z(t)-z(s), ...
        0, ...
        'LineWidth',2);

end

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Descriptor-Space Transition Transport');

grid on;
view(45,30);

saveas(gcf, ...
'results/blockH/figures/descriptor_transition_transport.png');

% =====================================================
% CONNECTIVITY METRICS
% =====================================================

fprintf('\n');
fprintf('Transition connectivity:\n');

for i = 1:N

    outgoing = sum(P(i,:) > threshold);

    incoming = sum(P(:,i) > threshold);

    fprintf( ...
        'Basin %d | outgoing=%d | incoming=%d\n', ...
        i, outgoing, incoming);

end

% =====================================================
% STORE
% =====================================================

Gnet = struct();

Gnet.graph = G;

Gnet.matrix = P;

Gnet.centers = centers;

Gnet.types = types;

% =====================================================
% SAVE
% =====================================================

save( ...
'results/blockH/transition_network_graph.mat', ...
'Gnet');

fprintf('\n');
fprintf('=====================================\n');
fprintf('TRANSITION NETWORK GRAPH COMPLETE\n');
fprintf('=====================================\n');

end
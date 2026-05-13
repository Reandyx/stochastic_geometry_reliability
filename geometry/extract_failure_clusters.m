function clusters = extract_failure_clusters( ...
    problem, ...
    N_samples, ...
    K)

% =====================================
% SAMPLE INPUT SPACE
% =====================================

X = sample_inputs(problem, N_samples);

% =====================================
% FAILURE EVALUATION
% =====================================

G = evaluate_limit_state(problem, X);

idx_fail = G <= 0;

X_fail = X(idx_fail,:);

% =====================================
% SAFETY
% =====================================

clusters = struct();

clusters.X_fail = X_fail;

clusters.n_fail = size(X_fail,1);

clusters.valid = 0;

if size(X_fail,1) < K + 5

    clusters.count = 0;

    clusters.centroids = [];

    clusters.labels = [];

    clusters.separation = NaN;

    clusters.entropy = NaN;

    clusters.cluster_sizes = [];

    clusters.anisotropy = NaN;

    clusters.spectral_ratio = NaN;

    return;

end

% =====================================
% AUTOMATIC CLUSTER COUNT
% =====================================

maxK = min(8, size(X_fail,1)-1);

best_score = -Inf;

best_idx = [];

best_C = [];

best_K = 1;

for ktest = 2:maxK

    try

        [idx_tmp,C_tmp] = kmeans( ...
            X_fail, ...
            ktest, ...
            'Replicates',5, ...
            'MaxIter',1000);

        s = silhouette(X_fail, idx_tmp);

        score = mean(s);

        if score > best_score

            best_score = score;

            best_idx = idx_tmp;

            best_C = C_tmp;

            best_K = ktest;

        end

    catch

    end

end

idx = best_idx;

C = best_C;

K = best_K;

clusters.valid = 1;

clusters.labels = idx;

clusters.centroids = C;

clusters.count = K;

% =====================================
% CLUSTER SIZES
% =====================================

cluster_sizes = zeros(K,1);

for k = 1:K

    cluster_sizes(k) = sum(idx == k);

end

clusters.cluster_sizes = cluster_sizes;

% =====================================
% ENTROPY
% =====================================

p = cluster_sizes / sum(cluster_sizes);

clusters.entropy = ...
    -sum(p .* log(p + 1e-12));

% =====================================
% SEPARATION
% =====================================

if K >= 2

    D = pdist(C);

    clusters.separation = mean(D);

else

    clusters.separation = 0;

end

% =====================================
% GLOBAL OCCUPANCY GEOMETRY
% =====================================

Cov = cov(X_fail);

eigvals = eig(Cov);

eigvals = real(eigvals);

eigvals(eigvals < 0) = 0;

eigvals = sort(eigvals,'descend');

clusters.spectral_ratio = ...
    max(eigvals) ...
    / max(min(eigvals),1e-12);

clusters.anisotropy = ...
    std(eigvals) ...
    / max(mean(eigvals),1e-12);

% =====================================
% CLUSTER GEOMETRY
% =====================================

cluster_geometry = struct();

for k = 1:K

    Xk = X_fail(idx == k,:);

    if size(Xk,1) < 3

        cluster_geometry(k).volume = NaN;

        cluster_geometry(k).anisotropy = NaN;

        continue;

    end

    Ck = cov(Xk);

    ek = eig(Ck);

    ek = real(ek);

    ek(ek < 0) = 0;

    cluster_geometry(k).volume = ...
        det(Ck + 1e-8*eye(size(Ck)));

    cluster_geometry(k).anisotropy = ...
        std(ek) / max(mean(ek),1e-12);

end

clusters.cluster_geometry = cluster_geometry;

end
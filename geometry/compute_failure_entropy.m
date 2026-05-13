function H = compute_failure_entropy(Xf)
% COMPUTE_FAILURE_ENTROPY
%
% Block F:
% Failure occupancy entropy
%
% Measures how spatially distributed
% the failure set becomes.
%
% Low entropy:
% localized MPP-like structure
%
% High entropy:
% diffuse distributed failure geometry

% =====================================
% SAFETY
% =====================================

if isempty(Xf)

    H = NaN;
    return;

end

if size(Xf,1) < 5

    H = NaN;
    return;

end

% =====================================
% RADIAL DISTANCE
% =====================================

r = sqrt(sum(Xf.^2, 2));

% =====================================
% HISTOGRAM
% =====================================

nbins = 20;

[counts, ~] = histcounts( ...
    r, ...
    nbins, ...
    'Normalization', ...
    'probability');

% =====================================
% REMOVE ZEROS
% =====================================

p = counts(counts > 0);

if isempty(p)

    H = NaN;
    return;

end

% =====================================
% SHANNON ENTROPY
% =====================================

H = -sum(p .* log(p));

end
clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('F8 AUDIT — UNIFIED HD GEOMETRY ATLAS\n');
fprintf('=====================================\n');

S = load( ...
'results/blockF/high_dimensional/hd_unified_geometry_atlas.mat');

results = S.results;

N = length(results);

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('UNIFIED GEOMETRY STATES\n');
fprintf('-------------------------------------\n');

for i = 1:N

    fprintf( ...
    ['dim=%2d | rho=%.1f | %s | ' ...
     'topo=%.3f | spectral=%.2f | ' ...
     'collapse=%.3f | cat=%.3f | regime=%s\n'], ...
     results(i).dim, ...
     results(i).rho, ...
     upper(results(i).copula), ...
     results(i).topology_index, ...
     results(i).spectral_ratio, ...
     results(i).collapse_index, ...
     results(i).catastrophic_index, ...
     results(i).regime);

end

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('REGIME COUNTS\n');
fprintf('-------------------------------------\n');

regimes = {results.regime};

fprintf('STABLE        = %d\n', ...
sum(strcmp(regimes,'STABLE')));

fprintf('COMPRESSED    = %d\n', ...
sum(strcmp(regimes,'COMPRESSED')));

fprintf('PRECURSOR     = %d\n', ...
sum(strcmp(regimes,'PRECURSOR')));

fprintf('CATASTROPHIC  = %d\n', ...
sum(strcmp(regimes,'CATASTROPHIC')));

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('PHASE ENTROPY\n');
fprintf('-------------------------------------\n');

fprintf('Geometry phase entropy = %.4f\n', ...
    S.phase_entropy);

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('TREND ANALYSIS\n');
fprintf('-------------------------------------\n');

collapse = [results.collapse_index];

spectral = [results.spectral_ratio];

catastrophic = [results.catastrophic_index];

if max(spectral) > 10*min(spectral)

    fprintf('[OK] Spectral organization visible\n');

else

    fprintf('[WARN] Weak spectral organization\n');

end

if max(catastrophic) > 3

    fprintf('[OK] Catastrophic phase separation active\n');

else

    fprintf('[WARN] Weak catastrophic organization\n');

end

if std(collapse) > 0.08

    fprintf('[OK] Collapse manifold separation visible\n');

else

    fprintf('[WARN] Weak collapse manifold structure\n');

end

if S.phase_entropy > 1.0

    fprintf('[OK] Strong geometry phase diversity\n');

else

    fprintf('[WARN] Weak phase organization\n');

end

fprintf('\n');
fprintf('=====================================\n');
fprintf('F8 AUDIT COMPLETE\n');
fprintf('=====================================\n');
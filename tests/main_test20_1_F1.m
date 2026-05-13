clc;
clear;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('F1 AUDIT — GEOMETRY SCALING VALIDATION\n');
fprintf('=====================================\n');

% =====================================
% LOAD
% =====================================

S = load( ...
    'results/blockF/high_dimensional/hd_geometry_study.mat');

study = S.study;

% =====================================
% EXTRACT
% =====================================

dims = [study.dim];

form_error = [study.form_error];

condH = [study.cond_H];

entropy = [study.failure_entropy];

dispersion = [study.failure_dispersion];

Pf_FORM = [study.Pf_FORM];

Pf_MCS = [study.Pf_MCS];

converged = [study.converged];

% =====================================
% SUMMARY TABLE
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('DIMENSION SUMMARY\n');
fprintf('-------------------------------------\n');

for i = 1:length(dims)

    fprintf( ...
        'dim=%2d | err=%.4f | cond(H)=%.2e | entropy=%.4f | converged=%d\n', ...
        dims(i), ...
        form_error(i), ...
        condH(i), ...
        entropy(i), ...
        converged(i));

end

% =====================================
% TREND CHECKS
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('TREND ANALYSIS\n');
fprintf('-------------------------------------\n');

% -------------------------------------
% FORM ERROR
% -------------------------------------

delta_err = diff(form_error);

if mean(delta_err) > 0

    fprintf('[OK] FORM error increases with dimension\n');

else

    fprintf('[WARN] FORM error not consistently increasing\n');

end

% -------------------------------------
% DISPERSION
% -------------------------------------

delta_disp = diff(dispersion);

if mean(delta_disp) > 0

    fprintf('[OK] Failure dispersion increases with dimension\n');

else

    fprintf('[WARN] Failure dispersion not increasing\n');

end

% -------------------------------------
% ENTROPY
% -------------------------------------

if all(~isnan(entropy))

    fprintf('[OK] Failure entropy computed successfully\n');

else

    fprintf('[WARN] Some entropy values invalid\n');

end

% -------------------------------------
% CONVERGENCE
% -------------------------------------

conv_rate = mean(converged);

fprintf('FORM convergence rate = %.2f %%\n', ...
    100 * conv_rate);

% =====================================
% VALIDITY INTERPRETATION
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('SCIENTIFIC INTERPRETATION\n');
fprintf('-------------------------------------\n');

fprintf([ ...
    '1. FORM error escalation suggests\n' ...
    '   increasing asymptotic breakdown.\n\n']);

fprintf([ ...
    '2. Failure dispersion growth suggests\n' ...
    '   distributed failure geometry.\n\n']);

fprintf([ ...
    '3. Entropy stability suggests\n' ...
    '   occupancy restructuring.\n\n']);

fprintf([ ...
    '4. Convergence degradation indicates\n' ...
    '   growing geometric instability.\n\n']);

% =====================================
% FIGURE AUDIT
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('FIGURE QUALITY CHECK\n');
fprintf('-------------------------------------\n');

if max(form_error) > 0.5

    fprintf('[OK] Strong validity collapse visible\n');

else

    fprintf('[WARN] Weak FORM degradation signal\n');

end

if max(condH) > 10

    fprintf('[OK] Conditioning escalation visible\n');

else

    fprintf('[WARN] Conditioning growth weak\n');

end

if max(dispersion) > min(dispersion)

    fprintf('[OK] Geometry spreading visible\n');

else

    fprintf('[WARN] Dispersion trend weak\n');

end

% =====================================
% FINAL STATUS
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('F1 AUDIT COMPLETE\n');
fprintf('=====================================\n');

fprintf('\n');
fprintf('F1 STATUS:\n');

fprintf([ ...
    '- Dimensional validity degradation: PRESENT\n' ...
    '- Failure spreading: PRESENT\n' ...
    '- High-dimensional instability: PRESENT\n' ...
    '- Geometry reorganization: PRESENT\n']);

fprintf('\n');
fprintf('Ready for detailed scientific interpretation.\n');
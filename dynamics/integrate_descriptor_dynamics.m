function result = integrate_descriptor_dynamics(G0)
% INTEGRATE_DESCRIPTOR_DYNAMICS
%
% BLOCK H — H0
%
% Deterministic descriptor evolution
% within instability descriptor space.

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK H — DESCRIPTOR DYNAMICS\n');
fprintf('=====================================\n');

% =====================================
% SETTINGS
% =====================================

dt = 0.05;

N = 250;

% =====================================
% INITIALIZE
% =====================================

X = zeros(N, length(G0));

X(1,:) = G0(:)';

% =====================================
% TIME INTEGRATION
% =====================================

for k = 2:N

    G = X(k-1,:)';

    dG = compute_instability_flow(G);

    Gnew = G + dt*dG;

    % stability clipping
    Gnew = max(Gnew, 0);

    Gnew = min(Gnew, 5);

    X(k,:) = Gnew';

end

% =====================================
% COLLAPSE INDEX
% =====================================

collapse = X(:,5);

Psi = X(:,4);

collapse_threshold = 0.8;

idx = find(collapse > collapse_threshold, 1);

if isempty(idx)

    collapse_detected = false;

    collapse_step = NaN;

else

    collapse_detected = true;

    collapse_step = idx;

end

% =====================================
% OUTPUT
% =====================================

result = struct();

result.X = X;

result.dt = dt;

result.N = N;

result.collapse_detected = ...
    collapse_detected;

result.collapse_step = ...
    collapse_step;

% =====================================
% SAVE
% =====================================

if ~exist('results/blockH','dir')
    mkdir('results/blockH');
end

save( ...
'results/blockH/descriptor_dynamics.mat', ...
'result');

fprintf('\n');
fprintf('Dynamics complete.\n');

if collapse_detected

    fprintf( ...
    'Collapse onset detected at step %d\n', ...
    collapse_step);

else

    fprintf('No collapse onset detected.\n');

end

end
function dG = compute_instability_flow(G)
% COMPUTE_INSTABILITY_FLOW
%
% BLOCK H — H1
%
% Nonlinear descriptor transport
% with competing basins and
% collapse attractor organization.

% =====================================
% EXTRACT
% =====================================

x = G(:);

gamma = x(1);

T = x(2);

S = x(3);

Psi = x(4);

PiC = x(5);

% =====================================
% STABLE BASIN
% =====================================

stable = [ ...
    0.15
    0.10
    0.10
    0.15
    0.10 ];

% =====================================
% COLLAPSE ATTRACTOR
% =====================================

collapse = [ ...
    2.0
    1.8
    1.5
    2.5
    2.2 ];

% =====================================
% DISTANCES
% =====================================

dStable = norm(x - stable);

dCollapse = norm(x - collapse);

% =====================================
% BASIN WEIGHTS
% =====================================

wStable = exp(-2*dStable);

wCollapse = exp(-1.5*dCollapse);

% normalize
wsum = wStable + wCollapse + eps;

wStable = wStable / wsum;

wCollapse = wCollapse / wsum;

% =====================================
% TRANSPORT TOWARD STABLE BASIN
% =====================================

Fstable = -(x - stable);

% =====================================
% TRANSPORT TOWARD COLLAPSE
% =====================================

Fcollapse = +(collapse - x);

% =====================================
% NONLINEAR INSTABILITY AMPLIFICATION
% =====================================

A = zeros(5,1);

A(1) = 0.8*Psi*T;

A(2) = 0.6*S*Psi;

A(3) = 0.7*PiC;

A(4) = 0.9*gamma*T;

A(5) = 1.2*Psi*S;

% =====================================
% PRECURSOR ESCALATION
% =====================================

if Psi > 0.6

    A = 1.5*A;

end

% =====================================
% COMBINED FLOW
% =====================================

dG = ...
      0.7*wStable*Fstable ...
    + 1.2*wCollapse*Fcollapse ...
    + 0.35*A;

end
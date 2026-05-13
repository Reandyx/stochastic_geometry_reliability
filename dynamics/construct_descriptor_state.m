function G = construct_descriptor_state(varargin)
% CONSTRUCT_DESCRIPTOR_STATE
%
% BLOCK H — H0 FOUNDATION
%
% Constructs canonical normalized
% descriptor-space state vectors
% for stochastic geometry dynamics.
%
% OUTPUT:
%
% G.vector =
% [gamma T S Psi PiC]
%
% G.names =
% descriptor names
%
% G.raw =
% raw descriptor values

% =====================================
% INPUT
% =====================================

descriptor = varargin{1};

% =====================================
% EXTRACT RAW VALUES
% =====================================

gamma = safe_get(descriptor, ...
    'gamma_max', 0);

T = safe_get(descriptor, ...
    'topology_index', 0);

S = safe_get(descriptor, ...
    'spectral_ratio', 0);

Psi = safe_get(descriptor, ...
    'instability_potential', 0);

PiC = safe_get(descriptor, ...
    'collapse_index', 0);

% =====================================
% NORMALIZATION
% =====================================

gamma_n = normalize_positive(gamma);

T_n = normalize_positive(T);

S_n = normalize_positive(S);

Psi_n = normalize_positive(Psi);

PiC_n = normalize_positive(PiC);

% =====================================
% BUILD VECTOR
% =====================================

x = [ ...
    gamma_n
    T_n
    S_n
    Psi_n
    PiC_n ];

% =====================================
% OUTPUT
% =====================================

G = struct();

G.vector = x;

G.names = { ...
    'gamma'
    'topology'
    'spectral'
    'Psi'
    'PiC'};

G.raw.gamma = gamma;
G.raw.topology = T;
G.raw.spectral = S;
G.raw.Psi = Psi;
G.raw.PiC = PiC;

G.dimension = length(x);

end

% =====================================
% HELPER
% =====================================

function x = safe_get(S, field, default)

if isfield(S, field)

    x = S.(field);

    if isempty(x) || isnan(x)
        x = default;
    end

else

    x = default;

end

end

% =====================================
% POSITIVE NORMALIZATION
% =====================================

function y = normalize_positive(x)

y = x / (1 + abs(x));

if isnan(y)
    y = 0;
end

end
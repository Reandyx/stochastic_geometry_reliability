function G = build_geometry_descriptor( ...
    form_result, ...
    sorm_result, ...
    mcs_result, ...
    varargin)
% BUILD_GEOMETRY_DESCRIPTOR
%
% Canonical geometry descriptor for Block B
%
% Combines:
% - curvature metrics
% - topology metrics
% - numerical conditioning
% - approximation quality
%
% Optional inputs:
% varargin{1} = topology struct

% =====================================
% OPTIONAL TOPOLOGY INPUT
% =====================================
topology = struct();

if nargin >= 4
    topology = varargin{1};
end

% =====================================
% INITIALIZE
% =====================================
G = struct();

% =====================================
% BASIC RELIABILITY
% =====================================
G.beta = form_result.beta;

% =====================================
% CURVATURE METRICS
% =====================================
kappa = sorm_result.kappa;

if isempty(kappa) || all(isnan(kappa))

    G.kappa = NaN;

    G.kappa_max = NaN;

    G.gamma_max = NaN;

    G.gamma_rms = NaN;

    G.gamma_mean = NaN;

    G.gamma_std = NaN;

    G.anisotropy = NaN;

else

    kappa_abs = abs(kappa);

    G.kappa = kappa;

    G.kappa_max = max(kappa_abs);

    G.gamma_max = ...
        form_result.beta * max(kappa_abs);

    G.gamma_rms = ...
        form_result.beta * rms(kappa_abs);

    G.gamma_mean = ...
        form_result.beta * mean(kappa_abs);

    G.gamma_std = ...
        form_result.beta * std(kappa_abs);

    G.anisotropy = ...
        max(kappa_abs) / (mean(kappa_abs) + eps);

end

% =====================================
% FORM CONDITIONING
% =====================================
if isfield(form_result, 'cond_H')
    G.cond_H = form_result.cond_H;
else
    G.cond_H = NaN;
end

if isfield(form_result, 'n_iterations')
    G.iterations = form_result.n_iterations;
else
    G.iterations = NaN;
end

if isfield(form_result, 'residual')
    G.residual = form_result.residual;
else
    G.residual = NaN;
end

if isfield(form_result, 'converged')
    G.converged = form_result.converged;
else
    G.converged = false;
end

% =====================================
% APPROXIMATION ERRORS
% =====================================
if isfield(mcs_result, 'Pf') && mcs_result.Pf > 0

    G.form_error = ...
        abs(form_result.Pf - mcs_result.Pf) ...
        / mcs_result.Pf;

    if ~isnan(sorm_result.Pf)

        G.sorm_error = ...
            abs(sorm_result.Pf - mcs_result.Pf) ...
            / mcs_result.Pf;

    else

        G.sorm_error = NaN;

    end

else

    G.form_error = NaN;
    G.sorm_error = NaN;

end

% =====================================
% RAW FAILURE PROBABILITIES
% =====================================
G.Pf_FORM = form_result.Pf;
G.Pf_SORM = sorm_result.Pf;
G.Pf_MCS  = mcs_result.Pf;

% =====================================
% TOPOLOGY METRICS
% =====================================
G.topology_index = NaN;

G.capture_ratio = NaN;

G.capture_single = NaN;

G.capture_multi = NaN;

G.branch_count = NaN;

G.branch_separation = NaN;

if ~isempty(topology)

    if isfield(topology, 'topology_index')
        G.topology_index = topology.topology_index;
    end

    if isfield(topology, 'capture_ratio')
        G.capture_ratio = topology.capture_ratio;
    end

    if isfield(topology, 'capture_single')
        G.capture_single = topology.capture_single;
    end

    if isfield(topology, 'capture_multi')
        G.capture_multi = topology.capture_multi;
    end

    if isfield(topology, 'branch_count')
        G.branch_count = topology.branch_count;
    end

    if isfield(topology, 'branch_separation')
        G.branch_separation = topology.branch_separation;
    end

end

% =====================================
% GEOMETRY CLASSIFICATION
% =====================================
topology_flag = 0;

if ~isnan(G.topology_index)

    if G.topology_index > 0.2
        topology_flag = 1;
    end

end

G.geometry_class = classify_geometry( ...
    G.gamma_max, ...
    topology_flag, ...
    G.Pf_MCS);

end
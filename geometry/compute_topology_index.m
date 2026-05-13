function topology = compute_topology_index( ...
    capture_single, ...
    capture_multi, ...
    varargin)
% COMPUTE_TOPOLOGY_INDEX
%
% Canonical topology metric for Block B
%
% Measures probability-mass fragmentation
% caused by disconnected or multi-branch
% failure geometry.
%
% Inputs:
%
% capture_single :
%     single-point FORM probability capture
%
% capture_multi :
%     multi-point FORM probability capture
%
% Optional:
%
% varargin{1} = branch_count
% varargin{2} = branch_separation
%
% Output:
%
% topology struct

% =====================================
% OPTIONAL INPUTS
% =====================================
branch_count = NaN;
branch_separation = NaN;

if nargin >= 3
    branch_count = varargin{1};
end

if nargin >= 4
    branch_separation = varargin{2};
end

% =====================================
% INITIALIZE
% =====================================
topology = struct();

topology.capture_single = capture_single;
topology.capture_multi  = capture_multi;

topology.branch_count = branch_count;
topology.branch_separation = branch_separation;

% =====================================
% SAFETY
% =====================================
if isnan(capture_single) || ...
   isnan(capture_multi) || ...
   capture_multi <= 0

    topology.topology_index = NaN;
    topology.capture_ratio = NaN;

    return;

end

% =====================================
% CAPTURE RATIO
% =====================================
capture_ratio = ...
    capture_single / capture_multi;

topology.capture_ratio = capture_ratio;

% =====================================
% TOPOLOGY INDEX
% =====================================
% Interpretation:
%
% T = 0
% → single-point FORM captures nearly all
%   probability mass
%
% T → 1
% → strong probability fragmentation /
%   disconnected topology
%
topology.topology_index = ...
    max(0, 1 - capture_ratio);

end
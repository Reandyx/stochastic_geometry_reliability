function eng = engineering_interpretation_manifolds()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK G — ENGINEERING INTERPRETATION\n');
fprintf('=====================================\n');

% =====================================================
% OUTPUT DIRECTORIES
% =====================================================

if ~exist('results/blockG','dir')
    mkdir('results/blockG');
end

if ~exist('results/blockG/figures','dir')
    mkdir('results/blockG/figures');
end

% =====================================================
% LOAD DATA
% =====================================================

fprintf('\nLoading datasets...\n');

S1 = load( ...
'results/blockG/instability_functional.mat');

S2 = load( ...
'results/blockG/collapse_boundary_analysis.mat');

S3 = load( ...
'results/blockG/dynamic_geometry_principles.mat');

fn = fieldnames(S3);

dynamic = S3.(fn{1});

fn1 = fieldnames(S1);
instability = S1.(fn1{1});

fn2 = fieldnames(S2);
collapse = S2.(fn2{1});

fprintf('Datasets loaded.\n');

% =====================================================
% VARIABLES
% =====================================================

Psi = normalize_field(instability.Psi(:));

T = normalize_field(instability.Tn(:));

S = normalize_field(instability.Sn(:));

K = normalize_field(instability.Kn(:));

M = normalize_field(instability.Mn(:));

D = normalize_field(instability.dim(:));

RHO = normalize_field(instability.rho(:));

transition = ...
normalize_field( ...
collapse.transition_potential(:));

collapse_index = ...
normalize_field( ...
collapse.collapse_index(:));

transport = ...
normalize_field( ...
dynamic.transport_mag(:));

evolution = ...
normalize_field( ...
dynamic.evolution_field(:));

% =====================================================
% GRID
% =====================================================

fprintf('\nConstructing engineering manifolds...\n');

N = 140;

x = linspace(0,1,N);
y = linspace(0,1,N);

[X,Y] = meshgrid(x,y);

sigma = 0.09;

% =====================================================
% ENGINEERING ANALOGY FIELDS
% =====================================================

VIB = zeros(size(X));

AERO = zeros(size(X));

FATIGUE = zeros(size(X));

COUPLED = zeros(size(X));

RARE = zeros(size(X));

for i = 1:length(Psi)

    % ---------------------------------
    % vibration coordinates
    % ---------------------------------

    xv = T(i) + 0.35*S(i);

    yv = K(i) + 0.25*M(i);

    % ---------------------------------
    % aeroelastic coordinates
    % ---------------------------------

    xa = transition(i);

    ya = collapse_index(i);

    % ---------------------------------
    % fatigue coordinates
    % ---------------------------------

    xf = D(i);

    yf = RHO(i);

    % ---------------------------------
    % coupled coordinates
    % ---------------------------------

    xc = transport(i);

    yc = evolution(i);

    % ---------------------------------
    % rare-event coordinates
    % ---------------------------------

    xr = Psi(i);

    yr = transition(i);

    % ---------------------------------
    % gaussian kernels
    % ---------------------------------

    KV = gaussian_kernel(X,Y,xv,yv,sigma);

    KA = gaussian_kernel(X,Y,xa,ya,sigma);

    KF = gaussian_kernel(X,Y,xf,yf,sigma);

    KC = gaussian_kernel(X,Y,xc,yc,sigma);

    KR = gaussian_kernel(X,Y,xr,yr,sigma);

    % ---------------------------------
    % nonlinear vibration field
    % ---------------------------------

    VIB = ...
        VIB + ...
        (0.6*Psi(i) + 0.4*transport(i)) ...
        * KV;

    % ---------------------------------
    % aeroelastic coupling field
    % ---------------------------------

    AERO = ...
        AERO + ...
        (0.7*collapse_index(i) ...
        + 0.3*transition(i)) ...
        * KA;

    % ---------------------------------
    % fatigue accumulation field
    % ---------------------------------

    FATIGUE = ...
        FATIGUE + ...
        (0.5*evolution(i) ...
        + 0.5*Psi(i)) ...
        * KF;

    % ---------------------------------
    % coupled-system field
    % ---------------------------------

    COUPLED = ...
        COUPLED + ...
        (0.5*transport(i) ...
        + 0.5*collapse_index(i)) ...
        * KC;

    % ---------------------------------
    % rare-event escalation field
    % ---------------------------------

    RARE = ...
        RARE + ...
        (0.8*Psi(i) ...
        + 0.2*collapse_index(i)) ...
        * KR;

end

% =====================================================
% NORMALIZATION
% =====================================================

VIB      = normalize_field(VIB);
AERO     = normalize_field(AERO);
FATIGUE  = normalize_field(FATIGUE);
COUPLED  = normalize_field(COUPLED);
RARE     = normalize_field(RARE);

% =====================================================
% UNIFIED ENGINEERING FIELD
% =====================================================

UNIFIED = ...
      0.25*VIB ...
    + 0.20*AERO ...
    + 0.20*FATIGUE ...
    + 0.20*COUPLED ...
    + 0.15*RARE;

UNIFIED = normalize_field(UNIFIED);

% =====================================================
% FIGURE 1
% NONLINEAR VIBRATION LANDSCAPE
% =====================================================

figure;

surf(X,Y,VIB, ...
'EdgeColor','none');

hold on;

contour3(X,Y,VIB,16,'k');

xlabel('Fragmentation-compression');

ylabel('Conditioning-multiplicity');

zlabel('Amplification intensity');

title('Nonlinear Instability Energy Landscape');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/nonlinear_energy_landscape.png');

% =====================================================
% FIGURE 2
% AEROELASTIC COUPLING MANIFOLD
% =====================================================

figure;

surf(X,Y,AERO, ...
'EdgeColor','none');

hold on;

contour3(X,Y,AERO,16,'k');

xlabel('Transition potential');

ylabel('Collapse organization');

zlabel('Coupling escalation');

title('Aeroelastic Coupling Manifold');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/aeroelastic_manifold.png');

% =====================================================
% FIGURE 3
% FATIGUE PROPAGATION LANDSCAPE
% =====================================================

figure;

surf(X,Y,FATIGUE, ...
'EdgeColor','none');

hold on;

contour3(X,Y,FATIGUE,18,'k');

xlabel('Normalized dimension');

ylabel('Normalized dependence');

zlabel('Accumulation intensity');

title('Fatigue Propagation Landscape');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/fatigue_landscape.png');

% =====================================================
% FIGURE 4
% COUPLED-SYSTEM VULNERABILITY
% =====================================================

figure;

surf(X,Y,COUPLED, ...
'EdgeColor','none');

hold on;

contour3(X,Y,COUPLED,18,'k');

xlabel('Transport organization');

ylabel('Evolution organization');

zlabel('Vulnerability intensity');

title('Coupled-System Vulnerability Atlas');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/coupled_vulnerability_atlas.png');

% =====================================================
% FIGURE 5
% RARE-EVENT ESCALATION SURFACE
% =====================================================

figure;

surf(X,Y,RARE, ...
'EdgeColor','none');

hold on;

contour3(X,Y,RARE,[0.25 0.50 0.75], ...
'k','LineWidth',2);

xlabel('Instability potential');

ylabel('Transition potential');

zlabel('Escalation intensity');

title('Rare-Event Escalation Surface');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/rare_event_surface.png');

% =====================================================
% FIGURE 6
% UNIFIED ENGINEERING ATLAS
% =====================================================

figure;

surf(X,Y,UNIFIED, ...
'EdgeColor','none');

hold on;

contour3(X,Y,UNIFIED,20,'k');

xlabel('Unified geometry coordinate');

ylabel('Unified instability coordinate');

zlabel('Engineering interpretation field');

title('Unified Engineering Geometry Atlas');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/unified_engineering_atlas.png');

% =====================================================
% STORE
% =====================================================

eng = struct();

eng.VIB = VIB;

eng.AERO = AERO;

eng.FATIGUE = FATIGUE;

eng.COUPLED = COUPLED;

eng.RARE = RARE;

eng.UNIFIED = UNIFIED;

% =====================================================
% SAVE
% =====================================================

save( ...
'results/blockG/engineering_interpretation_manifolds.mat', ...
'eng');

fprintf('\n');
fprintf('=====================================\n');
fprintf('ENGINEERING INTERPRETATION COMPLETE\n');
fprintf('=====================================\n');

fprintf('\nSaved:\n');

fprintf('results/blockG/engineering_interpretation_manifolds.mat\n');

fprintf('\nFigures saved to:\n');

fprintf('results/blockG/figures/\n');

end

% =====================================================
% GAUSSIAN KERNEL
% =====================================================

function K = gaussian_kernel(X,Y,x0,y0,sigma)

dx = X - x0;

dy = Y - y0;

r2 = dx.^2 + dy.^2;

K = exp(-r2/(2*sigma^2));

end

% =====================================================
% NORMALIZATION
% =====================================================

function y = normalize_field(x)

xmin = min(x(:));

xmax = max(x(:));

y = (x - xmin) ./ (xmax - xmin + eps);

end
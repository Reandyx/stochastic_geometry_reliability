function X = sample_inputs(problem, N)

d = problem.dimension;

% =====================================
% DEPENDENT GAUSSIAN COPULA
% =====================================

if isfield(problem, 'copula')

    copula = lower(problem.copula.type);

    rho = problem.copula.rho;

    % ---------------------------------
    % GAUSSIAN COPULA
    % ---------------------------------
    
    if strcmp(copula, 'gaussian')

        % Correlation matrix

        R = zeros(d);

        for i = 1:d
            for j = 1:d

                R(i,j) = rho^(abs(i-j));

            end
        end

        % Cholesky factor

        L = chol(R, 'lower');

        % Correlated Gaussian samples

        Z = randn(N,d);

        X = Z * L';

    % ---------------------------------
    % t-COPULA
    % ---------------------------------

    elseif strcmp(copula, 't')

        nu = problem.copula.nu;

        R = zeros(d);

        for i = 1:d
            for j = 1:d

                R(i,j) = rho^(abs(i-j));

            end
        end

        L = chol(R, 'lower');

        Z = randn(N,d);

        chi2 = chi2rnd(nu, N, 1);

        scale = sqrt(nu ./ chi2);

        X = (Z * L') .* scale;

    else

        error('Unsupported copula type');

    end

    % ---------------------------------
    % APPLY MARGINAL PARAMETERS
    % ---------------------------------

    for i = 1:d

        X(:,i) = ...
            problem.mu(i) ...
            + problem.sigma(i) .* X(:,i);

    end

    return;

end

% =====================================
% ORIGINAL INDEPENDENT SAMPLING
% =====================================

X = zeros(N, d);

for i = 1:d

    dist = lower(problem.dist{i});

    mu = problem.mu(i);

    sigma = problem.sigma(i);

    switch dist

        % =====================================
        % NORMAL
        % =====================================

        case 'normal'

            X(:,i) = ...
                mu + sigma .* randn(N,1);

        % =====================================
        % LOGNORMAL
        % =====================================

        case 'lognormal'

            sigma_ln = ...
                sqrt(log(1 + (sigma/mu)^2));

            mu_ln = ...
                log(mu) - 0.5*sigma_ln^2;

            X(:,i) = ...
                lognrnd(mu_ln, sigma_ln, N, 1);

        % =====================================
        % GUMBEL
        % =====================================

        case 'gumbel'

            beta_g = ...
                sigma * sqrt(6)/pi;

            mu_g = ...
                mu - 0.5772156649 * beta_g;

            U = rand(N,1);

            X(:,i) = ...
                mu_g - beta_g .* log(-log(U));

        otherwise

            error('Unsupported distribution');

    end

end

end
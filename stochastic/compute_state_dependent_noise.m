function sigma = compute_state_dependent_noise(Psi,T, PiC)

% =====================================
% STATE-DEPENDENT STOCHASTICITY
% =====================================

sigma0 = 0.015;

sigma1 = 0.060;

sigma2 = 0.040;

sigma3 = 0.050;

sigma = ...
      sigma0 ...
    + sigma1*Psi ...
    + sigma2*T ...
    + sigma3*PiC;

sigma = max(sigma,0);

end
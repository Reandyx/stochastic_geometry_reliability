function H = compute_instability_memory(H_prev, Psi, dt)

% =====================================
% INSTABILITY MEMORY EVOLUTION
% =====================================

memory_decay = 0.003;

H = ...
      H_prev ...
    + Psi*dt ...
    - memory_decay*H_prev*dt;

H = max(H,0);

end
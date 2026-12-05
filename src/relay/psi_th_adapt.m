function th = psi_th_adapt(psi_th, k, omega2_s, omega2_d, v_ref2)
%PSI_TH_ADAPT  Mobility-adjusted SNR threshold of relay mode 1 (Eq. 71).
%
%   th = PSI_TH_ADAPT(psi_th, k, omega2_s, omega2_d, v_ref2)
%       th = psi_th * (1 + k (omega2_s + omega2_d) / v_ref2)^(-1)
%   (linear units). k = 0.5 in the paper; v_ref2 is not given (ASSUMED).

th = psi_th ./ (1 + k * (omega2_s + omega2_d) / v_ref2);
end

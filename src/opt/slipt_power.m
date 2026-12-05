function Ph = slipt_power(hop, pw, P)
%SLIPT_POWER  Mean power harvested by a UAV receiver from the FSO beam (SLIPT, Eq. 53-57).
%
%   Ph = SLIPT_POWER(hop, pw, P)   [W]
%     hop  one element of build_path, pw optical transmit power [W]
%   With biased OOK the photodiode's DC component is routed to the energy
%   harvester; its mean electrical output is
%       Ph = eta * W0 * 10^(-loss_dB/10) * A0 * (1 - p_aoa)
%   (mean received optical power: Beer-Lambert loss, geometric collection
%   A0, unit-mean turbulence, AoA loss), eta = P.opt.slipt_eta (ASSUMED).
%   This is mW-level, i.e. tiny against the ~100 W hover power: see README.

F = hop.fso;
Ph = P.opt.slipt_eta * pw * 10^(-F.loss_dB / 10) * F.pe.A0 * (1 - F.p_aoa);
end

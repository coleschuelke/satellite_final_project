function [compensated] = coarseCompensateDoppler(data, beta, p)
  
  Ts = 1/p.sl.Fs;
  tVec_sfo = (0:(p.sl.Nspf-1)).' * Ts / (1-beta); % New time grid

  % Don't resample because of distortion

  data = data(1:p.sl.Nspf);

  % Complex Exponential (CFO Correction)
  compensated = data .* exp(1j * 2 * pi * beta * p.Fchannel * tVec_sfo);
end

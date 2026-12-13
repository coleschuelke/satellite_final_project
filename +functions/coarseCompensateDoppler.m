function [compensated] = coarseCompensateDoppler(data, beta, p)
  
  Ns = length(data);
  Ts = 1/p.sl.Fs;
  tVec = (0:(Ns-1)).' * Ts; % Original time vector
  tVec_sfo = (0:(p.sl.Nspf-1)).' * Ts / (1-beta); % New time grid

  % Resample (SFO correction)
  % resampled = interp1(tVec, data, tVec, 'spline'); % PUT TVECSFO BACK
  % resampled = resample(data, tVec, (1-beta)*p.sl.Fs);
  % resampled = resampled(1:p.sl.Nspf);

  data = data(1:p.sl.Nspf);

  % Complex Exponential (CFO Correction)
  compensated = data .* exp(1j * 2 * pi * beta * p.Fchannel * tVec_sfo);
end

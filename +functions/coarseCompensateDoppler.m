function [compensated] = coarseCompensateDoppler(data, Fs, Fc, beta, N_out)
  
  Ns = length(data);
  Ts = 1/Fs;
  tVec = (0:(Ns-1)) * Ts; % Original time vector
  tVec_sfo = (0:(N_out-1)) * Ts / (1-beta); % New time grid

  % Resample (SFO correction)
  resampled = interp1(tVec, data, tVec_sfo, 'spline');

  % Complex Exponential (CFO Correction)
  tVec_cfo = tVec(1:N_out);
  compensated = resampled .* exp(1j * 2 * pi * beta * Fc * tVec_cfo);
end

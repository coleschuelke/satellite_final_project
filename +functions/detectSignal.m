function [detected, thresh, Z] = detectSignal(Sk,pfa,p)
%DETECTSIGNAL Summary of this function goes here
%   Detailed explanation goes here

% Normalize Sk by variance and power in LR
powerLR = sum(abs(p.ss).^2);

Sk_norm = Sk / (p.sig_sigiq * sqrt(powerLR));

Z = abs(Sk_norm).^2; % Sum of real and complex Gaussians

thresh = chi2inv(1-pfa,2);

detected = any(abs(Z) > thresh, 'all');

end
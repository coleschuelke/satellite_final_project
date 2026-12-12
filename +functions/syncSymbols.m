function [syncSyms, tau, phi] = syncSymbols(symData, tau1, p)
%SYNCSYMBOLS Summary of this function goes here
%   Detailed explanation goes here

% Get just the pilots
truePilots = functions.genPilots(p);

W_p = symData(p.matPilots, 2:end) .* conj(truePilots(p.matPilots, 2:end));
w = 2 * pi * p.dk(p.kPilots).' * p.sl.F;

% Newtons method to find tau
tau = zeros(1, size(W_p, 2));
t_curr = tau1;
for col = 1:size(W_p, 2)
    wp = W_p(:, col);
    for iter = 1:4
        we  = wp .* exp(1j * w * t_curr);
        S   = sum(we);
        dS  = sum((1j * w) .* we);
        d2S = sum(-(w.^2)  .* we);
        t_curr = t_curr - real(conj(S) * dS) / (abs(dS)^2 + real(conj(S) * d2S));
    end
    tau(col) = t_curr;
end

% Get the phis that follow
phi = angle(sum(W_p .* exp(1j * (w * tau)), 1));

% fit linear tau
% x = 1:length(tau);
% fit = polyfit(x, tau, 1);
% tau = fit(2) + fit(1) * x;

% Remove residual timing and phase errors
e = exp(1j * 2 * pi * p.dk(p.k).' .* tau* p.sl.F) .* exp(-1j*phi);
s = symData(:, 2:end) .* e;
syncSyms = symData;
syncSyms(:, 2:end) = s;


end
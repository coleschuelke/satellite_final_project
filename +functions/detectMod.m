function [modSchemes, sigma2Est] = detectMod(syncSyms, p)
%DETECTMODULATION Classify each OFDM symbol via profiled ALRT (per-symbol ML sigma2).
%   syncSyms   : [1024 x 302] equalized & phase-aligned frame
%   p          : params object
%   modSchemes : [1 x 302] categorical vector ("PSS","QPSK","4QAM","16QAM","32QAM")
%   sigma2Est  : [1 x 302] estimated per-symbol error variance for winning modulation

% 1. Unit-power constellations
C_qpsk = [1, 1j, -1, -1j];
C_4qam = C_qpsk * exp(1j * pi / 4);

[I16, Q16] = meshgrid([-3 -1 1 3]);
C_16qam = (I16(:) + 1j * Q16(:)).' / sqrt(10);

[I32, Q32] = meshgrid([-5 -3 -1 1 3 5]);
isCorner = (abs(I32) == 5) & (abs(Q32) == 5);
C_32qam = (I32(~isCorner) + 1j * Q32(~isCorner)).' / sqrt(20);

constellations = {C_qpsk, C_4qam, C_16qam, C_32qam};
labels = ["QPSK", "4QAM", "16QAM", "32QAM"];

% 2. Profiled log-likelihood per symbol & constellation
Y = syncSyms(p.matInfo, 2:end);          % 1004 x 301
nConst = numel(constellations);
nSym   = size(Y, 2);

scores  = zeros(nConst, nSym);
sigmas  = zeros(nConst, nSym);

for m = 1:nConst
    C = reshape(constellations{m}, 1, 1, []);
    dist2 = abs(Y - C).^2;               % 1004 x 301 x |C|

    % Initialize per-symbol variance from nearest-point MSE
    s2 = max(mean(min(dist2, [], 3), 1), 1e-4);

    % 5 vectorized EM iterations for ML sigma^2 under this constellation
    for iter = 1:5
        logW    = -dist2 ./ s2;
        maxLogW = max(logW, [], 3);
        W       = exp(logW - maxLogW);
        resp    = W ./ sum(W, 3);
        s2      = max(mean(sum(resp .* dist2, 3), 1), 1e-4);
    end

    % Exact Gaussian-mixture log-likelihood at converged s2
    logW    = -dist2 ./ s2;
    maxLogW = max(logW, [], 3);
    ll      = maxLogW + log(mean(exp(logW - maxLogW), 3)) - log(pi * s2);

    scores(m, :) = sum(ll, 1);
    sigmas(m, :) = s2;
end

[~, bestIdx] = max(scores, [], 1);

% 3. Assemble outputs (col 1 is time-domain PSS)
modStr = ["PSS", labels(bestIdx)];
modSchemes = categorical(modStr, ["PSS", labels], 'Ordinal', true);

winSigmas = sigmas(sub2ind([nConst, nSym], bestIdx, 1:nSym));
sigma2Est = [NaN, winSigmas];
end
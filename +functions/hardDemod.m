function X_hat = hardDemod(syncSyms, modSchemes, p)
%HARDDEMOD Hard-decode a compensated Starlink frame to nearest constellation points.
%   syncSyms   : [N x Nsympf] equalized & phase-aligned frame (1024 x 302)
%   modSchemes : [1 x Nsympf] categorical/string labels from detectModulation
%   p          : params object
%   X_hat      : [N x Nsympf] hard-decoded symbols (gutters and PSS col = 0)

% 1. Unit-power constellations (matching detectModulation & Qin et al., Eq. 45)
C_qpsk = [1, 1j, -1, -1j];
C_4qam = C_qpsk * exp(1j * pi / 4);

[I16, Q16] = meshgrid([-3 -1 1 3]);
C_16qam = (I16(:) + 1j * Q16(:)).' / sqrt(10);

[I32, Q32] = meshgrid([-5 -3 -1 1 3 5]);
isCorner = (abs(I32) == 5) & (abs(Q32) == 5);
C_32qam = (I32(~isCorner) + 1j * Q32(~isCorner)).' / sqrt(20);

constMap = { ...
    "QPSK",  C_qpsk; ...
    "4QAM",  C_4qam; ...
    "16QAM", C_16qam; ...
    "32QAM", C_32qam};

X_hat = zeros(p.sl.N, p.sl.Nsympf);

% 2. Hard-decode non-pilot data subcarriers (cols 2:end) by detected modulation
for m = 1:size(constMap, 1)
    label = constMap{m, 1};
    C     = constMap{m, 2};

    cols = find(modSchemes == label);
    cols(cols == 1) = []; % Exclude PSS
    if isempty(cols)
        continue;
    end

    Y_sub = syncSyms(p.matInfo, cols);
    X_hat(p.matInfo, cols) = nearestPoint(Y_sub, C);
end

% 3. Hard-decode pilot subcarrier positions separately
%    - Col 2 (SSS): QPSK across all loaded subcarriers (no edge pilots on SSS)
%    - Cols 3:end: edge pilots are always 4QAM regardless of symbol modulation
X_hat(p.matPilots, 2)     = nearestPoint(syncSyms(p.matPilots, 2), C_qpsk);
X_hat(p.matPilots, 3:end-1) = nearestPoint(syncSyms(p.matPilots, 3:end), C_4qam);

end

function X_dec = nearestPoint(Y, C)
% Map each element of Y to its nearest constellation point in row vector C
C3 = reshape(C, 1, 1, []);
[~, idx] = min(abs(Y - C3), [], 3);
X_dec = C(idx);
end
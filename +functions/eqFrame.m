function [eqSymbols, H_smooth] = eqFrame(symData,p)
%EQFRAME Summary of this function goes here
%   Detailed explanation goes here

% TODO: might make some plots to convince myself of this stuff
% This is working but wow it needs to be cleaned up and done on my terms

% This should also remove most of the spinning

% get the SSS symbols
[~, X_1] = functions.genSss(); % True
YBar_1 = symData(:, 2); % Estimated

% Arrange in frequency order
X_1 = X_1;
YBar_1 = YBar_1;

% ML estimate of tau
W = YBar_1 .* conj(X_1); 
W_shifted = fftshift(W);

pFact = 16; %  Make the evaluation grid finer
M = p.sl.N*pFact;
s = abs(ifft(W_shifted, M));

[~, mIdx] = max(s);
mIdx = mIdx - 1;
if mIdx >= M/2
    mIdx = mIdx - M; % wrap negative delays
end
dtau = 1 / (M*p.sl.F); % TODO: think about
tauCoarse = mIdx * dtau;
dk = p.dk(p.kLoaded);
dk = dk(:);

% Search beyond the discrete bins of the DFT
objFun = @(tau) -abs(sum(W(3:1022) .* exp(1j * 2 * pi * dk * p.sl.F * tau)));
tauHat = fminbnd(objFun, tauCoarse - dtau, tauCoarse + dtau);

expTau = exp(1j * 2 * pi * dk * p.sl.F * tauHat);

YHat_1 = YBar_1(3:1022) .* expTau; % Apply estimate

H = YHat_1 ./ X_1(3:1022); % Channel transfer function

H = fftshift(H); % In frequency order with no gutter

H_smooth = smoothdata(H, 'sgolay', 'SamplePoints', sort(dk)); % Smooth the TF 
H_smooth = fftshift(H_smooth); % Back to fft order, still no gutter

H0 = (3 * H_smooth(1) + 2 * H_smooth(end)) / 5; % interpolate for H0
H_smooth = H_smooth / H0; % Normalize

% Estimate Z 
CKl = length(X_1);
gHat = (1 / CKl) * sum(abs(YBar_1(3:1022) ./ H_smooth).^2);
thetaHat = angle(sum((YBar_1(3:1022) ./ H_smooth) .* conj(X_1(3:1022))));

Z = sqrt(gHat) * exp(1j * thetaHat);

eqSymbols = symData(3:1022, :) ./ (Z*H_smooth); % Throws away the gutters 
end
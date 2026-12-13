function [eqSymbols, tauHat] = eqFrame(symData,plotH,p)
%EQFRAME Summary of this function goes here
%   Detailed explanation goes here

% TODO: might make some plots to convince myself of this stuff
% This is working but wow it needs to be cleaned up and done on my terms

% This should also remove most of the spinning

% get the SSS symbols (in fft order)
[~, X_1] = functions.genSss(); % True
YBar_1 = symData(:, 2); % Estimated

% Trim subcarriers
XLoaded = X_1(p.matLoaded);
YLoaded = YBar_1(p.matLoaded);

% ML estimation of tau
W = YBar_1 .* conj(X_1); % Includes gutters
WLoaded = W(p.matLoaded);
W_shifted = fftshift(W); % Frequency order, gutters central

pFact = 16; %  Make the evaluation grid finer
M = p.sl.N*pFact;
spectrum = abs(ifft(W_shifted, M)); % Gutters central

[~, mIdx] = max(spectrum);
mIdx = mIdx - 1;
if mIdx >= M/2
    mIdx = mIdx - M; % wrap negative delays
end
dtau = 1 / (M*p.sl.F);
tauCoarse = mIdx * dtau;


dkLoaded = p.dk(p.kLoaded); % map k to frequency
dkLoaded = dkLoaded(:);

% Search beyond the discrete bins of the DFT
objFun = @(tau) -abs(sum(WLoaded .* exp(1j * 2 * pi * dkLoaded * p.sl.F * tau)));
tauHat = fminbnd(objFun, tauCoarse - dtau, tauCoarse + dtau);

expTauLoaded = exp(1j * 2 * pi * dkLoaded * p.sl.F * tauHat);

YLoaded = YLoaded .* expTauLoaded; % Apply correction

HLoaded = YLoaded ./ XLoaded; % Channel transfer function

HLoadedFreq = fftshift(HLoaded); % In frequency order with no gutter

H_smoothFreq = smoothdata(HLoadedFreq, 'sgolay', 31, 'SamplePoints', sort(dkLoaded)); % Smooth the TF 
H_smooth = fftshift(H_smoothFreq); % Back to fft order, still no gutter

H0 = (3 * H_smooth(1) + 2 * H_smooth(end)) / 5; % interpolate for H0
H_smooth = H_smooth / H0; % Normalize

% Estimate Z 
gHat = (1 / length(XLoaded)) * sum(abs(YLoaded ./ H_smooth).^2);
thetaHat = angle(sum((YLoaded ./ H_smooth) .* conj(XLoaded)));

Z = sqrt(gHat) * exp(1j * thetaHat);

eqSymbols = zeros(size(symData));

eqSymbols(p.matLoaded, :) = symData(p.matLoaded, :) ./ (Z*H_smooth); % Throws away the gutters 

if plotH
    figure;
    subplot(211);
    plot(abs(fftshift(H_smooth)));
    ylabel('|H|')
    title('Channel Response');
    subplot(212);
    plot(rad2deg(angle(fftshift(H_smooth))));
    ylabel('Phase (deg)')
    xlabel('Subcarrier index d[k]')
end
end
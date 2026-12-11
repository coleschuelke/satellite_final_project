function [eqSymbols, H_smooth] = eqFrame(symData,X_1,p)
%EQFRAME Summary of this function goes here
%   Detailed explanation goes here

% This should also remove most of the spinning

% TODO: also need to exclude gutter (and pilots?)

YBar_1 = symData(:, 2);

expTau = YBar_1 .* conj(X_1); % ML estimate of tau

YHat_1 = YBar_1 .* expTau; % Apply estimate % TODO: get dk and understand why this is a ML estimator for tau

H = YHat_1 ./ X_1; % Channel transfer function 

H_smooth = filter(H); % Smooth the TF % TODO: make an actual filter

H_smooth = H_smooth / H_smooth(1); % Normalize

% Estimate Z 
gHat = (1 / length(Kl)) * sum(abs(YHat_1 ./ H_smooth).^2);
thetaHat = angle(sum((YHat_1 ./ H_smooth) .* conj(X_1)));

Z = sqrt(gHat) * exp(1j * thetaHat);

eqSymbols = symData ./ (Z*H_smooth) * ones(1, size(symData, 2));
end
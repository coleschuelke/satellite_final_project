function [signalPowerNorm] = timeDomainPower(rawData)
%TIMEDOMAINPOWER Summary of this function goes here
%   Detailed explanation goes here
signalPower = abs(rawData).^2; % Needs normalizing
signalPowerNorm = signalPower / norm(signalPower);
end
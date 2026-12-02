function [pxx, w] = powerSpectrum(rawData)
%POWERSPECTRUM Summary of this function goes here
%   Detailed explanation goes here
[pxx, w] = pwelch(rawData);
end
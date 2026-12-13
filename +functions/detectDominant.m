function [dominant] = detectDominant(frameData,p)
%DETECTDOMINANT Summary of this function goes here
%   Detailed explanation goes here

framePower = sum(abs(frameData).^2);

dominant = framePower >= 0.75 * p.domFramePower;


end
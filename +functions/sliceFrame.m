function [syms] = sliceFrame(frameData, p)
%SLICEFRAME Summary of this function goes here
%   Detailed explanation goes here

% Trim the last incomplete frame
frameData = frameData(1:(p.sl.N+p.sl.Ng)*p.sl.Nsympf);

syms = reshape(frameData, p.sl.N+p.sl.Ng, p.sl.Nsympf);

end
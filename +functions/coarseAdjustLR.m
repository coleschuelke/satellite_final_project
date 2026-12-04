function [LR, n, t] = coarseAdjustLR(beta, Fc, Ts)
%COARSEADJUSTLR Summary of this function goes here
%   Detailed explanation goes here

LR = [functions.genPss(); functions.genSss()];

n = (0:(length(LR)-1)).'; % Construct as col vector
t = n * Ts;

beta = beta(:).'; % Force row vector

LR = LR .* exp(-1j * 2 * pi * Ts * Fc* beta .* n);

end
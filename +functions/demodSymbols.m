function [XiMat] = demodSymbols(symData, p)
%DEMODSYMBOL Summary of this function goes here
%   Detailed explanation goes here

% Wipe off the cyclic prefix
symData = symData(p.sl.Ng+1:end, :);
XiMat = fft(symData, [], 1);

end
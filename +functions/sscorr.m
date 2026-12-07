function [cVec, lagVec] = sscorr(sig)
%SSCORR correlate a signal with the full starlink synchronization sequence

pss = functions.genPss();
sss = functions.genSss();

ss = [pss; sss];

N = max(length(sig), length(ss));

[cVec, lagVec] = xcorr(sig, ss);
% Retain nonnegative lags from the full correlation result.
cVec = cVec(N:end);
lagVec = lagVec(N:end);
end
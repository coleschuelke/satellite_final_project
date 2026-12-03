function [cVec, lagVec] = sscorr(sig)
%SSCORR correlate a signal with the full starlink synchronization sequence

pss = functions.genPss();
sss = functions.genSss();

ss = [pss; sss];

[cVec, lagVec] = xcorr(sig, ss);
end
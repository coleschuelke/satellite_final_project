function [detected,frameStart,cfoEst] = acqNextFrame(data,lastFrameStart,lastCFO,p)
%ACQNEXTFRAME Summary of this function goes here
%   Detailed explanation goes here

sampleHalfWindow = 5;
cfoHalfWindow = 5e-6;
betaStep = 1e-6;

% Step forward to expected next frame start
nextFrameStart = lastFrameStart + p.sl.Nspf;
betaVals = (lastCFO-cfoHalfWindow):betaStep:(lastCFO+cfoHalfWindow);

% Adjust the local replicas
LRs = functions.coarseAdjustLR(betaVals, p.Fchannel, 1/p.sl.Fs);
Nlr = size(LRs, 1);

% Extract shifted frame data
lags = -sampleHalfWindow:sampleHalfWindow;
startIdx = nextFrameStart-sampleHalfWindow;
endIdx = nextFrameStart+sampleHalfWindow+Nlr-1;

% Bounds check (if data is a full stream)
if startIdx < 1 || endIdx > length(data)
    detected = false; frameStart = NaN; cfoEst = NaN;
    return;
end

idxGrid = (0:Nlr-1).' + (lags + nextFrameStart);
lagMat = data(idxGrid);

% Correlate over small window and take max correlation peak
ambVals = lagMat' * LRs;

% False alarm if any values exceed the threshold
pfaMax = p.pfa / numel(ambVals);
[detected, thresh, Z] = functions.detectSignal(ambVals,pfaMax,p);

if detected
    [~, maxIdx] = max(abs(ambVals(:)));
    [row, col] = ind2sub(size(ambVals), maxIdx);

    cfoEst = betaVals(col);
    frameStart = nextFrameStart + lags(row);
    % functions.plotAmbSurf(Z, betaVals, thresh, p, lags)
else
    % No frame, so just move on
    cfoEst = lastCFO;
    frameStart = nextFrameStart;
end



end
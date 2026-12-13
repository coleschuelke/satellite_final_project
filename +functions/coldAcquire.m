function [detected,frameStart,cfoEst] = coldAcquire(data,nAcqFrames,betaVals,p,plotCFO,plotAmb)
%COLDACQUIRE Summary of this function goes here
%   Detailed explanation goes here

nAcqSamps = nAcqFrames * p.sl.Nspf;
acqData = data(1:nAcqSamps);

corrLen = length(acqData)+length(p.ss)-1;

nfft = 2^nextpow2(corrLen);
ambVals = zeros(nfft, length(betaVals));
chunkSize = 100;

for idx = 1:chunkSize:length(betaVals)
    endIdx = min(idx+chunkSize-1, length(betaVals));
    bChunk = betaVals(idx:endIdx);

    LRs = functions.coarseAdjustLR(bChunk, p.Fchannel, 1/p.sl.Fs);
    xc = ifft(fft(acqData, nfft) .* conj(fft(LRs, nfft)), nfft);

    ambVals(:, idx:endIdx) = xc;
end

ambVals = ambVals(1:corrLen, :);



% Find first signal above the threshold
pfaAdjusted = p.pfa / numel(ambVals);

[detected, thresh, Z] = functions.detectSignal(ambVals,pfaAdjusted,p);

if detected
    lagVals = max(Z, [], 2);
    firstCross = find(lagVals > thresh, 1); % Leading edge of the first peak

    Z_search = Z(firstCross:min(firstCross+length(p.ss), size(Z, 1)), :);

    [~, Idx] = max(Z_search(:));
    [relLagIdx, cfoIdx] = ind2sub(size(Z_search), Idx);

    cfoEst = betaVals(cfoIdx);
    frameStart = firstCross+relLagIdx-1;
    fprintf('Boom! Got it!\n');
else
    cfoEst = NaN;
    frameStart = NaN;
    error("Not able to acquire signal!\n")
end

if plotCFO
    cfoVals = max(abs(ambVals), [], 1);
    [~, maxIdx] = max(cfoVals);

    figure;
    hold on;
    plot(betaVals, abs(cfoVals));
    xline(betaVals(maxIdx), 'r--');
    title('CFO Estimation');
    xlabel('Beta');
    ylabel('Max Correlation Value');
end

if plotAmb
    functions.plotAmbSurf(Z, betaVals, thresh, p);
end

end
function [detected, cfoEst,frameStart] = coldAcquire(data,nAcqFrames,betaVals,p,plotCFO,plotAmb)
%COLDACQUIRE Summary of this function goes here
%   Detailed explanation goes here

nAcqSamps = nAcqFrames * p.sl.Nspf;
acqData = data(1:nAcqSamps);

nfft = 2^nextpow2(2*length(acqData)-1);
ambVals = zeros(length(betaVals), nfft);
chunkSize = 100;

for idx = 1:chunkSize:length(betaVals)
    endIdx = min(idx+chunkSize-1, length(betaVals));
    bChunk = betaVals(idx:endIdx);

    LRs = functions.coarseAdjustLR(bChunk, p.Fchannel, 1/p.sl.Fs);
    xc = ifft(fft(acqData, nfft) .* conj(fft(LRs, nfft)), nfft);

    ambVals(idx:endIdx, :) = xc.';
end

if plotCFO
    cfoVals = max(ambVals, [], 2);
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

    % Plot the 2D ambiguity surface
    % Take magnitude (ambiguity surface is typically |xc| or |xc|^2)
    Z = abs(ambVals);
    dsFactor = 50;
    nBins = floor(nfft / dsFactor);
    Z_ds = squeeze(max(reshape(Z(:, 1:nBins*dsFactor), size(Z,1), dsFactor, nBins), [], 2));
    lags = ((0:nBins-1) * dsFactor + dsFactor/2) / p.sl.Fs;
    
    [X, Y] = meshgrid(lags, betaVals);
    figure;
    surf(X, Y, Z_ds, 'EdgeColor', 'none');
    view(2); colorbar;
    xlabel('Delay / Lag (s)'); ylabel('\beta'); zlabel('Correlation Magnitude');

end



% Find first signal above the threshold % TODO: Turn this statistical
% Also right now this does not necessarily find the first frame
[~, idx] = max(abs(ambVals(:)));
[row, col] = ind2sub(size(ambVals), idx);

cfoEst = betaVals(row);
frameStart = col;

detected = true;
end
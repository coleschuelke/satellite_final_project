function [detected,frameStart,cfoEst] = coldAcquire(data,nAcqFrames,betaVals,p,plotCFO,plotAmb)
%COLDACQUIRE Summary of this function goes here
%   Detailed explanation goes here

nAcqSamps = nAcqFrames * p.sl.Nspf;
acqData = data(1:nAcqSamps);

nfft = 2^nextpow2(length(acqData)+length(p.ss)-1);
ambVals = zeros(nfft, length(betaVals));
chunkSize = 100;

for idx = 1:chunkSize:length(betaVals)
    endIdx = min(idx+chunkSize-1, length(betaVals));
    bChunk = betaVals(idx:endIdx);

    LRs = functions.coarseAdjustLR(bChunk, p.Fchannel, 1/p.sl.Fs);
    xc = ifft(fft(acqData, nfft) .* conj(fft(LRs, nfft)), nfft);

    ambVals(:, idx:endIdx) = xc;
end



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
    dsFactor = 50;
    nBins = floor(nfft / dsFactor);
    
    % Max-pool along dimension 1 (lags), yielding [nBins x length(betaVals)]
    Z_ds = squeeze(max(reshape(Z(1:nBins*dsFactor, :), dsFactor, nBins, []), [], 1));
    lags = ((0:nBins-1) * dsFactor + dsFactor/2) / p.sl.Fs;

    Z_dB = 10*log10(max(Z_ds, eps));
    thresh_dB = 10*log10(thresh);
    
    % Keep Delay on X-axis and Beta on Y-axis (transpose Z_ds to match)
    [X, Y] = meshgrid(lags, betaVals);
    figure;
    surf(X, Y, Z_dB.', 'EdgeColor', 'none');
    hold on;
    % Horizontal threshold plane
    patch([lags(1) lags(end) lags(end) lags(1)], ...
          [betaVals(1) betaVals(1) betaVals(end) betaVals(end)], ...
          thresh_dB * ones(1, 4), ...
          'r', 'FaceAlpha', 0.3, 'EdgeColor', 'none');
    view(2); colorbar;
    xlabel('Delay / Lag (s)'); ylabel('\beta'); zlabel('Correlation Magnitude');
    zlim([-20 50])
    legend('Ambiguity Surface', sprintf('Threshold (%.1f dB)', thresh_dB));
end

end
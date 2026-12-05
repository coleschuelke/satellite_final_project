clear vars; close all; clc;

%% Script which produces all required outputs when run

params = runParams('exemplar250-257.bin');
sl = functions.starlinkConstants;
% Load Data
[data, meta] = functions.readIQslice(params.path);

% Resample the data at sl.Fs
tVec = (0:length(data)-1)'/meta.Fs;
[data, tVec] = resample(data,tVec,sl.Fs);
Nr = length(data);

% Mix digitally down to exactly zero center frequency
channel = round((meta.Fc/1e9 - sl.F0/1e9 - sl.F/2/1e9)/0.25 + 0.5);
Fchannel = (sl.F0 + sl.F/2 + sl.Fdelta*(channel - 0.5));
fShift0 = meta.Fc - Fchannel;
data = data.*exp(1j*2*pi*fShift0*tVec);

% Correlate to coarsely find the edge of a frame
[s, lag] = functions.sscorr(data);
s = s(Nr:end);
lag = lag(Nr:end);
figure;
plot(lag, abs(s));
fidx = find(abs(s) > 5e5, 1);

%% 1. Normalized Signal Power
sigPower = functions.timeDomainPower(data);
figure;
hold on;
plot(tVec, sigPower);
xline(tVec(fidx), 'r');
xline(tVec(fidx + sl.Nspf), 'r');
title('Normalized Signal Power');
xlabel('Time (s)');
ylabel('Power (W)'); % TODO: Units

%% 2. Single-Frame Power Spectrum
frameData = data(fidx:(fidx+sl.Nspf));
frameTime = tVec(fidx:(fidx+sl.Nspf));
[sigSpect, w] = pwelch(frameData, [], [], [], sl.Fs, 'centered');
figure;
hold on;
% Actual gutter
xline(-2*sl.F/1e6 - 0.3, 'r');
xline(2*sl.F/1e6 - 0.3, 'r');
xline(-0.3, 'r--'); % Leakage, center
% Expected gutter
xline(1.5*sl.F/1e6, 'g');
xline(-2.5*sl.F/1e6, 'g');
xline(-0.5*sl.F/1e6, 'g--'); % Leakage, center
plot(w/1e6, 10*log10(sigSpect));
title('Single Frame Power Spectrum');
xlabel('Frequency (MHz)');
ylabel('Power (dB)');


%% 3. Correlation and CFO Estimation


%% 4. Frame-by-Frame Acquisition
% First, plot coarse acquisition ambuiguity function for a single frame
% For coarse acquisition we will ignore signal spreading effects of CFO for
% comuputational efficiency

% Correlate with enough signal to cold acquire
acqFrames = 5; % Frames worth of data
acqSamps = acqFrames * sl.Nspf;
acqData = data(1:acqSamps);

betaVals = -2e-5:1e-6:2e-5;

nfft = 2^nextpow2(2*length(acqData)-1);
ambVals = zeros(length(betaVals), nfft);
chunkSize = 100;

for idx = 1:chunkSize:length(betaVals)
    endIdx = min(idx+chunkSize-1, length(betaVals));
    bChunk = betaVals(idx:endIdx);

    LRs = functions.coarseAdjustLR(bChunk, Fchannel, 1/sl.Fs);
    xc = ifft(fft(acqData, nfft) .* conj(fft(LRs, nfft)), nfft);

    ambVals(idx:endIdx, :) = xc.';
end

cfoVals = max(ambVals, [], 2);
[~, maxIdx] = max(cfoVals);

figure;
hold on;
plot(betaVals, abs(cfoVals));
xline(betaVals(maxIdx), 'r--');
title('CFO Estimation');
xlabel('Beta');
ylabel('Max Correlation Value');


% Plot the 2D ambiguity surface
% Take magnitude (ambiguity surface is typically |xc| or |xc|^2)
Z = abs(ambVals);
dsFactor = 50;
nBins = floor(nfft / dsFactor);
Z_ds = squeeze(max(reshape(Z(:, 1:nBins*dsFactor), size(Z,1), dsFactor, nBins), [], 2));
lags = ((0:nBins-1) * dsFactor + dsFactor/2) / sl.Fs;

[X, Y] = meshgrid(lags, betaVals);
figure;
surf(X, Y, Z_ds, 'EdgeColor', 'none');
view(2); colorbar;
xlabel('Delay / Lag (s)'); ylabel('\beta'); zlabel('Correlation Magnitude');

% Find first signal above the threshold 
[peak, idx] = max(abs(ambVals(:)));
[row, col] = ind2sub(size(ambVals), idx);

cfoEst = betaVals(row)
lagEst = col


% For now we will just try to get symbols off the first frame
% Extract the frame from the data 
frameData = data(col:col+sl.Nspf+32);
% Resample and correct for cfo 
compensatedFrame = functions.coarseCompensateDoppler(frameData, sl.Fs, Fchannel, cfoEst, sl.Nspf);
% Chunk into symbols 
Nsym = sl.N + sl.Ng;
figure;
for sym_idx=0:sl.Nsympf-1
    sym = compensatedFrame((sym_idx*Nsym)+1:(sym_idx+1)*Nsym);
    sym = sym(sl.Ng+1:end); % remove the cyclic prefix 
    Xmik = fft(sym);
    scatter(real(Xmik), imag(Xmik));
    pause;
end

% Perform small-grid coarse timing and CFO estimation

% Repeat for all present frames 
%% 5. Estimate complex noise values

%% 6. Signal Detection

%% 8. Identify QPSK Symbols

%% 9. Estimate QPSK Symbols

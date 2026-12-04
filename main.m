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
ss = [functions.genPss(); functions.genSss();];
corrData = data(fidx:(fidx+length(ss)));
corrTime = tVec(fidx:(fidx+length(ss)));
betaVals = -2e-5:1e-6:2e-5;

corrVals = zeros(size(betaVals));
chunkSize = 5000;
nfft = 2^nextpow2(2*length(data) -1);

for idx = 1:chunkSize:length(betaVals)
    endIdx = min(idx+chunkSize-1, length(betaVals));
    bChunk = betaVals(idx:endIdx);

    shifted = data .* exp(1j * 2 * pi * Fchannel * tVec .* bChunk);
    xc = ifft(fft(shifted, nfft) .* conj(fft(ss, nfft)), nfft);

    corrVals(idx:endIdx) = max(xc, [], 1);
end


figure;
plot(betaVals, abs(corrVals));
%% 4. Frame-by-Frame Acquisition

%% 5. Estimate complex noise values

%% 6. Signal Detection

%% 8. Identify QPSK Symbols

%% 9. Estimate QPSK Symbols

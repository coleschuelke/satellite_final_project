clear vars; close all; clc;

%% Script which produces all required outputs when run

params = runParams('exemplar250-257.bin');

% Load Data
data = functions.loadData(params.path);

%% 1. Normalized Signal Power
sigPower = functions.timeDomainPower(data);
figure;
plot(sigPower); % TODO: Add time
title('Normalized Signal Power');
xlabel('Time (s)');
ylabel('Power (W)'); % TODO: Units

%% 2. Single-Frame Power Spectrum
frameData = [1];
sigSpect = functions.powerSpectrum(data);
figure;
plot(10*log10(sigSpect)); % TODO: Add frequency
title('Single Frame Power Spectrum');
xlabel('Frequency (Hz)');
ylabel('Power (dB)');


%% 3. Correlation and CFO Estimation

%% 4. Frame-by-Frame Acquisition

%% 5. Estimate complex noise values

%% 6. Signal Detection

%% 8. Identify QPSK Symbols

%% 9. Estimate QPSK Symbols
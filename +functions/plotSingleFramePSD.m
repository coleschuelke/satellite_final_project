function plotSingleFramePSD(data, p)
%PLOTSINGLEFRAMEPSD Summary of this function goes here
%   Detailed explanation goes here

% Correlate to coarsely find the edge of a frame
[s, ~] = functions.sscorr(data);
s = s(p.Nr:end);
fidx = find(abs(s) > 5e5, 1);

frameData = data(fidx:(fidx+p.sl.Nspf));
[sigSpect, w] = pwelch(frameData, [], [], [], p.sl.Fs, 'centered');
figure;
hold on;
% Actual gutter
xline(-2*p.sl.F/1e6 - 0.3, 'r');
xline(2*p.sl.F/1e6 - 0.3, 'r');
xline(-0.3, 'r--'); % Leakage, center
% Expected gutter
xline(1.5*p.sl.F/1e6, 'g');
xline(-2.5*p.sl.F/1e6, 'g');
xline(-0.5*p.sl.F/1e6, 'g--'); % Leakage, center
plot(w/1e6, 10*log10(sigSpect));
title('Single Frame Power Spectrum');
xlabel('Frequency (MHz)');
ylabel('Power (dB)');
end
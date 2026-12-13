function plotExtractions(data, frameStarts, p)
%PLOTEXTRACTIONS Summary of this function goes here
%   Detailed explanation goes here

figure;
hold on;
plot(abs(data).^2);
xline(frameStarts, 'g');
xline(frameStarts+p.sl.Nspf, 'r--');
title('Frame Extraction Check');
xlabel('Samples');
ylabel('Signal Power');

end
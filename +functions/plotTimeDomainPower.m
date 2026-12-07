function plotTimeDomainPower(tVec, data)
%TIMEDOMAINPOWER Summary of this function goes here
%   Detailed explanation goes here
signalPower = abs(data).^2; % Needs normalizing
signalPowerNorm = signalPower / norm(signalPower);

figure;
hold on;
plot(tVec, signalPowerNorm);
title('Normalized Signal Power');
xlabel('Time (s)');
ylabel('Normalized Power');


end
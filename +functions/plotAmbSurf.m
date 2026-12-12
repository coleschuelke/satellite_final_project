function plotAmbSurf(Z, betaVals, thresh, p, lagSamps)
%PLOTAMBSURF Plot 2D/3D ambiguity surface with detection threshold plane.
%   plotAmbSurf(Z, betaVals, thresh, p) assumes lags 0:size(Z,1)-1.
%   plotAmbSurf(Z, betaVals, thresh, p, lagSamps) uses custom lag sample indices.

nLags = size(Z, 1);

if nargin < 5 || isempty(lagSamps)
    lagSamps = 0:(nLags - 1);
end

% Only downsample when the lag dimension is large (e.g., coldAcquire)
maxLagBins = 2000;
dsFactor = max(1, floor(nLags / maxLagBins));

if dsFactor > 1
    nBins = floor(nLags / dsFactor);
    % Max-pool along dimension 1 (lags), yielding [nBins x length(betaVals)]
    Z_ds = reshape(max(reshape(Z(1:nBins*dsFactor, :), dsFactor, nBins, []), [], 1), nBins, []);
    lags = mean(reshape(lagSamps(1:nBins*dsFactor), dsFactor, nBins), 1) / p.sl.Fs;
else
    Z_ds = Z;
    lags = lagSamps / p.sl.Fs;
end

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
xlabel('Delay / Lag (s)'); ylabel('\beta'); zlabel('Correlation Magnitude (dB)');
zlim([-20 max(50, max(Z_dB(:)) + 5)]);
legend('Ambiguity Surface', sprintf('Threshold (%.1f dB)', thresh_dB));
end
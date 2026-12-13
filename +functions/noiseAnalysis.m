function [] = noiseAnalysis(data, fitModels, plotFigs, p)
%NOISEANALYSIS Summary of this function goes here
%   Detailed explanation goes here

% This is a weird chicken and egg problem because you need the noise
% statistics to properly detect frames but you need to segment the data in
% order to get the proper noise statistics so you are somewhat bound to use
% a heuristic human in the loop framework to do this part of the analysis

dom_thresh = 5e5;
side_thresh = 1.2e5;

% Find rough beginnings of dominant signal frames
[cVec, lagVec] = functions.sscorr(data);
saved_data = data;
saved_cvec = cVec;

sigPresent = [];
sigAbsent = [];

frameStarts = [];
frameEnds = [];
offset = 0;
while true
    frameStart = find(abs(cVec) > dom_thresh, 1);
    if isempty(frameStart)
        break
    end
    frameEnd = frameStart+p.sl.Nspf-1;
    frameStarts = [frameStarts, frameStart+offset];
    frameEnds = [frameEnds, frameEnd+offset];
    offset = frameEnds(end);
    dom = data(frameStart:min(frameEnd, length(data)));
    sigPresent = [sigPresent; dom];
    sigAbsent = [sigAbsent; data(1:frameStart-1)];
    cVec = cVec(frameEnd+1:end);
    data = data(frameEnd+1:end);
end
if plotFigs
    figure;
    tiledlayout(3, 2);
    
    nexttile([1, 2]); % Spans 1 row, 2 columns (entire top row)
    plot(abs(saved_cvec));
    yline(dom_thresh);
    title('Cross Correlation');
    
    nexttile([1, 2]); % Spans 1 row, 2 columns (entire top row)
    plot(abs(saved_data));
    for idx = frameStarts
        xline(idx, 'g')
    end
    for idx = frameEnds
        xline(idx, 'r')
    end
    ylim([0, 1.5e4]);
    title('Full Capture');
    
    nexttile;         % Bottom-left
    plot(abs(sigPresent));
    ylim([0, 1.5e4]);
    title('Signal Present');
    
    nexttile;         % Bottom-right
    plot(abs(sigAbsent));
    ylim([0, 1.5e4]);
    title('Signal Absent');
end

% Extract dominant frame power
nDomFrames = length(sigPresent) / p.sl.Nspf;
framePower = sum(abs(sigPresent).^2) / nDomFrames;
p.domFramePower = framePower;

% Remove sidelobe correlations
% Find rough beginnings of dominant signal frames
data2 = sigAbsent;
[cVec, lagVec] = functions.sscorr(data2);
saved_cvec = cVec;

sidePresent = [];
sideAbsent = [];

frameStarts = [];
frameEnds = [];
offset = 0;
while true
    frameStart = find(abs(cVec) > side_thresh, 1);
    if isempty(frameStart)
        break
    end
    frameEnd = frameStart+p.sl.Nspf-1;
    frameStarts = [frameStarts, frameStart+offset];
    frameEnds = [frameEnds, frameEnd+offset];
    offset = frameEnds(end);
    dom = data2(frameStart:min(frameEnd, length(data2)));
    sidePresent = [sidePresent; dom];
    sideAbsent = [sideAbsent; data2(1:frameStart-1)];
    cVec = cVec(frameEnd+1:end);
    data2 = data2(frameEnd+1:end);
end
if plotFigs
    figure;
    tiledlayout(3, 2);
    
    nexttile([1, 2]); % Spans 1 row, 2 columns (entire top row)
    plot(abs(saved_cvec));
    yline(side_thresh);
    title('Cross Correlation');
    
    nexttile([1, 2]); % Spans 1 row, 2 columns (entire top row)
    plot(abs(sigAbsent));
    for idx = frameStarts
        xline(idx, 'g')
    end
    for idx = frameEnds
        xline(idx, 'r')
    end
    ylim([0, 1.5e4]);
    title('Full Capture');
    
    nexttile;         % Bottom-left
    plot(abs(sidePresent));
    ylim([0, 1.5e4]);
    title('Side Lobes Present');
    
    nexttile;         % Bottom-right
    plot(abs(sideAbsent));
    ylim([0, 1.5e4]);
    title('Side Lobes Absent');
end

% Per-quadrature noise standard deviations (sigma_I = sigma_Q = sqrt(var/2))
p.thermal_sigiq = sqrt(var(sideAbsent) / 2);
p.side_sigiq    = sqrt(var(sigAbsent) / 2);
p.sig_sigiq     = sqrt(var(sigPresent) / 2);

% --- Fit Parametric PDFs to Envelope Magnitudes ---
magThermal = abs(sideAbsent);
magNonDom  = abs(sigAbsent);
magDom     = abs(sigPresent);

if fitModels

    % Fit distributions (Statistics and Machine Learning Toolbox)
    % This is human in the loop and offline so it's okay for it to be slow imo
    pdThermalRayleigh = fitdist(magThermal, 'Rayleigh');
    pdNonDomRician    = fitdist(magNonDom,  'Rician');
    pdDomRician       = fitdist(magDom,     'Rician');
    pdDomNormal       = fitdist(magDom,     'Normal'); % Useful high-SNR approximation
    
    % --- Publication-Style PDF Comparison Plot ---
    figure('Color', 'w');
    tl = tiledlayout(3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    
    % Panel 1: Purely Thermal Noise (H0)
    ax1 = nexttile;
    histogram(magThermal, 80, 'Normalization', 'pdf', ...
        'FaceColor', [0.25 0.55 0.80], 'EdgeColor', 'none', 'FaceAlpha', 0.65);
    hold on;
    x1 = linspace(0, max(magThermal)*1.05, 500);
    plot(x1, pdf(pdThermalRayleigh, x1), 'r-', 'LineWidth', 2);
    grid on; box on;
    title(sprintf('H_0: Purely Thermal Envelope (Rayleigh Fit: \\sigma = %.1f)', pdThermalRayleigh.B));
    ylabel('Probability Density');
    legend('Empirical Histogram', sprintf('Rayleigh PDF (\\sigma = %.1f)', pdThermalRayleigh.B), 'Location', 'northeast');
    
    % Panel 2: Non-Dominant Background (Thermal + Sidelobes)
    ax2 = nexttile;
    histogram(magNonDom, 100, 'Normalization', 'pdf', ...
        'FaceColor', [0.85 0.55 0.20], 'EdgeColor', 'none', 'FaceAlpha', 0.65);
    hold on;
    x2 = linspace(0, max(magNonDom)*1.05, 500);
    plot(x2, pdf(pdNonDomRician, x2), 'k-', 'LineWidth', 2);
    plot(x2, pdf(pdThermalRayleigh, x2), 'r--', 'LineWidth', 1.5);
    grid on; box on;
    title(sprintf('Background + Sidelobes Envelope (Rician: s = %.1f, \\sigma = %.1f)', pdNonDomRician.s, pdNonDomRician.sigma));
    ylabel('Probability Density');
    legend('Empirical Histogram', 'Rician Fit (All Non-Dom)', 'H_0 Rayleigh Reference', 'Location', 'northeast');
    
    % Panel 3: Dominant Signal Present (H1)
    ax3 = nexttile;
    histogram(magDom, 100, 'Normalization', 'pdf', ...
        'FaceColor', [0.20 0.70 0.45], 'EdgeColor', 'none', 'FaceAlpha', 0.65);
    hold on;
    x3 = linspace(0, max(magDom)*1.05, 500);
    plot(x3, pdf(pdDomRician, x3), 'k-', 'LineWidth', 2);
    plot(x3, pdf(pdDomNormal, x3), 'b--', 'LineWidth', 1.5);
    grid on; box on;
    title(sprintf('H_1: Dominant Frame Envelope (Rician: s = %.1f, \\sigma = %.1f)', pdDomRician.s, pdDomRician.sigma));
    xlabel('Envelope Magnitude |x|');
    ylabel('Probability Density');
    legend('Empirical Histogram', 'Rician PDF', 'Gaussian Approx', 'Location', 'northeast');
end
end
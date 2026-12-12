clear variables; close all; clc;

% Setup
playDemod = true;
fitNoiseModels = false;
plotFigs = false;

% Initialize params
p = params('exemplar250-257.bin');

% Load Data
[tVec, data] = functions.loadData(p);

%% Noise Analysis
functions.noiseAnalysis(data, fitNoiseModels, plotFigs, p);

%% 1. Normalized Signal Power
% functions.plotTimeDomainPower(tVec, data);

%% 2. Single-Frame Power Spectrum
% functions.plotSingleFramePSD(data, p);


%% 4. Frame-by-Frame Acquisition
% First, plot coarse acquisition ambuiguity function for a single frame
% For coarse acquisition we will ignore signal spreading effects of CFO for
% comuputational efficiency

% Correlate with enough signal to cold acquire
acqFrames = 5; % Frames worth of data
betaVals = -2e-5:1e-6:2e-5;

fMax = 25;
frames = zeros(fMax, p.sl.N+p.sl.Ng, p.sl.Nsympf);

fprintf('Looking for signal!\n');
[detected, frameStart, cfoEst] = functions.coldAcquire(data, acqFrames, betaVals, p, plotFigs, plotFigs);

% For now we will just try to get symbols off the first frame
% Extract the frame from the data 
frameData = functions.extractFrame(data, frameStart, p); % 32 is a buffer to make sure that we get the whole signal in case of negative doppler
% Okay because there is a frame guard interval of ~ 1500 samples at the end of each frame
% Resample and correct for cfo 
compensatedFrame = functions.coarseCompensateDoppler(frameData, cfoEst, p);
% Chunk into symbols 
syms = functions.sliceFrame(compensatedFrame, p);
frames(1, :, :) = syms;


% Repeatedly search for and acquire subsequent transmitted frames

currentFrameStart = frameStart;
fIdx = 2;
while ~isnan(currentFrameStart)
    fprintf('Acquiring another frame!\n');
    [detected, currentFrameStart, cfoEst] = functions.acqNextFrame(data,currentFrameStart,cfoEst,p);

    if detected
        fprintf('Frame Found!\n')
        [currentFrameData, fullFrame] = functions.extractFrame(data, currentFrameStart, p);
        if ~fullFrame
            continue
        end
        currentCompensatedFrame = functions.coarseCompensateDoppler(currentFrameData, cfoEst, p);
        currentSyms = functions.sliceFrame(currentCompensatedFrame, p);
        frames(fIdx, :, :) = currentSyms;
        fIdx = fIdx+1;
    else
        fprintf('Frame not found. Checking next slot.\n')
    end
end
fprintf('Finished extracting all frames!\n')

% Demod the symbols on a given frame
frameIdx = 1;
YiMat = functions.demodSymbols(squeeze(frames(frameIdx, :, :)), p);
% Equalize the symbols
[YiMat, tau1] = functions.eqFrame(YiMat,plotFigs,p);
% Stabilize the signals with the edge pilots
[YiMat, tau, phi] = functions.syncSymbols(YiMat, tau1, p);


if playDemod
    N = p.sl.Nosympf;
    idx = 1:N;

    fig = figure('Name', 'Symbol Sync & Demodulation');
    tl = tiledlayout(fig, 3, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

    % --- Top: Constellation (spans 2 rows, 2 columns) ---
    axSym = nexttile(tl, [2, 2]);
    hold(axSym, 'on');
    theta = linspace(0, 2*pi, 200);
    plot(axSym, cos(theta), sin(theta), ':', 'Color', [0.5 0.5 0.5], 'LineWidth', 1);
    xline(axSym, 0, ':', 'Color', [0.5 0.5 0.5]);
    yline(axSym, 0, ':', 'Color', [0.5 0.5 0.5]);

    hScat = scatter(axSym, nan, nan, 20, 'filled', 'MarkerFaceAlpha', 0.65);
    axis(axSym, 'equal');
    xlim(axSym, [-2, 2]);
    ylim(axSym, [-2, 2]);
    grid(axSym, 'on');
    xlabel(axSym, 'In-Phase (I)');
    ylabel(axSym, 'Quadrature (Q)');
    hTitle = title(axSym, '');

    % --- Bottom Left: tau estimate ---
    axTau = nexttile(tl);
    plot(axTau, idx, tau, 'LineWidth', 1.2);
    hLineTau = xline(axTau, 1, '--', 'Color', '#D95319', 'LineWidth', 1.5);
    xlim(axTau, [1, N]);
    grid(axTau, 'on');
    xlabel(axTau, 'Symbol Index');
    ylabel(axTau, '\tau');
    title(axTau, 'Timing Estimate (\tau)');

    % --- Bottom Right: phi estimate ---
    axPhi = nexttile(tl);
    plot(axPhi, idx, phi, 'LineWidth', 1.2);
    hLinePhi = xline(axPhi, 1, '--', 'Color', '#D95319', 'LineWidth', 1.5);
    xlim(axPhi, [1, N]);
    grid(axPhi, 'on');
    xlabel(axPhi, 'Symbol Index');
    ylabel(axPhi, '\phi');
    title(axPhi, 'Phase Estimate (\phi)');

    % Capture keypresses without blocking mouse zoom/pan
    fig.KeyPressFcn = @(src, evt) set(src, 'UserData', evt.Key);

    k = 1;
    while k <= N && isvalid(fig)
        Ymik = YiMat(:, k);

        % Update constellation and cursors in place
        hScat.XData = real(Ymik);
        hScat.YData = imag(Ymik);
        hLineTau.Value = k;
        hLinePhi.Value = k;
        hTitle.String = sprintf('Symbol %d / %d   [\\rightarrow / Space: Next | \\leftarrow: Prev | q / Esc: Quit]', k, N);
        drawnow;

        % Wait for a keypress or figure close
        fig.UserData = '';
        waitfor(fig, 'UserData');
        if ~isvalid(fig)
            break;
        end

        switch fig.UserData
            case {'q', 'escape'}
                break;
            case 'leftarrow'
                k = max(1, k - 1);
            case {'rightarrow', 'space', 'return'}
                k = k + 1;
        end
    end
end


% Repeat for all present frames 
%% 5. Estimate complex noise values

%% 6. Signal Detection

%% 8. Identify QPSK Symbols

%% 9. Estimate QPSK Symbols

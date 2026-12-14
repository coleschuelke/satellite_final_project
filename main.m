clear variables; close all; clc;

% Setup
playDemod = true;
fitNoiseModels = false;
plotFigs = true;

% Initialize params
% p = params('exemplar250-257.bin'); % Practice Data
p = params('starlink_ku.bin'); % Real Data

% Load Data
[tVec, data] = functions.loadData(p);

%% Noise Analysis
functions.noiseAnalysis(data, fitNoiseModels, plotFigs, p);

%% 1. Normalized Signal Power
% functions.plotTimeDomainPower(tVec, data);

%% 2. Single-Frame Power Spectrum
% functions.plotSingleFramePSD(data, p);


%% 4. Frame-by-Frame Acquisition

% Correlate with enough signal to cold acquire
acqFrames = 5; % Frames worth of data
betaVals = -2e-5:1e-6:2e-5;
fMax = 25;

framesTD = zeros(fMax, p.sl.N+p.sl.Ng, p.sl.Nosympf);
frameStarts = zeros(1, fMax);


fprintf('Looking for signal!\n');
[detected, frameStart, cfoEst] = functions.coldAcquire(data, acqFrames, betaVals, p, plotFigs, plotFigs);
frameStarts(1) = frameStart;
% Extract the frame from the data 
frameData = functions.extractFrame(data, frameStart, p);
% Correct for cfo 
compensatedFrame = functions.coarseCompensateDoppler(frameData, cfoEst, p);
% Chunk into symbols 
symsTK = functions.sliceFrame(compensatedFrame, p);
framesTD(1, :, :) = symsTK;

% Repeatedly search for and acquire subsequent transmitted frames
currentFrameStart = frameStart;
fIdx = 2;
fprintf('Acquiring the rest of the frames!\n');
while ~isnan(currentFrameStart)
    [detected, currentFrameStart, cfoEst] = functions.acqNextFrame(data,currentFrameStart,cfoEst,p);

    if detected
        fprintf('Frame Found!\n')
        [currentFrameData, fullFrame] = functions.extractFrame(data, currentFrameStart, p);
        if ~fullFrame
            continue
        end
        dom = functions.detectDominant(currentFrameData, p);
        if ~dom
            fprintf('Ah shoot it was a sidelobe. Skipping.\n');
            continue;
        end
        currentCompensatedFrame = functions.coarseCompensateDoppler(currentFrameData, cfoEst, p);
        currentSyms = functions.sliceFrame(currentCompensatedFrame, p);
        framesTD(fIdx, :, :) = currentSyms;
        frameStarts(fIdx) = currentFrameStart;
        fIdx = fIdx+1;
    else
        fprintf('No frame found. Checking next slot.\n')
    end
end
nFramesFound = fIdx-1;
fprintf('Finished extracting all frames!\n');
pause(2);
clc;
fprintf('Found a total of %d frames!\n', nFramesFound);

if plotFigs
    functions.plotExtractions(data, frameStarts, p);
end

fprintf('Demodulating each frame! Please hold.\n')
numQPSK = zeros(1, nFramesFound);
symDemod = zeros(nFramesFound, p.sl.N, p.sl.Nosympf);
symData = zeros(nFramesFound, p.sl.N, p.sl.Nosympf);
tauData = zeros(nFramesFound, p.sl.Nosympf-1);
phiData = zeros(nFramesFound, p.sl.Nosympf-1);
labels = ["PSS", "QPSK", "4QAM", "16QAM", "32QAM"];
modData = categorical( strings(nFramesFound, p.sl.Nosympf), labels, 'Ordinal', true );
for frame=1:nFramesFound
    YiMat = functions.demodSymbols(squeeze(framesTD(frame, :, :)), p);
    % Equalize the symbols
    [YiMat, tau1] = functions.eqFrame(YiMat,false,p);
    % Fine synchronization with the edge pilots
    [YiMat, tau, phi] = functions.syncSymbols(YiMat, tau1, p);
    % Drop the guard interval
    % YiMat = YiMat(:, 1:p.sl.Nosympf);
    % Modulation Detection
    modSchemes = functions.detectMod(YiMat, p);
    % Hard demod
    X_hat = functions.hardDemod(YiMat, modSchemes, p);

    % Store
    symData(frame, :, :) = YiMat;
    symDemod(frame, :, :) = X_hat;
    tauData(frame, :) = tau;
    phiData(frame, :) = phi;
    modData(frame, :) = modSchemes;
    numQPSK(frame) = nnz(modSchemes == 'QPSK');
end

[nQPSK, qpskFrameIdx] = max(numQPSK);
fprintf('Done!\nAnd here is the exemplary frame with the most QPSK!\n');
fprintf('Frame %d with %d QPSK symbols.\n', qpskFrameIdx, nQPSK);

qpskFrame = squeeze(symData(qpskFrameIdx, :, :));

if playDemod
    functions.plotSyms(qpskFrame,tauData(qpskFrameIdx, :),phiData(qpskFrameIdx, :),modData(qpskFrameIdx, :),p); % TODO: save and update mod values for each frame
end


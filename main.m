clear variables; close all; clc;

% Setup
playDemod = true;
fitNoiseModels = false;
plotFigs = false;

% Initialize params
p = params('exemplar250-257.bin'); % Practice Data
% p = params('starlink_ku.bin'); % Real Data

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
acqFrames = 7; % Frames worth of data
betaVals = -2e-5:1e-6:2e-5;

fMax = 25;
frames = zeros(fMax, p.sl.N+p.sl.Ng, p.sl.Nsympf);

fprintf('Looking for signal!\n');
[detected, frameStart, cfoEst] = functions.coldAcquire(data, acqFrames, betaVals, p, plotFigs, plotFigs);

% For now we will just try to get symbols off the first frame
% Extract the frame from the data 
frameData = functions.extractFrame(data, frameStart, p);
% Okay because there is a frame guard interval of ~ 1500 samples at the end of each frame
% Resample and correct for cfo 
compensatedFrame = functions.coarseCompensateDoppler(frameData, cfoEst, p);
% Chunk into symbols 
syms = functions.sliceFrame(compensatedFrame, p);
frames(1, :, :) = syms;


% Repeatedly search for and acquire subsequent transmitted frames

currentFrameStart = frameStart;
frameStarts = zeros(1, fMax);
frameStarts(1) = frameStart;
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
        frameStarts(fIdx) = currentFrameStart;
        fIdx = fIdx+1;
    else
        fprintf('Frame not found. Checking next slot.\n')
    end
end
fprintf('Finished extracting all frames!\n');
pause(2);
clc;
fprintf('Found a total of %d frames!\n', fIdx-1);

figure;
hold on;
plot(abs(data));
xline(frameStarts);


% Demod the symbols on a given frame
frameIdx = 3;
YiMat = functions.demodSymbols(squeeze(frames(frameIdx, :, :)), p);
% Equalize the symbols
[YiMat, tau1] = functions.eqFrame(YiMat,plotFigs,p);
% Fine synchronization with the edge pilots
[YiMat, tau, phi] = functions.syncSymbols(YiMat, tau1, p);
% Drop the guard interval
YiMat = YiMat(:, 1:p.sl.Nosympf);
% Modulation Detection
modSchemes = functions.detectMod(YiMat, p);
% Hard demod
X_hat = functions.hardDemod(YiMat, modSchemes, p);

if playDemod
    functions.plotSyms(YiMat,tau,phi,modSchemes,p);
end


% Repeat for all present frames 
%% 5. Estimate complex noise values

%% 6. Signal Detection

%% 8. Identify QPSK Symbols

%% 9. Estimate QPSK Symbols

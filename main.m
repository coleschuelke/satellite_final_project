clear variables; close all; clc;

% Setup
playDemod = true;
fitNoiseModels = false;
plot = false;

% Initialize params
p = params('exemplar250-257.bin');

% Load Data
[tVec, data] = functions.loadData(p);

%% Noise Analysis
functions.noiseAnalysis(data, fitNoiseModels, plot, p);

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

[detected, frameStart, cfoEst] = functions.coldAcquire(data, acqFrames, betaVals, p, plot, plot);

% For now we will just try to get symbols off the first frame
% Extract the frame from the data 
frameData = functions.extractFrame(data, frameStart, p); % 32 is a buffer to make sure that we get the whole signal in case of negative doppler
% Okay because there is a frame guard interval of ~ 1500 samples at the end of each frame
% Resample and correct for cfo 
compensatedFrame = functions.coarseCompensateDoppler(frameData, cfoEst, p);
% Chunk into symbols 
syms = functions.sliceFrame(compensatedFrame, p);
% Demod the symbols 
YiMat = functions.demodSymbols(syms, p);
% Equalize the symbols
YiMat = functions.eqFrame(YiMat,p);
if playDemod
    figure;
    
    for k=1:p.sl.Nosympf
        Ymik = YiMat(:, k);
        scatter(real(Ymik), imag(Ymik));
        xlim([-2, 2]);
        ylim([-2, 2]);
        pause;
    end
end
% Repeatedly search for and acquire subsequent transmitted frames
currentFrameStart = frameStart;
while ~isnan(currentFrameStart)
    if ~detected
        continue;
    end
    currentFrameData = functions.extractFrame(data, currentFrameStart, p);
    currentCompensatedFrame = functions.coarseCompensateDoppler(currentFrameData, cfoEst, p);
    currentSyms = functions.sliceFrame(currentCompensatedFrame, p);
    
    fprintf('Acquiring another frame!\n');
    [detected, currentFrameStart, cfoEst] = functions.acqNextFrame(data,currentFrameStart,cfoEst,p);
    pause;
end


% Repeat for all present frames 
%% 5. Estimate complex noise values


%% 6. Signal Detection

%% 8. Identify QPSK Symbols

%% 9. Estimate QPSK Symbols

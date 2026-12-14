function [frameData, fullFrame] = extractFrame(data,frameStart,p)
%EXTRACTFRAME Summary of this function goes here
%   Detailed explanation goes here

fLen = p.sl.Nosympf*(p.sl.N+p.sl.Ng);
p.fLen = fLen;

endIdx = frameStart+fLen+32; % 32 sample buffer into frame guard

if endIdx > p.Nr
    fullFrame = false;
    frameData = data(frameStart:end);
    return;
end

frameData = data(frameStart:endIdx);
fullFrame = true;

end
function [frameData, fullFrame] = extractFrame(data,frameStart,p)
%EXTRACTFRAME Summary of this function goes here
%   Detailed explanation goes here

endIdx = frameStart+p.sl.Nspf+32;

if endIdx > p.Nr
    fullFrame = false;
    frameData = data(frameStart:end);
    return;
end

frameData = data(frameStart:endIdx);
fullFrame = true;

end
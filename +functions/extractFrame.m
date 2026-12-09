function [frameData] = extractFrame(data,frameStart,p)
%EXTRACTFRAME Summary of this function goes here
%   Detailed explanation goes here

frameData = data(frameStart:frameStart+p.sl.Nspf+32);

end
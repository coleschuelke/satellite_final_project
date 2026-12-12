function [tVec, data] = loadData(params)
%LOADCENTEREDDATA Summary of this function goes here
%   Detailed explanation goes here


% Load Data
[data, meta] = functions.readIQslice(params.filepath);

% Resample the data at sl.Fs
tVec = (0:length(data)-1).'/meta.Fs;
[data, tVec] = resample(data,tVec,params.sl.Fs);
params.Nr = length(data);

% Mix digitally down to exactly zero center frequency
channel = round((meta.Fc/1e9 - params.sl.F0/1e9 - params.sl.F/2/1e9)/0.25 + 0.5);
params.Fchannel = (params.sl.F0 + params.sl.F/2 + params.sl.Fdelta*(channel - 0.5));
fShift0 = meta.Fc - params.Fchannel;
data = data.*exp(1j*2*pi*fShift0*tVec);


end
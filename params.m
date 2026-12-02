function params = params(filename)
% Builds struct to hold processing params across the whole project 
% Not static, will be appended to by other processes

% File 
params.dataFolder = 'data'; % make this an absolute path
params.filename = filename; 


end
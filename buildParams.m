function p = buildParams(filename)
% Builds struct to hold processing params across the whole project 
% Not static, will be appended to by other processes

% File 
p.dataFolder = 'data/'; % make this an absolute path
p.filename = filename; 
p.path = [p.dataFolder p.filename];

p.sl = functions.starlinkConstants();

p.ss = [functions.genPss(); functions.genSss()];
end
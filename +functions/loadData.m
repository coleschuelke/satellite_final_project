function [y] = loadData(path)
%LOADDATA Summary of this function goes here
%   Detailed explanation goes here

[y, meta] = functions.readIQslice(path);

end
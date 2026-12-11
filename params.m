classdef params < handle & dynamicprops
    %PARAMS Summary of this class goes here
    %   Detailed explanation goes here

    properties
        dataFolder = 'data/';
        sl = functions.starlinkConstants();
        ss = [functions.genPss(); functions.genSss()];
        filename;
        filepath;
        pfa = 0.05;
        
    end


    methods
        function obj = params(filename)
            
            obj.filename = filename;
            obj.filepath = [obj.dataFolder obj.filename];

        end
        
        function varargout = subsasgn(obj, s, val)
            % Auto-create property if assigning to a new top-level name
            if strcmp(s(1).type, '.') && ~isprop(obj, s(1).subs)
                obj.addprop(s(1).subs);
            end
            [varargout{1:nargout}] = builtin('subsasgn', obj, s, val);
        end
    end
end
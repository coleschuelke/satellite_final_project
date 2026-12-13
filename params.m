classdef params < handle & dynamicprops
    %PARAMS Summary of this class goes here
    %   Detailed explanation goes here

    properties
        dataFolder = 'data/';
        sl = functions.starlinkConstants();
        ss = [functions.genPss(); functions.genSss()];
        filename;
        filepath;
        pfa = 0.01;
        k = 0:1023;
        kGutter = [0, 1, 1022, 1023];
        kPilots = [488:495, 528:535];
        kLoaded;
        kInfo;

        matLoaded;
        matGutter;
        matPilots;
        matInfo;
        
    end


    methods
        function obj = params(filename)
            
            obj.filename = filename;
            obj.filepath = [obj.dataFolder obj.filename];

            obj.kLoaded = setdiff(obj.k, obj.kGutter);
            obj.kInfo = setdiff(obj.kLoaded, obj.kPilots);

            obj.matGutter = obj.kGutter+1;
            obj.matPilots = obj.kPilots+1;
            obj.matLoaded = obj.kLoaded+1;
            obj.matInfo = obj.kInfo+1;

        end
        
        function varargout = subsasgn(obj, s, val)
            % Auto-create property if assigning to a new top-level name
            if strcmp(s(1).type, '.') && ~isprop(obj, s(1).subs)
                obj.addprop(s(1).subs);
            end
            [varargout{1:nargout}] = builtin('subsasgn', obj, s, val);
        end

        function d = dk(obj, k)
            pt1 = 0:obj.sl.N/2-1;
            pt2 = obj.sl.N/2:obj.sl.N-1;

            dk = [pt1, pt2-obj.sl.N];
            d = dk(k+1);

        end
    end
end
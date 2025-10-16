function [parameters] = parameterfile2struct(filename)
    run(filename);
    vars = who;
    for i = 1:max(size(vars))
        parameters.(vars{i}) = eval(vars{i});
    end
    parameters.file_name = filename;
end
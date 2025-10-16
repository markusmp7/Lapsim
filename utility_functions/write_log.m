function write_log(text, priority)
if nargin == 1
    priority = 1;
end
max_priority = 3;
if priority <= max_priority
    assert(ischar(text));
    printing_text = [datestr(now,'hh:MM:ss'),' ', text];
    disp(printing_text);
end
end
function [] = saveFig(name, fig)
if nargin < 2
    fig = gcf;
end

name = regexprep(name,' ','_');

set(fig,'PaperUnits','inches','PaperPosition',[0 0 16 9])

h=get(fig,'children');

for i = 1:length(h)
    try
        grid(h(i), 'on');
        grid(h(i),'minor');
    catch
    end
    
end
foldername = [pwd, '\plots\sim_', datestr(now,'YYYY_mm_DD'),'\'];
foldername_fig_eps = [pwd, '\plots\sim_', datestr(now,'YYYY_mm_DD'),'\fig_eps\'];
mkdir(foldername);
mkdir(foldername_fig_eps);
%% jpg
name1 = [foldername '00_' name '.jpg'];
print(fig, '-djpeg',name1,'-r400');


%% eps
name2 = [foldername_fig_eps '01_' name '.eps'];
print(fig, '-depsc',name2,'-r400');

%% matlab fig
name3 = [foldername_fig_eps '01_' name '.fig'];
savefig(fig, name3);

write_log(['saved image ' name ' to ' foldername]);
end
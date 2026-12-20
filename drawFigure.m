function drawFigure(id,s,c,out)
%DRAWFIGURE Export a two-panel figure from an optimized scenario.
if nargin<4, out = fullfile(fileparts(mfilename('fullpath')),'results'); end
f = figure('Visible','off','Color','white','Position',[50 50 640 965]);
cleanup = onCleanup(@() close(f));
t = tiledlayout(f,2,1,'Padding','compact','TileSpacing','compact');
for panel=1:2
    ax = nexttile(t);
    set(ax,'FontName','Times New Roman','FontSize',13,'Box','on')
    hold(ax,'on')
    if ismember(id,[2 4 6])
        fieldPlot(ax,id,panel,s,c)
    else
        ratePlot(ax,id,panel,s,c)
    end
end
base = fullfile(out,sprintf('Fig%d',id));
exportgraphics(t,[base '.pdf'],'ContentType','vector','BackgroundColor','white')
exportgraphics(t,[base '.png'],'Resolution',180,'BackgroundColor','white')
end

function fieldPlot(ax,id,panel,s,c)
% Eq. (9). Normalize locally by the field of a single source at the origin.
w = s.prop.w;
if id==6, w = s.tdma.w; end
z = 0:0.25:88;
u = -32:0.25:32;
if panel==1
    switch id
        case 2
            u = -50:0.25:16;
            levels = [-10 0 10 16.5];
        case 4
            levels = [-10 0 13 20.5];
        case 6
            levels = [-10 0 10 18.5];
    end
    ylabel(ax,'x / \lambda')
    title(ax,'(a)  XZ plane')
else
    levels = [-20 -10 2];
    if id==2, levels(end+1) = 3; end
    ylabel(ax,'y / \lambda')
    title(ax,'(b)  YZ plane')
end
[Z,U] = meshgrid(z,u);
points = [zeros(numel(Z),2) Z(:)];
points(:,panel) = U(:);
field = zeros(numel(Z),1);
for first=1:4096:numel(Z)
    idx = first:min(first+4095,numel(Z));
    field(idx) = channel(c.tx,points(idx,:))*w;
end
gain = abs(field.*(4*pi*vecnorm(points,2,2))).^2;
gain(gain==0) = NaN;  % Single-source normalization is singular at origin.
contour(ax,z,u,reshape(10*log10(gain),size(Z)),levels, ...
    'ShowText','on','LabelSpacing',280,'LineWidth',1.25)
colormap(ax,jet(256))
axis(ax,'image')
xlabel(ax,'z / \lambda')
colors = [0 .85 .15; .95 .1 .04];
for k=1:2
    % In the YZ cut these diamonds are projections of the actual users.
    plot(ax,s.rx(k,3),s.rx(k,panel),'d','MarkerSize',7,...
        'MarkerFaceColor',colors(k,:),'MarkerEdgeColor','k','LineWidth',0.6)
end
end

function ratePlot(ax,id,i,s,c)
g = linspace(0,s.gMax(i),1000).';
grid(ax,'on')
set(ax,'XMinorGrid','on','YMinorGrid','on','GridLineStyle',':', ...
    'MinorGridLineStyle',':','GridAlpha',0.35,'MinorGridAlpha',0.16)
title(ax,sprintf('(%c)  User %d',96+i,i))
xlabel(ax,sprintf('g_%d',i))
ylabel(ax,sprintf('R_%d (bps/Hz)',i))
if id==7
    colors = [0 0 0;0 .2 .9;.9 .1 .05];
    for k=1:numel(s.noma)
        q = s.noma(k);
        R = rates([g g],q.a,q.beta,c.snr);
        plot(ax,g,R(:,i),'Color',colors(k,:),'LineWidth',1.8, ...
            'DisplayName',sprintf('\\beta = %g',q.beta))
        plot(ax,q.g(i),q.rates(i),'o','MarkerFaceColor',colors(k,:), ...
            'MarkerEdgeColor',colors(k,:),'HandleVisibility','off')
    end
    plot(ax,nan,nan,'ok','MarkerFaceColor','k','DisplayName','Optimized point')
else
    R = rates([g g],s.prop.a,s.prop.beta,c.snr);
    plot(ax,g,R(:,i),'Color',[0 .38 .7],'LineWidth',1.8,'HandleVisibility','off')
    names = {'Single element (NB)','Proposed (NF)','Far-field design (FF)','Upper bound'};
    colors = [.49 .18 .56;.85 .33 .1;.4 .66 .17;.96 .68 .05];
    for k=1:4
        plot(ax,s.points(k,i),s.pointRates(k,i),'o','MarkerSize',8, ...
            'MarkerFaceColor',colors(k,:),'MarkerEdgeColor','white', ...
            'DisplayName',names{k},'Clipping','off')
    end
end
if id==3
    xmax = [3e-3 1.5e-4];
else
    xmax = [8e-4 6e-4];
end
xlim(ax,[0 max(xmax(i),1.02*g(end))])
top = 7;
if id==5 && i==1, top = 6; end
ylim(ax,[0 max(top,ceil(max(s.pointRates(:,i))))])
loc = 'southeast';
if id==7 && i==1, loc = 'east'; end
legend(ax,'Location',loc,'FontSize',11)
end

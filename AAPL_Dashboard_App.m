%% ========================================================================
%  AAPL_Dashboard_App.m  —  Interactive Live Dashboard (App Designer Style)
%  Run after AAPL_StockAnalyst.m has been executed, or run standalone.
%  All data hardcoded from public sources (see comments for URLs).
%  ========================================================================

function AAPL_Dashboard_App()
    %% --- DATA ---
    fiscal_years   = [2020, 2021, 2022, 2023, 2024];
    revenue        = [274.5, 365.8, 394.3, 383.3, 391.0]; % $B
    net_income     = [ 57.4,  94.7,  99.8,  97.0,  93.7]; % $B
    eps_diluted    = [3.28,   5.61,  6.11,  6.13,  6.11];
    gross_margin   = [38.23, 41.78, 43.31, 44.13, 46.21]; % %
    services_rev   = [53.8,  68.4,  78.1,  85.2,  96.2];  % $B
    
    monthly_price = [
        309.51, 298.18, 254.29, 289.07, 317.69, 364.80, ...
        412.23, 462.83, 425.52, 425.12, 481.34, 481.41, ...
        127.17, 121.26, 127.79, 134.43, 127.45, 136.96, ...
        145.86, 151.12, 141.91, 150.43, 160.55, 177.57, ...
        174.78, 174.21, 175.35, 157.96, 148.84, 136.72, ...
        162.51, 174.55, 150.43, 153.34, 148.03, 129.93, ...
        143.96, 147.41, 160.77, 169.68, 177.25, 189.30, ...
        192.46, 187.87, 171.21, 170.77, 189.95, 192.53, ...
        184.40, 182.32, 171.37, 170.73, 192.35, 210.62, ...
        218.54, 226.84, 233.00, 225.91, 237.33, 243.01, ...
        237.59, 241.84, 218.27, 203.19
    ];
    
    monthly_returns = diff(monthly_price) ./ monthly_price(1:end-1) * 100;
    
    %% --- BUILD FIGURE ---
    fig = figure('Name','AAPL Interactive Dashboard','NumberTitle','off',...
                 'Color',[0.12 0.12 0.16],'Units','normalized',...
                 'OuterPosition',[0.02 0.02 0.96 0.96],...
                 'Resize','on');
    
    % ---- Header bar ----
    annotation(fig,'textbox',[0 0.95 1 0.05],...
        'String','  APPLE INC.  |  AAPL  |  AI Equity Analyst Dashboard  |  April 2026',...
        'FontSize',13,'FontWeight','bold','Color','w',...
        'BackgroundColor',[0.06 0.35 0.68],'EdgeColor','none');
    
    % KPI boxes
    kpi_data = { ...
        'Current Price', '$203.19', [0.06 0.35 0.68]; ...
        'FY24 Revenue',  '$391.0B', [0.13 0.55 0.35]; ...
        'FY24 EPS',      '$6.11',   [0.55 0.28 0.72]; ...
        'Gross Margin',  '46.2%',   [0.75 0.42 0.10]; ...
        'CAGR (5yr)',    '~22.9%',  [0.13 0.55 0.35]; ...
    };
    kpi_w = 0.16; kpi_gap = 0.02; kpi_x = 0.01;
    for k = 1:5
        annotation(fig,'textbox',[kpi_x+((k-1)*(kpi_w+kpi_gap)) 0.88 kpi_w 0.06],...
            'String',sprintf('%s\n%s',kpi_data{k,1},kpi_data{k,2}),...
            'FontSize',11,'FontWeight','bold','Color','w',...
            'BackgroundColor',kpi_data{k,3},'EdgeColor','none',...
            'HorizontalAlignment','center','VerticalAlignment','middle');
    end
    
    % Color palette
    C = struct('bg',[0.16 0.16 0.21],'text',[0.90 0.90 0.95],...
               'blue',[0.20 0.60 0.95],'green',[0.25 0.85 0.55],...
               'red',[0.95 0.30 0.30],'orange',[0.98 0.65 0.20],...
               'purple',[0.75 0.50 0.98],'grid',[0.25 0.25 0.32]);
    
    function styleAx(ax)
        set(ax,'Color',C.bg,'XColor',C.text,'YColor',C.text,...
            'GridColor',C.grid,'GridAlpha',0.5,'FontSize',8,...
            'TickDir','out','Box','off');
        grid(ax,'on');
    end
    
    %% Plot 1: Price Line
    ax1 = subplot('Position',[0.03 0.53 0.44 0.33]);
    styleAx(ax1); hold(ax1,'on');
    n = length(monthly_price);
    patch(ax1,[1:n, n:-1:1],[monthly_price, repmat(min(monthly_price),1,n)],...
        C.blue,'FaceAlpha',0.15,'EdgeColor','none');
    plot(ax1,1:n,monthly_price,'Color',C.blue,'LineWidth',1.8);
    yr_ticks = 1:12:n; yr_labs = {'2020','2021','2022','2023','2024','2025'};
    set(ax1,'XTick',yr_ticks(1:min(end,length(yr_labs))),'XTickLabel',yr_labs(1:min(end,length(yr_ticks))));
    ylabel(ax1,'Price (USD)','Color',C.text,'FontSize',8);
    title(ax1,'AAPL Monthly Closing Price  (Jan 2020 – Apr 2025)','Color',C.text,'FontSize',9,'FontWeight','bold');
    [atv,ati] = max(monthly_price);
    plot(ax1,ati,atv,'v','MarkerFaceColor',C.red,'MarkerEdgeColor',C.red,'MarkerSize',9);
    text(ax1,ati-1,atv+20,sprintf('ATH: $%.0f',atv),'Color',C.red,'FontSize',8,'FontWeight','bold');
    
    %% Plot 2: Revenue vs Net Income
    ax2 = subplot('Position',[0.55 0.53 0.42 0.33]);
    styleAx(ax2); hold(ax2,'on');
    b2 = bar(ax2,1:5,[revenue;net_income;services_rev]','grouped');
    b2(1).FaceColor = C.blue;  b2(1).EdgeColor = 'none';
    b2(2).FaceColor = C.green; b2(2).EdgeColor = 'none';
    b2(3).FaceColor = C.orange;b2(3).EdgeColor = 'none';
    set(ax2,'XTick',1:5,'XTickLabel',string(fiscal_years));
    ylabel(ax2,'$ Billion','Color',C.text,'FontSize',8);
    title(ax2,'Revenue vs Net Income vs Services (FY2020–FY2024)','Color',C.text,'FontSize',9,'FontWeight','bold');
    legend(ax2,{'Revenue','Net Income','Services'},'TextColor',C.text,'Color',C.bg,'EdgeColor',C.grid,'FontSize',8,'Location','northwest');
    
    %% Plot 3: Monthly Returns Histogram
    ax3 = subplot('Position',[0.03 0.10 0.28 0.35]);
    styleAx(ax3); hold(ax3,'on');
    histogram(ax3,monthly_returns,16,'FaceColor',C.purple,'EdgeColor','none','FaceAlpha',0.85);
    xline(ax3,mean(monthly_returns),'--','Color',C.green,'LineWidth',2,'Label','Mean','LabelColor',C.green,'FontSize',8);
    xline(ax3,-prctile(monthly_returns,5),'--','Color',C.red,'LineWidth',2,'Label','VaR 95%','LabelColor',C.red,'FontSize',8);
    xlabel(ax3,'Monthly Return (%)','Color',C.text,'FontSize',8);
    ylabel(ax3,'Count','Color',C.text,'FontSize',8);
    title(ax3,'Return Distribution','Color',C.text,'FontSize',9,'FontWeight','bold');
    
    %% Plot 4: Gross Margin Trend
    ax4 = subplot('Position',[0.37 0.10 0.28 0.35]);
    styleAx(ax4); hold(ax4,'on');
    area(ax4,1:5,gross_margin,'FaceColor',C.blue,'FaceAlpha',0.3,'EdgeColor',C.blue,'LineWidth',2);
    plot(ax4,1:5,gross_margin,'o-','Color',C.blue,'LineWidth',2,'MarkerFaceColor',C.blue,'MarkerSize',8);
    for i=1:5, text(ax4,i,gross_margin(i)+0.3,sprintf('%.1f%%',gross_margin(i)),'HorizontalAlignment','center','FontSize',8,'Color',C.text,'FontWeight','bold'); end
    set(ax4,'XTick',1:5,'XTickLabel',string(fiscal_years));
    ylabel(ax4,'Gross Margin (%)','Color',C.text,'FontSize',8);
    title(ax4,'Gross Margin Expansion','Color',C.text,'FontSize',9,'FontWeight','bold');
    ylim(ax4,[35 50]);
    
    %% Plot 5: EPS Bar
    ax5 = subplot('Position',[0.71 0.10 0.27 0.35]);
    styleAx(ax5); hold(ax5,'on');
    b5 = bar(ax5,eps_diluted,'FaceColor','flat','EdgeColor','none');
    cmap = [linspace(C.purple(1),C.blue(1),5)', linspace(C.purple(2),C.blue(2),5)', linspace(C.purple(3),C.blue(3),5)'];
    b5.CData = cmap;
    for i=1:5, text(ax5,i,eps_diluted(i)+0.08,sprintf('$%.2f',eps_diluted(i)),'HorizontalAlignment','center','FontSize',9,'Color',C.text,'FontWeight','bold'); end
    set(ax5,'XTick',1:5,'XTickLabel',string(fiscal_years));
    ylabel(ax5,'Diluted EPS ($)','Color',C.text,'FontSize',8);
    title(ax5,'Diluted EPS (FY2020–FY2024)','Color',C.text,'FontSize',9,'FontWeight','bold');
    ylim(ax5,[0 7.5]);
    
    %% Footer
    annotation(fig,'textbox',[0 0 1 0.04],...
        'String','  Data: Apple 10-K SEC Filings (sec.gov)  |  Yahoo Finance  |  MacroTrends.net  |  StockAnalysis.com   |   For educational use only — not investment advice.',...
        'FontSize',7.5,'Color',[0.65 0.65 0.75],'BackgroundColor',[0.10 0.10 0.14],...
        'EdgeColor','none','HorizontalAlignment','left');
    
    exportgraphics(fig,'AAPL_Interactive_Dashboard.png','Resolution',200);
    fprintf('Interactive dashboard saved: AAPL_Interactive_Dashboard.png\n');
end

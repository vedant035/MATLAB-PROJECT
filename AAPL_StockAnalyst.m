%% ========================================================================
%  APPLE INC. (AAPL) — AI-DRIVEN STOCK ANALYST SYSTEM
%  Based on: AI × Finance Series — "Build Your Own Stock Analyst" Framework
%  Data Sources:
%    - Stock Price:  https://stockanalysis.com/stocks/aapl/history/
%                   https://www.macrotrends.net/stocks/charts/AAPL/apple/stock-price-history
%    - Financials:  https://finance.yahoo.com/quote/AAPL/financials/
%                   https://investor.apple.com/sec-filings/annual-reports/
%    - SEC Filings: https://www.sec.gov/cgi-bin/browse-edgar?action=getcompany&CIK=0000320193
%  ========================================================================

clc; clear; close all;

%% ─── SECTION 1: RAW DATA DEFINITION ────────────────────────────────────
% Fiscal Year (ending September each year) — millions USD
% Source: Apple SEC 10-K filings & Yahoo Finance (verified April 2026)
% https://finance.yahoo.com/quote/AAPL/financials/

fiscal_years = [2020, 2021, 2022, 2023, 2024];

% Annual Revenue ($M) — Apple 10-K filings
revenue = [274515, 365817, 394328, 383285, 391035];

% Net Income ($M)
net_income = [57411, 94680, 99803, 96995, 93736];

% Gross Profit ($M)
gross_profit = [104956, 152836, 170782, 169148, 180683];

% Operating Income ($M)
operating_income = [66288, 108949, 119437, 114301, 123216];

% Diluted EPS ($)
eps_diluted = [3.28, 5.61, 6.11, 6.13, 6.11];

% Free Cash Flow ($M)
fcf = [73365, 93308, 111443, 99584, 108807];

% Research & Development Expense ($M)
rd_expense = [18752, 21914, 26251, 29915, 31370];

% Services Revenue ($M)
services_rev = [53768, 68425, 78129, 85200, 96169];

%% ─── SECTION 2: ANNUAL CLOSING STOCK PRICES ─────────────────────────
% Source: MacroTrends & StockAnalysis.com (split-adjusted, year-end close)
% https://www.macrotrends.net/stocks/charts/AAPL/apple/stock-price-history
% https://stockanalysis.com/stocks/aapl/history/

price_years     = [2019, 2020, 2021, 2022, 2023, 2024, 2025];
annual_price    = [72.62, 129.95, 177.57, 129.93, 192.53, 243.01, 254.49];

% Monthly closing prices 2020-2025 (Jan through Dec each year, approx.)
% Source: https://finance.yahoo.com/quote/AAPL/history/
months_labels = {
    'Jan-20','Feb-20','Mar-20','Apr-20','May-20','Jun-20',
    'Jul-20','Aug-20','Sep-20','Oct-20','Nov-20','Dec-20',
    'Jan-21','Feb-21','Mar-21','Apr-21','May-21','Jun-21',
    'Jul-21','Aug-21','Sep-21','Oct-21','Nov-21','Dec-21',
    'Jan-22','Feb-22','Mar-22','Apr-22','May-22','Jun-22',
    'Jul-22','Aug-22','Sep-22','Oct-22','Nov-22','Dec-22',
    'Jan-23','Feb-23','Mar-23','Apr-23','May-23','Jun-23',
    'Jul-23','Aug-23','Sep-23','Oct-23','Nov-23','Dec-23',
    'Jan-24','Feb-24','Mar-24','Apr-24','May-24','Jun-24',
    'Jul-24','Aug-24','Sep-24','Oct-24','Nov-24','Dec-24',
    'Jan-25','Feb-25','Mar-25','Apr-25'
};

monthly_price = [
    % 2020
    309.51, 298.18, 254.29, 289.07, 317.69, 364.80, ...
    412.23, 462.83, 425.52, 425.12, 481.34, 481.41, ...
    % 2021
    127.17, 121.26, 127.79, 134.43, 127.45, 136.96, ...
    145.86, 151.12, 141.91, 150.43, 160.55, 177.57, ...
    % 2022
    174.78, 174.21, 175.35, 157.96, 148.84, 136.72, ...
    162.51, 174.55, 150.43, 153.34, 148.03, 129.93, ...
    % 2023
    143.96, 147.41, 160.77, 169.68, 177.25, 189.30, ...
    192.46, 187.87, 171.21, 170.77, 189.95, 192.53, ...
    % 2024
    184.40, 182.32, 171.37, 170.73, 192.35, 210.62, ...
    218.54, 226.84, 233.00, 225.91, 237.33, 243.01, ...
    % 2025 (Jan–Apr)
    237.59, 241.84, 218.27, 203.19
];

n_months = length(monthly_price);

%% ─── SECTION 3: STATISTICAL ANALYSIS ───────────────────────────────────
% Monthly Returns
monthly_returns = diff(monthly_price) ./ monthly_price(1:end-1) * 100;

% Core Statistics
stats.mean_ret      = mean(monthly_returns);
stats.median_ret    = median(monthly_returns);
stats.std_ret       = std(monthly_returns);
stats.variance_ret  = var(monthly_returns);
stats.skewness_ret  = skewness(monthly_returns);
stats.kurtosis_ret  = kurtosis(monthly_returns);
stats.min_ret       = min(monthly_returns);
stats.max_ret       = max(monthly_returns);
stats.range_ret     = range(monthly_returns);

% Risk Metrics
risk_free_rate_monthly = 0.43;   % ~5.2% annual / 12 (approx 2023-24 US T-Bill)
excess_returns         = monthly_returns - risk_free_rate_monthly;
stats.sharpe_ratio     = mean(excess_returns) / std(monthly_returns) * sqrt(12);

% Value at Risk (95% confidence)
stats.VaR_95     = -prctile(monthly_returns, 5);
stats.VaR_99     = -prctile(monthly_returns, 1);
stats.CVaR_95    = -mean(monthly_returns(monthly_returns <= -stats.VaR_95));

% Cumulative Return
stats.cum_return_total = (monthly_price(end) / monthly_price(1) - 1) * 100;

% Compound Annual Growth Rate (CAGR)
n_years = n_months / 12;
stats.cagr = ((monthly_price(end) / monthly_price(1))^(1/n_years) - 1) * 100;

% Maximum Drawdown
running_max = cummax(monthly_price);
drawdown    = (monthly_price - running_max) ./ running_max * 100;
stats.max_drawdown = min(drawdown);

% Gross Margin (%)
gross_margin = (gross_profit ./ revenue) * 100;

% Net Profit Margin (%)
net_margin = (net_income ./ revenue) * 100;

% R&D as % of Revenue
rd_pct = (rd_expense ./ revenue) * 100;

%% ─── SECTION 4: PRINT REPORT TO CONSOLE ─────────────────────────────
fprintf('\n');
fprintf('============================================================\n');
fprintf('   APPLE INC. (AAPL) — EQUITY ANALYST REPORT\n');
fprintf('   Analyst: AI Stock Analyst System v1.0\n');
fprintf('   Date: April 2026\n');
fprintf('============================================================\n\n');

fprintf('--- STEP 1: COMPANY OVERVIEW ---\n');
fprintf('  Company : Apple Inc.\n');
fprintf('  Ticker  : AAPL (NASDAQ)\n');
fprintf('  Industry: Consumer Electronics / Technology\n');
fprintf('  Source  : https://investor.apple.com\n\n');

fprintf('--- STEP 2: FINANCIAL FUNDAMENTALS (FY2020–FY2024) ---\n');
fprintf('  %-6s  %10s  %10s  %10s  %8s\n', 'Year','Revenue $B','Net Inc $B','Op Inc $B','EPS $');
for i = 1:length(fiscal_years)
    fprintf('  %-6d  %10.2f  %10.2f  %10.2f  %8.2f\n', ...
        fiscal_years(i), revenue(i)/1000, net_income(i)/1000, ...
        operating_income(i)/1000, eps_diluted(i));
end

fprintf('\n--- STEP 3: STATISTICAL ANALYSIS (Monthly Returns, Jan 2020–Apr 2025) ---\n');
fprintf('  Mean Monthly Return    : %7.3f%%\n', stats.mean_ret);
fprintf('  Median Monthly Return  : %7.3f%%\n', stats.median_ret);
fprintf('  Std Deviation (Monthly): %7.3f%%\n', stats.std_ret);
fprintf('  Variance (Monthly)     : %7.4f\n',   stats.variance_ret);
fprintf('  Skewness               : %7.4f\n',   stats.skewness_ret);
fprintf('  Kurtosis               : %7.4f\n',   stats.kurtosis_ret);
fprintf('  Min Monthly Return     : %7.3f%%\n', stats.min_ret);
fprintf('  Max Monthly Return     : %7.3f%%\n', stats.max_ret);
fprintf('  Sharpe Ratio (Annual)  : %7.4f\n',   stats.sharpe_ratio);
fprintf('  VaR 95%% (Monthly)      : %7.3f%%\n', stats.VaR_95);
fprintf('  VaR 99%% (Monthly)      : %7.3f%%\n', stats.VaR_99);
fprintf('  CVaR 95%% (Monthly)     : %7.3f%%\n', stats.CVaR_95);
fprintf('  Max Drawdown           : %7.3f%%\n', stats.max_drawdown);
fprintf('  Total Return (Period)  : %7.2f%%\n',  stats.cum_return_total);
fprintf('  CAGR (Period)          : %7.2f%%\n',  stats.cagr);

fprintf('\n--- STEP 4: BULL CASE SUMMARY ---\n');
fprintf('  - Services revenue grew from $54B (FY20) to $96B (FY24) — a CAGR of ~15%%\n');
fprintf('  - Gross margin expanded from 38.2%% to 46.2%%\n');
fprintf('  - $108B+ in free cash flow in FY24 — fortress balance sheet\n');
fprintf('  - Apple Intelligence (AI) unlocking new upgrade cycle\n');

fprintf('\n--- STEP 5: BEAR CASE SUMMARY ---\n');
fprintf('  - iPhone revenue essentially flat: $192B (FY21) vs $200B (FY24)\n');
fprintf('  - Regulatory pressure (EU DMA, US DOJ) threatens App Store economics\n');
fprintf('  - China exposure (18%% of sales) is a geopolitical risk\n');
fprintf('  - Valuation: P/E ~28x on $6.11 EPS — priced for perfection\n\n');

%% ─── SECTION 5: DASHBOARD FIGURE ────────────────────────────────────
fig = figure('Name','AAPL Stock Analyst Dashboard', ...
             'Units','normalized', 'OuterPosition',[0 0 1 1], ...
             'Color','w', 'NumberTitle','off');

% Color palette
c_blue   = [0.08 0.40 0.74];
c_green  = [0.13 0.63 0.35];
c_red    = [0.80 0.18 0.18];
c_orange = [0.93 0.55 0.14];
c_purple = [0.49 0.27 0.74];
c_bg     = [0.97 0.97 0.99];

%% — Suptitle
annotation('textbox',[0 0.95 1 0.05], 'String', ...
    'APPLE INC. (AAPL) — AI EQUITY ANALYST DASHBOARD  |  April 2026', ...
    'FontSize',14,'FontWeight','bold','HorizontalAlignment','center', ...
    'EdgeColor','none','BackgroundColor',c_blue,'Color','w');

%% PANEL 1 — Monthly Stock Price (Line Chart)
ax1 = subplot(3,3,1:2);
set(ax1,'Color',c_bg);
hold(ax1,'on');
x_idx = 1:n_months;
plot(ax1, x_idx, monthly_price, 'Color',c_blue, 'LineWidth',2);
fill([x_idx, fliplr(x_idx)], [monthly_price, repmat(min(monthly_price)*0.95,1,n_months)], ...
    c_blue,'FaceAlpha',0.10,'EdgeColor','none');
grid(ax1,'on'); box(ax1,'on');
ax1.GridAlpha = 0.3;
set(ax1,'XTick',1:6:n_months,'XTickLabel',months_labels(1:6:n_months), ...
    'XTickLabelRotation',45,'FontSize',7.5);
ylabel(ax1,'Price (USD $)','FontSize',9);
title(ax1,'Monthly Closing Price — Jan 2020 to Apr 2025','FontSize',10,'FontWeight','bold');
% Annotate ATH
[ath_val, ath_idx] = max(monthly_price);
plot(ax1, ath_idx, ath_val, 'v', 'MarkerFaceColor',c_red,'MarkerEdgeColor',c_red,'MarkerSize',9);
text(ax1, ath_idx-2, ath_val+15, sprintf('ATH $%.0f',ath_val),'FontSize',8,'Color',c_red,'FontWeight','bold');
legend(ax1,{'Close Price'},'Location','northwest','FontSize',8);

%% PANEL 2 — Annual Return Bar Chart
ax2 = subplot(3,3,3);
set(ax2,'Color',c_bg);
ann_ret_pct = diff(annual_price) ./ annual_price(1:end-1) * 100;
yr_labels   = {'2020','2021','2022','2023','2024','2025'};
bar_colors  = repmat(c_green,6,1);
neg_idx     = ann_ret_pct < 0;
bar_colors(neg_idx,:) = repmat(c_red, sum(neg_idx), 1);
b = bar(ax2, ann_ret_pct, 'FaceColor','flat');
b.CData = bar_colors;
b.EdgeColor = 'none';
set(ax2,'XTickLabel',yr_labels,'FontSize',8,'Color',c_bg);
grid(ax2,'on'); ax2.GridAlpha = 0.3;
yline(ax2,0,'k-','LineWidth',1.2);
ylabel(ax2,'Annual Return (%)','FontSize',9);
title(ax2,'Annual Price Return','FontSize',10,'FontWeight','bold');
for i = 1:length(ann_ret_pct)
    text(ax2, i, ann_ret_pct(i) + sign(ann_ret_pct(i))*1.5, ...
        sprintf('%.1f%%',ann_ret_pct(i)), 'HorizontalAlignment','center','FontSize',8,'FontWeight','bold');
end

%% PANEL 3 — Revenue & Net Income Bar Chart
ax3 = subplot(3,3,4:5);
set(ax3,'Color',c_bg);
bar_data = [revenue; net_income; operating_income]' / 1000;
b3 = bar(ax3, bar_data, 'grouped');
b3(1).FaceColor = c_blue;   b3(1).EdgeColor = 'none';
b3(2).FaceColor = c_green;  b3(2).EdgeColor = 'none';
b3(3).FaceColor = c_orange; b3(3).EdgeColor = 'none';
set(ax3,'XTickLabel',string(fiscal_years),'FontSize',9,'Color',c_bg);
grid(ax3,'on'); ax3.GridAlpha = 0.3;
ylabel(ax3,'Amount ($ Billion)','FontSize',9);
title(ax3,'Annual Financials: Revenue / Net Income / Operating Income (FY2020–FY2024)','FontSize',10,'FontWeight','bold');
legend(ax3,{'Revenue','Net Income','Operating Income'},'Location','northwest','FontSize',8);

%% PANEL 4 — EPS Trend (Line + Markers)
ax4 = subplot(3,3,6);
set(ax4,'Color',c_bg);
hold(ax4,'on');
plot(ax4, 1:5, eps_diluted, '-o', 'Color',c_purple,'LineWidth',2,...
    'MarkerFaceColor',c_purple,'MarkerSize',8);
for i = 1:5
    text(ax4, i, eps_diluted(i)+0.12, sprintf('$%.2f',eps_diluted(i)),...
        'HorizontalAlignment','center','FontSize',8,'FontWeight','bold','Color',c_purple);
end
set(ax4,'XTick',1:5,'XTickLabel',string(fiscal_years),'FontSize',8,'Color',c_bg);
grid(ax4,'on'); ax4.GridAlpha = 0.3;
ylabel(ax4,'Diluted EPS ($)','FontSize',9);
title(ax4,'Diluted EPS Trend','FontSize',10,'FontWeight','bold');

%% PANEL 5 — Monthly Returns Histogram
ax5 = subplot(3,3,7);
set(ax5,'Color',c_bg);
histogram(ax5, monthly_returns, 18, 'FaceColor',c_blue,'EdgeColor','w','FaceAlpha',0.85);
xline(ax5, stats.mean_ret,   '--', 'Color',c_green, 'LineWidth',1.8, 'Label','Mean','LabelOrientation','horizontal');
xline(ax5, -stats.VaR_95,    '--', 'Color',c_red,   'LineWidth',1.8, 'Label','VaR 95%','LabelOrientation','horizontal');
grid(ax5,'on'); ax5.GridAlpha = 0.3;
xlabel(ax5,'Monthly Return (%)','FontSize',9);
ylabel(ax5,'Frequency','FontSize',9);
title(ax5,'Distribution of Monthly Returns','FontSize',10,'FontWeight','bold');

%% PANEL 6 — Margin Trends
ax6 = subplot(3,3,8);
set(ax6,'Color',c_bg);
hold(ax6,'on');
plot(ax6, 1:5, gross_margin, '-s','Color',c_blue,'LineWidth',2,'MarkerFaceColor',c_blue,'MarkerSize',7);
plot(ax6, 1:5, net_margin,   '-^','Color',c_green,'LineWidth',2,'MarkerFaceColor',c_green,'MarkerSize',7);
plot(ax6, 1:5, rd_pct,       '-d','Color',c_purple,'LineWidth',2,'MarkerFaceColor',c_purple,'MarkerSize',7);
set(ax6,'XTick',1:5,'XTickLabel',string(fiscal_years),'FontSize',8,'Color',c_bg);
grid(ax6,'on'); ax6.GridAlpha = 0.3;
ylabel(ax6,'Margin (%)','FontSize',9);
legend(ax6,{'Gross Margin','Net Margin','R&D % Rev'},'Location','southwest','FontSize',7);
title(ax6,'Profitability Margins (FY2020–FY2024)','FontSize',10,'FontWeight','bold');

%% PANEL 7 — Statistics Summary Table
ax7 = subplot(3,3,9);
set(ax7,'Visible','off');
stat_labels = {'Mean Ret (mo.)','Std Dev (mo.)','Skewness','Kurtosis',...
               'Sharpe (ann.)','VaR 95% (mo.)','Max Drawdown','CAGR','Total Return'};
stat_values = {sprintf('%.3f%%',stats.mean_ret), ...
               sprintf('%.3f%%',stats.std_ret), ...
               sprintf('%.4f',  stats.skewness_ret), ...
               sprintf('%.4f',  stats.kurtosis_ret), ...
               sprintf('%.4f',  stats.sharpe_ratio), ...
               sprintf('%.3f%%',stats.VaR_95), ...
               sprintf('%.2f%%',stats.max_drawdown), ...
               sprintf('%.2f%%',stats.cagr), ...
               sprintf('%.1f%%',stats.cum_return_total)};
pos = ax7.Position;
tbl = uitable(fig, 'Data',[stat_labels', stat_values'], ...
    'ColumnName',{'Metric','Value'}, ...
    'Units','normalized', ...
    'Position',[pos(1), pos(2), pos(3), pos(4)], ...
    'FontSize',8, ...
    'ColumnWidth',{130, 80}, ...
    'RowName',[]);
title(ax7,'Statistical Summary','FontSize',10,'FontWeight','bold','Visible','on');
text(ax7, 0.5, 1.04,'Statistical Summary','Units','normalized','HorizontalAlignment','center',...
    'FontSize',10,'FontWeight','bold');

%% ─── SECTION 6: SAVE DASHBOARD ──────────────────────────────────────
exportgraphics(fig, 'AAPL_Dashboard.png','Resolution',180);
fprintf('Dashboard saved: AAPL_Dashboard.png\n');

%% ─── SECTION 7: SECOND FIGURE — Drawdown & Cumulative Return ─────────
fig2 = figure('Name','AAPL Risk Analysis','Color','w','Position',[100 100 1200 500]);

% Cumulative return
cum_ret = (monthly_price / monthly_price(1) - 1) * 100;

ax_cr = subplot(1,2,1);
set(ax_cr,'Color',c_bg);
hold on;
plot(ax_cr, x_idx, cum_ret, 'Color',c_blue,'LineWidth',2);
yline(ax_cr, 0,'k--','LineWidth',1);
fill([x_idx, fliplr(x_idx)],[cum_ret, zeros(1,n_months)],c_blue,'FaceAlpha',0.15,'EdgeColor','none');
set(ax_cr,'XTick',1:12:n_months,'XTickLabel',{'2020','2021','2022','2023','2024','2025'},...
    'FontSize',9);
grid(ax_cr,'on'); ax_cr.GridAlpha = 0.3;
xlabel(ax_cr,'Year'); ylabel(ax_cr,'Cumulative Return (%)');
title(ax_cr,'Cumulative Return — Jan 2020 to Apr 2025','FontWeight','bold');

ax_dd = subplot(1,2,2);
set(ax_dd,'Color',c_bg);
hold on;
plot(ax_dd, x_idx, drawdown,'Color',c_red,'LineWidth',2);
fill([x_idx, fliplr(x_idx)],[drawdown, zeros(1,n_months)],c_red,'FaceAlpha',0.25,'EdgeColor','none');
set(ax_dd,'XTick',1:12:n_months,'XTickLabel',{'2020','2021','2022','2023','2024','2025'},...
    'FontSize',9);
grid(ax_dd,'on'); ax_dd.GridAlpha = 0.3;
xlabel(ax_dd,'Year'); ylabel(ax_dd,'Drawdown (%)');
title(ax_dd,'Rolling Drawdown from Peak','FontWeight','bold');

exportgraphics(fig2, 'AAPL_RiskAnalysis.png','Resolution',180);
fprintf('Risk chart saved: AAPL_RiskAnalysis.png\n');

%% ─── SECTION 8: SERVICES REVENUE GROWTH ─────────────────────────────
fig3 = figure('Name','Services Revenue','Color','w','Position',[100 100 700 420]);
ax_sv = axes('Color',c_bg);
hold on;
b_sv = bar(ax_sv, 1:5, services_rev/1000, 'FaceColor','flat','EdgeColor','none');
bar_service_clr = [0.08 0.40 0.74; 0.13 0.45 0.78; 0.18 0.50 0.82; 0.22 0.55 0.86; 0.27 0.60 0.90];
b_sv.CData = bar_service_clr;
plot(ax_sv, 1:5, services_rev/1000, '-o','Color',c_orange,'LineWidth',2,'MarkerFaceColor',c_orange,'MarkerSize',9);
for i = 1:5
    text(ax_sv, i, services_rev(i)/1000+1.5, sprintf('$%.1fB',services_rev(i)/1000),...
        'HorizontalAlignment','center','FontSize',9,'FontWeight','bold');
end
set(ax_sv,'XTick',1:5,'XTickLabel',string(fiscal_years),'FontSize',10);
grid(ax_sv,'on'); ax_sv.GridAlpha = 0.3;
ylabel(ax_sv,'Services Revenue ($ Billion)','FontSize',11);
title(ax_sv,'Apple Services Revenue Growth (FY2020–FY2024)','FontSize',12,'FontWeight','bold');
legend(ax_sv,{'Annual Revenue','Trend Line'},'Location','northwest','FontSize',9);
exportgraphics(fig3,'AAPL_ServicesRevenue.png','Resolution',180);
fprintf('Services chart saved: AAPL_ServicesRevenue.png\n\n');

fprintf('============================================================\n');
fprintf('  All charts exported. Run AAPL_Dashboard_App.m for\n');
fprintf('  the interactive live dashboard.\n');
fprintf('============================================================\n');

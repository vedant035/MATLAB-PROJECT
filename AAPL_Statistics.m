%% ========================================================================
%  AAPL_Statistics.m — Deep Statistical Analysis of Apple Inc. (AAPL)
%  Covers: Descriptive Stats, Risk Metrics, Regression, Monte Carlo
%  Data Source: https://stockanalysis.com/stocks/aapl/history/
%               https://finance.yahoo.com/quote/AAPL/financials/
%  ========================================================================

clc; clear; close all;

%% ─── DATA ────────────────────────────────────────────────────────────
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

% Log returns (more statistically rigorous for financial analysis)
log_returns     = diff(log(monthly_price)) * 100;
simple_returns  = diff(monthly_price) ./ monthly_price(1:end-1) * 100;
n               = length(log_returns);

%% ─── 1. DESCRIPTIVE STATISTICS ──────────────────────────────────────
fprintf('\n========================================================\n');
fprintf('  APPLE INC. (AAPL) — STATISTICAL ANALYSIS REPORT\n');
fprintf('  Period: January 2020 – April 2025 (Monthly Data)\n');
fprintf('========================================================\n\n');

fprintf('1. DESCRIPTIVE STATISTICS (Log Returns, Monthly %%)\n');
fprintf('   %-28s : %8.4f\n','Mean',              mean(log_returns));
fprintf('   %-28s : %8.4f\n','Median',            median(log_returns));
fprintf('   %-28s : %8.4f\n','Std Deviation',     std(log_returns));
fprintf('   %-28s : %8.4f\n','Variance',          var(log_returns));
fprintf('   %-28s : %8.4f\n','Skewness',          skewness(log_returns));
fprintf('   %-28s : %8.4f\n','Excess Kurtosis',   kurtosis(log_returns)-3);
fprintf('   %-28s : %8.4f\n','Kurtosis (raw)',    kurtosis(log_returns));
fprintf('   %-28s : %8.4f\n','Min Return',        min(log_returns));
fprintf('   %-28s : %8.4f\n','Max Return',        max(log_returns));
fprintf('   %-28s : %8.4f\n','Interquartile Range', iqr(log_returns));
fprintf('   %-28s : %8.0f\n','Sample Size (n)',   n);

%% ─── 2. RISK METRICS ────────────────────────────────────────────────
rf_monthly   = 0.43;   % ~5.2% annual / 12 (2023-24 avg US T-Bill rate)
excess_ret   = log_returns - rf_monthly;
sharpe       = mean(excess_ret) / std(log_returns) * sqrt(12);
sortino_neg  = log_returns(log_returns < 0);
sortino_dd   = std(sortino_neg);
sortino      = mean(excess_ret) / sortino_dd * sqrt(12);

% VaR & CVaR
VaR_90  = -prctile(log_returns, 10);
VaR_95  = -prctile(log_returns,  5);
VaR_99  = -prctile(log_returns,  1);
CVaR_95 = -mean(log_returns(log_returns <= -VaR_95));
CVaR_99 = -mean(log_returns(log_returns <= -VaR_99));

% Maximum Drawdown
run_max  = cummax(monthly_price);
drawdown = (monthly_price - run_max) ./ run_max * 100;
max_dd   = min(drawdown);

% CAGR
n_yrs = n / 12;
cagr  = ((monthly_price(end) / monthly_price(1))^(1/n_yrs) - 1) * 100;

% Calmar Ratio
calmar = cagr / abs(max_dd);

fprintf('\n2. RISK METRICS\n');
fprintf('   %-28s : %8.4f\n','Sharpe Ratio (annual)',  sharpe);
fprintf('   %-28s : %8.4f\n','Sortino Ratio (annual)', sortino);
fprintf('   %-28s : %8.2f%%\n','CAGR',                  cagr);
fprintf('   %-28s : %8.2f%%\n','Max Drawdown',          max_dd);
fprintf('   %-28s : %8.4f\n','Calmar Ratio',           calmar);
fprintf('   %-28s : %8.3f%%\n','VaR 90%% (monthly)',    VaR_90);
fprintf('   %-28s : %8.3f%%\n','VaR 95%% (monthly)',    VaR_95);
fprintf('   %-28s : %8.3f%%\n','VaR 99%% (monthly)',    VaR_99);
fprintf('   %-28s : %8.3f%%\n','CVaR 95%% (monthly)',   CVaR_95);
fprintf('   %-28s : %8.3f%%\n','CVaR 99%% (monthly)',   CVaR_99);

%% ─── 3. REGRESSION / TREND ANALYSIS ────────────────────────────────
t = (1:length(monthly_price))';
p_lin  = polyfit(t, monthly_price', 1);  % Linear trend
p_quad = polyfit(t, monthly_price', 2);  % Quadratic trend
fitted_lin  = polyval(p_lin,  t);
fitted_quad = polyval(p_quad, t);

% R-squared
ss_res_lin  = sum((monthly_price' - fitted_lin).^2);
ss_res_quad = sum((monthly_price' - fitted_quad).^2);
ss_tot      = sum((monthly_price' - mean(monthly_price')).^2);
R2_lin      = 1 - ss_res_lin  / ss_tot;
R2_quad     = 1 - ss_res_quad / ss_tot;

fprintf('\n3. TREND REGRESSION\n');
fprintf('   Linear Slope ($/month)  : %8.4f\n', p_lin(1));
fprintf('   Linear Intercept        : %8.4f\n', p_lin(2));
fprintf('   R² (Linear)             : %8.4f\n', R2_lin);
fprintf('   R² (Quadratic)          : %8.4f\n', R2_quad);

%% ─── 4. MONTE CARLO SIMULATION (1-YEAR FORECAST) ────────────────────
rng(42);
n_sim     = 10000;
n_forward = 12; % months
mu_log    = mean(log_returns) / 100;
sig_log   = std(log_returns) / 100;
last_px   = monthly_price(end);

sim_paths = zeros(n_sim, n_forward+1);
sim_paths(:,1) = last_px;
for t_step = 2:n_forward+1
    z = randn(n_sim,1);
    sim_paths(:,t_step) = sim_paths(:,t_step-1) .* exp((mu_log - 0.5*sig_log^2) + sig_log*z);
end

final_prices = sim_paths(:,end);
pct_10  = prctile(final_prices, 10);
pct_25  = prctile(final_prices, 25);
pct_50  = prctile(final_prices, 50);
pct_75  = prctile(final_prices, 75);
pct_90  = prctile(final_prices, 90);
prob_up = mean(final_prices > last_px) * 100;

fprintf('\n4. MONTE CARLO SIMULATION — 12-Month Forward Price\n');
fprintf('   Starting Price          : $%8.2f\n', last_px);
fprintf('   Simulations             : %8d\n',    n_sim);
fprintf('   10th Percentile         : $%8.2f\n', pct_10);
fprintf('   25th Percentile         : $%8.2f\n', pct_25);
fprintf('   Median Forecast         : $%8.2f\n', pct_50);
fprintf('   75th Percentile         : $%8.2f\n', pct_75);
fprintf('   90th Percentile         : $%8.2f\n', pct_90);
fprintf('   Prob(Price > Start)     : %8.1f%%\n', prob_up);

%% ─── 5. NORMALITY TEST (Jarque-Bera) ────────────────────────────────
n_obs = length(log_returns);
jb_stat = n_obs/6 * (skewness(log_returns)^2 + (kurtosis(log_returns)-3)^2/4);
jb_pval = 1 - chi2cdf(jb_stat, 2);
fprintf('\n5. NORMALITY TEST (Jarque-Bera)\n');
fprintf('   JB Statistic            : %8.4f\n', jb_stat);
fprintf('   p-value                 : %8.4f\n', jb_pval);
if jb_pval < 0.05
    fprintf('   Result: REJECT normality at 5%% level (fat tails confirmed)\n');
else
    fprintf('   Result: Cannot reject normality at 5%% level\n');
end

%% ─── 6. PLOTTING ─────────────────────────────────────────────────────
fig = figure('Name','AAPL Statistical Deep-Dive','Color','w','Position',[50 50 1300 800]);

% 6a — QQ Plot
ax1 = subplot(2,3,1);
qqplot(log_returns); title('QQ Plot (Log Returns vs Normal)','FontWeight','bold');
grid on;

% 6b — ACF of returns
ax2 = subplot(2,3,2);
autocorr(log_returns,20);
title('Autocorrelation — Log Returns','FontWeight','bold');

% 6c — Rolling 6-month Std Dev (volatility)
ax3 = subplot(2,3,3);
roll_w = 6;
roll_std = movstd(log_returns, roll_w);
plot(ax3, 1:n, roll_std, 'Color',[0.80 0.18 0.18],'LineWidth',1.8);
grid on; set(ax3,'FontSize',8);
xlabel(ax3,'Month Index'); ylabel(ax3,'Std Dev (%)');
title(ax3,'Rolling 6-Month Volatility','FontWeight','bold');

% 6d — Monte Carlo Fan Chart
ax4 = subplot(2,3,4:5);
hold(ax4,'on');
% Fan bands
x_fwd = (n+1):(n+n_forward+1);
fill([x_fwd, fliplr(x_fwd)], ...
    [prctile(sim_paths,10,1), fliplr(prctile(sim_paths,90,1))], ...
    [0.80 0.90 0.98],'EdgeColor','none','FaceAlpha',0.6);
fill([x_fwd, fliplr(x_fwd)], ...
    [prctile(sim_paths,25,1), fliplr(prctile(sim_paths,75,1))], ...
    [0.50 0.70 0.92],'EdgeColor','none','FaceAlpha',0.7);
plot(ax4, 1:length(monthly_price), monthly_price, 'Color',[0.08 0.40 0.74],'LineWidth',2);
plot(ax4, x_fwd, prctile(sim_paths,50,1), '--','Color',[0.80 0.18 0.18],'LineWidth',2);
xline(ax4, length(monthly_price), 'k--','LineWidth',1.5,'Label','Forecast Start');
grid(ax4,'on');
legend(ax4,{'10-90th Pct','25-75th Pct','Historical','Median Forecast'},'Location','northwest','FontSize',8);
xlabel(ax4,'Month Index'); ylabel(ax4,'Price ($)');
title(ax4,'Monte Carlo 12-Month Price Forecast (10,000 Simulations)','FontWeight','bold');

% 6e — Drawdown
ax5 = subplot(2,3,6);
plot(ax5, drawdown,'Color',[0.80 0.18 0.18],'LineWidth',1.8);
fill([1:length(drawdown), fliplr(1:length(drawdown))], ...
    [drawdown, zeros(1,length(drawdown))], ...
    [0.95 0.78 0.78],'EdgeColor','none','FaceAlpha',0.6);
grid(ax5,'on');
xlabel(ax5,'Month Index'); ylabel(ax5,'Drawdown (%)');
title(ax5,'Drawdown from Peak','FontWeight','bold');
set(ax5,'FontSize',8);
text(ax5,5,-5,sprintf('Max DD: %.2f%%',max_dd),'Color',[0.80 0.18 0.18],'FontSize',9,'FontWeight','bold');

exportgraphics(fig,'AAPL_Statistics.png','Resolution',180);
fprintf('\nStatistics chart saved: AAPL_Statistics.png\n');
fprintf('========================================================\n');

# Trading Patterns & Analytics

## Position Sizing (Fixed Risk %)

Calculate position size based on acceptable loss:

```
risk_amount = equity * risk_percent     # e.g. $10,000 * 2% = $200
distance    = |entry - stop_loss|       # e.g. $100,000 - $97,000 = $3,000
position    = risk_amount / distance    # $200 / $3,000 = 0.0667 BTC
notional    = position * entry_price    # 0.0667 * $100,000 = $6,670
leverage    = notional / margin         # with $667 margin → 10x
```

Always verify:
- `notional <= $10,000` (safety limit)
- `leverage <= 10x` (safety limit)
- `position >= minOrderQty` from instruments-info
- Round to `qtyStep` from instruments-info

## Funding Rate Analysis

### Single Symbol

1. Get current rate: `/v5/market/tickers` → `fundingRate`
2. Get history: `/v5/market/funding/history` → last 50 rates
3. Calculate:
   - Current 8h rate
   - Average daily rate (last 7 days)
   - Annualized rate: `avg_8h * 3 * 365`
   - Trend: increasing / decreasing / stable

### Funding Arbitrage Scan

Screen all linear perpetuals for extreme funding:

```bash
# Step 1: Get all linear tickers
bybit_public "/v5/market/tickers" "category=linear"

# Step 2: Parse and sort by absolute funding rate
# Look for |fundingRate| > 0.01% (extreme)
# Positive rate → short perp opportunity
# Negative rate → long perp opportunity
```

**Arbitrage setup** (positive funding):
1. Buy spot (or hold USDT equivalent)
2. Short perpetual (collect funding)
3. Net delta = 0, earn funding every 8h

**Risk factors:**
- Funding can flip direction
- Spot-perp basis risk
- Exchange counterparty risk

## Liquidation Price Estimation

### Long position (isolated margin):
```
liq_price = entry * (1 - 1/leverage + maint_margin_rate)
```

### Short position (isolated margin):
```
liq_price = entry * (1 + 1/leverage - maint_margin_rate)
```

Where `maint_margin_rate` ≈ 0.5% for BTC, 1% for altcoins (varies by tier).

### Cross margin:
Liquidation uses total account equity — harder to estimate exactly. Use position value vs total equity ratio as proxy.

## Orderbook Depth Analysis

```bash
bybit_public "/v5/market/orderbook" "category=linear&symbol=BTCUSDT&limit=50"
```

Key metrics:
- **Bid-ask spread**: `(ask1 - bid1) / mid_price * 100`
- **Bid depth (5 levels)**: sum of bid sizes for top 5 levels
- **Ask depth (5 levels)**: sum of ask sizes for top 5 levels
- **Imbalance**: `(bid_depth - ask_depth) / (bid_depth + ask_depth)`
  - Positive → more buying pressure
  - Negative → more selling pressure
- **Slippage estimate**: simulate market order fill across levels

## OI + Price Divergence

| OI Change | Price Change | Signal               | Interpretation                |
|-----------|--------------|----------------------|-------------------------------|
| Rising    | Rising       | New longs            | Bullish trend continuation    |
| Rising    | Falling      | New shorts           | Bearish trend continuation    |
| Falling   | Rising       | Short covering       | Weak rally, potential reversal|
| Falling   | Falling      | Long liquidation     | Weak decline, potential bounce|

### How to check:
1. Current OI: from `/v5/market/tickers` → `openInterest`
2. Historical OI: from `/v5/market/open-interest` → `intervalTime=1h`
3. Compare 24h OI change vs 24h price change

## Multi-Symbol Screening

### Top movers
```bash
# Get all linear tickers, sort by price24hPcnt
bybit_public "/v5/market/tickers" "category=linear"
# Parse: sort by abs(price24hPcnt) descending
```

### High volume
```bash
# Same data, sort by turnover24h
# Focus on turnover24h > $100M for liquid markets
```

### Funding anomalies
```bash
# Same data, sort by abs(fundingRate)
# Flag any rate > 0.01% or < -0.01%
```

## Portfolio Summary Pattern

To generate a full account overview:

```bash
# 1. Balance
bybit_get "/v5/account/wallet-balance" "accountType=UNIFIED"

# 2. All positions
bybit_get "/v5/position/list" "category=linear&settleCoin=USDT"

# 3. Active orders
bybit_get "/v5/order/realtime" "category=linear&settleCoin=USDT"

# 4. Recent PnL
bybit_get "/v5/position/closed-pnl" "category=linear&limit=10"
```

Report format:
- Total equity, available balance, margin used %
- Each position: symbol, side, size, entry, current, PnL, TP/SL
- Active orders: symbol, side, type, price, qty, status
- Recent closed PnL: last 5 trades with net result

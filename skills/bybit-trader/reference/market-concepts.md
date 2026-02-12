# Bybit Market Concepts

## Unified Trading Account (UTA)

Bybit UTA holds all assets in a single account for spot, derivatives, and options.
- `accountType=UNIFIED` in all balance queries
- Shared collateral across positions
- Supports multi-asset margin mode

## Categories

| Category  | Description                    | Example symbols    |
|-----------|--------------------------------|--------------------|
| `linear`  | USDT/USDC perpetual futures    | BTCUSDT, ETHUSDT   |
| `inverse` | Coin-margined perpetuals       | BTCUSD, ETHUSD     |
| `spot`    | Spot trading pairs             | BTCUSDT (spot)     |
| `option`  | Options contracts              | BTC-25JAN25-100000-C |

**Most common**: `linear` (USDT perpetuals).

## Funding Rates

Perpetual futures use funding rates to anchor price to spot:
- Settlement every **8 hours**: 00:00, 08:00, 16:00 UTC
- Positive rate → longs pay shorts
- Negative rate → shorts pay longs
- Typical range: -0.01% to +0.03% per 8h

Annualized = rate * 3 * 365 (3 settlements/day).

**Funding arbitrage**: when funding is extreme, hold spot + short perp (or vice versa) to collect funding.

## Margin Modes

| Mode      | Description                                         |
|-----------|-----------------------------------------------------|
| Cross     | All available balance as collateral; shared across positions |
| Isolated  | Fixed margin per position; loss limited to position margin   |

Set via `/v5/position/switch-isolated` or `/v5/position/set-leverage`.

## Position Modes

| Mode     | Description                                          |
|----------|------------------------------------------------------|
| One-way  | Single position per symbol (net long or short)       |
| Hedge    | Separate long and short positions simultaneously     |

Set via `/v5/position/switch-mode`.

## Order Types

| Type           | Description                                            |
|----------------|--------------------------------------------------------|
| `Limit`        | Execute at specified price or better                   |
| `Market`       | Execute immediately at best available price            |

## Time In Force

| TIF   | Description                                                |
|-------|------------------------------------------------------------|
| `GTC` | Good Till Cancel — remains until filled or cancelled       |
| `IOC` | Immediate Or Cancel — fill what's possible, cancel rest    |
| `FOK` | Fill Or Kill — must fill entirely or not at all            |
| `PostOnly` | Limit order that only adds liquidity (maker only)     |

## Liquidation

When margin ratio drops below maintenance margin:
1. **Warning**: approaching liquidation price
2. **Partial liquidation**: reduce position to restore margin
3. **Full liquidation**: position closed at bankruptcy price

Liquidation price depends on:
- Entry price
- Leverage
- Margin mode (cross uses full balance, isolated uses position margin)
- Maintenance margin rate (varies by tier)

**Estimation formula** (simplified, long position, isolated):
```
liq_price = entry_price * (1 - 1/leverage + maintenance_margin_rate)
```

## Open Interest

Total value of outstanding derivative contracts (not yet settled).
- Rising OI + rising price = new longs entering (bullish)
- Rising OI + falling price = new shorts entering (bearish)
- Falling OI + rising price = shorts closing (less conviction)
- Falling OI + falling price = longs closing (less conviction)

## Take Profit / Stop Loss

- Set at order creation or on existing position via `/v5/position/trading-stop`
- TP/SL can be partial (close portion of position)
- Types: `triggerPrice` with `triggerBy` (LastPrice, MarkPrice, IndexPrice)

## Maker/Taker Fees

| Tier       | Maker   | Taker   |
|------------|---------|---------|
| VIP 0      | 0.02%   | 0.055%  |
| VIP 1      | 0.018%  | 0.04%   |

Use limit + PostOnly for maker fees. Market orders always pay taker.

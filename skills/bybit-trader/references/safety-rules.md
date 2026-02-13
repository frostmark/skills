# Safety Rules & Risk Management

## Environment Default

**ALWAYS use testnet by default.** Only switch to mainnet when the user **explicitly** says "mainnet", "real money", or "production".

Before any authenticated call, verify `$BYBIT_ENV`:
```bash
echo "Environment: ${BYBIT_ENV:-testnet}"
```

## Mandatory Confirmation

**NEVER execute a trade without user confirmation.** Before every order:

1. Show an **Order Preview** (see format below)
2. Wait for explicit "yes" / "confirm" / "go ahead"
3. Only then call `/v5/order/create`

This applies to ALL order operations: create, amend, cancel, set TP/SL, change leverage.

## Position Limits

| Rule                    | Limit                                  |
|-------------------------|----------------------------------------|
| Max position size       | 5% of total equity per position        |
| Max leverage            | 10x (unless user explicitly overrides) |
| Max single order value  | $10,000 notional                       |
| Max open positions      | 5 simultaneous positions               |
| Max daily orders        | 50 orders per day                      |

If the user requests something exceeding these limits, **warn them** and ask for explicit override.

## Pre-Trade Checklist

Before placing any order, verify ALL of the following:

1. **Instrument info** — call `/v5/market/instruments-info` to confirm:
   - Symbol exists and is trading (`status: Trading`)
   - Min/max order qty, tick size, lot size
   - Max leverage for the symbol

2. **Account balance** — call `/v5/account/wallet-balance`:
   - Sufficient available balance for margin
   - Current equity and margin usage

3. **Existing positions** — call `/v5/position/list`:
   - Current open positions count (vs 5-position limit)
   - Existing position in same symbol (avoid accidental doubling)

4. **Current price** — call `/v5/market/tickers`:
   - Verify order price is reasonable vs current market
   - For limit orders: warn if price >5% from current price

5. **Liquidation risk** — estimate liquidation price:
   - Warn if liquidation is within 10% of entry
   - Show approximate liquidation price in preview

## Order Preview Format

```
╔══════════════════════════════════════════════╗
║              ORDER PREVIEW                   ║
╠══════════════════════════════════════════════╣
║ Environment: TESTNET                         ║
║ Symbol:      BTCUSDT (Linear Perpetual)      ║
║ Side:        BUY (Long)                      ║
║ Type:        Limit                           ║
║ Quantity:    0.01 BTC                        ║
║ Price:       $90,000.00                      ║
║ Notional:    $900.00                         ║
║ Leverage:    10x                             ║
║ Margin req:  $90.00                          ║
║ Take Profit: $95,000.00 (+5.56%)             ║
║ Stop Loss:   $88,000.00 (-2.22%)             ║
║ Est. liq:    ~$81,818 (-9.09%)               ║
║ Risk/Reward: 1:2.50                          ║
║ Fee (est):   ~$0.50 (taker 0.055%)           ║
╠══════════════════════════════════════════════╣
║ Available balance: $5,000.00                 ║
║ After order:       $4,910.00                 ║
║ Open positions:    2 / 5                     ║
╚══════════════════════════════════════════════╝
```

**Proceed? (yes/no)**

## Error Handling

- `retCode != 0` → display error message, do NOT retry automatically
- `110007` (insufficient balance) → show current balance, suggest smaller size
- `110012` (insufficient available balance) → show margin usage
- `10001` (parameter error) → check instrument info for valid ranges
- Network error → retry once after 2 seconds, then report failure

## Post-Trade Verification

After every order placement:
1. Query `/v5/order/realtime` to confirm order status
2. Report: orderId, status, filled qty
3. If market order: query `/v5/execution/list` for fill price

## Cancel Safety

Before cancelling:
1. Show the order details (side, qty, price, symbol)
2. Confirm with user
3. Cancel and verify via `/v5/order/realtime`

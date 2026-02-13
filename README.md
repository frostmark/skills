# bybit-trader

Claude Code skill for Bybit V5 analytics and trading — market data, positions, orders, funding rates, risk management.

## What it does

- **Market Analytics** — real-time prices, orderbook depth, funding rates, open interest, klines
- **Account Analytics** — wallet balance, equity, margin, fee rates, transaction history
- **Trade Execution** — limit/market orders with TP/SL, amendments, cancellations
- **Position Management** — monitor positions, adjust leverage, set TP/SL
- **Research** — funding arbitrage scans, OI divergence, multi-symbol screening

## Install

```bash
claude skill install frostmark/bybit-trader
```

## Requirements

- **curl** — HTTP requests
- **openssl** — HMAC-SHA256 signing
- **python3**, **perl**, or GNU **date** — millisecond timestamps (at least one; checked in this order)

All three are pre-installed on macOS and most Linux distributions.

## Setup

1. Create API keys on [Bybit Testnet](https://testnet.bybit.com) (API Management → Create New Key)
2. Copy the example env file and fill in your credentials:

```bash
cp .env.example .env
# Edit .env with your API key and secret
```

Or add to your shell profile (`~/.zshrc` or `~/.bashrc`):

```bash
export BYBIT_API_KEY="your-api-key"
export BYBIT_API_SECRET="your-api-secret"
export BYBIT_ENV="testnet"
```

3. Reload: `source ~/.zshrc`

## Quick start

Ask Claude:
- "What's the BTC funding rate on Bybit?"
- "Show me the ETHUSDT orderbook on Bybit"
- "What are my open positions on Bybit?"
- "Scan for funding arbitrage opportunities on Bybit"
- "Place a limit buy 0.01 BTC at $90,000 on Bybit testnet"

## What's inside

```
bybit-trader/
├── .claude-plugin/
│   └── marketplace.json
├── skills/
│   └── bybit-trader/
│       ├── SKILL.md                    # Skill entry point
│       ├── reference/
│       │   ├── api-auth.md             # HMAC signing, headers, rate limits
│       │   ├── api-endpoints.md        # All V5 endpoints with params/responses
│       │   ├── safety-rules.md         # Position limits, confirmations, risk checks
│       │   ├── trading-patterns.md     # Position sizing, funding arb, OI analysis
│       │   ├── market-concepts.md      # Funding, margin, liquidation, order types
│       │   └── examples/               # 12 ready-to-use curl examples
│       └── scripts/
│           └── bybit-sign.sh           # HMAC-SHA256 signing helper
├── README.md
├── LICENSE
└── .gitignore
```

## Endpoints covered

| Category   | Endpoints                                                           |
|------------|---------------------------------------------------------------------|
| Market     | tickers, orderbook, kline, funding/history, open-interest, instruments-info |
| Account    | wallet-balance, fee-rate, transaction-log                           |
| Position   | list, closed-pnl, trading-stop, set-leverage                       |
| Orders     | create, amend, cancel, realtime, execution/list                     |

## Safety

- **Testnet by default** — mainnet only when explicitly requested
- **Mandatory confirmation** before every trade
- **Position limits** — max 5% equity, 10x leverage, $10K per order, 5 positions
- **Pre-trade checklist** — instrument info, balance, positions, price, liquidation risk

## License

MIT

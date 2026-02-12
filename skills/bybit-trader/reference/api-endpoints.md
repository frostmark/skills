# Bybit V5 API Endpoints Reference

## Market Data (Public — no auth required)

### GET /v5/market/tickers
Current price, 24h volume, funding rate for one or all symbols.

**Params:**
| Param    | Required | Description                       |
|----------|----------|-----------------------------------|
| category | Yes      | `linear`, `inverse`, `spot`       |
| symbol   | No       | e.g. `BTCUSDT` (omit for all)     |

**Response** `result.list[]`:
```
symbol, lastPrice, highPrice24h, lowPrice24h, prevPrice24h, volume24h,
turnover24h, price24hPcnt, fundingRate, nextFundingTime,
bid1Price, bid1Size, ask1Price, ask1Size, markPrice, indexPrice,
openInterest, openInterestValue
```

### GET /v5/market/orderbook
Order book depth.

**Params:**
| Param    | Required | Description                     |
|----------|----------|---------------------------------|
| category | Yes      | `linear`, `inverse`, `spot`     |
| symbol   | Yes      | e.g. `BTCUSDT`                  |
| limit    | No       | 1-500 (default 25)             |

**Response** `result`:
```
s (symbol), b[][] (bids: [price, size]), a[][] (asks: [price, size]),
ts, u (update id)
```

### GET /v5/market/kline
Candlestick/OHLCV data.

**Params:**
| Param    | Required | Description                              |
|----------|----------|------------------------------------------|
| category | Yes      | `linear`, `inverse`, `spot`              |
| symbol   | Yes      | e.g. `BTCUSDT`                           |
| interval | Yes      | `1`,`3`,`5`,`15`,`30`,`60`,`120`,`240`,`360`,`720`,`D`,`W`,`M` |
| start    | No       | Start timestamp ms                       |
| end      | No       | End timestamp ms                         |
| limit    | No       | 1-1000 (default 200)                    |

**Response** `result.list[][]`: `[startTime, open, high, low, close, volume, turnover]`

### GET /v5/market/funding/history
Historical funding rates.

**Params:**
| Param    | Required | Description                        |
|----------|----------|------------------------------------|
| category | Yes      | `linear`, `inverse`                |
| symbol   | Yes      | e.g. `BTCUSDT`                     |
| startTime| No       | Start timestamp ms                 |
| endTime  | No       | End timestamp ms                   |
| limit    | No       | 1-200 (default 200)              |

**Response** `result.list[]`:
```
symbol, fundingRate, fundingRateTimestamp
```

### GET /v5/market/open-interest
Open interest data over time.

**Params:**
| Param       | Required | Description                     |
|-------------|----------|---------------------------------|
| category    | Yes      | `linear`, `inverse`             |
| symbol      | Yes      | e.g. `BTCUSDT`                  |
| intervalTime| Yes      | `5min`,`15min`,`30min`,`1h`,`4h`,`1d` |
| startTime   | No       | Start timestamp ms              |
| endTime     | No       | End timestamp ms                |
| limit       | No       | 1-200 (default 50)            |

**Response** `result.list[]`:
```
openInterest, timestamp
```

### GET /v5/market/instruments-info
Contract specifications.

**Params:**
| Param    | Required | Description                        |
|----------|----------|------------------------------------|
| category | Yes      | `linear`, `inverse`, `spot`        |
| symbol   | No       | e.g. `BTCUSDT`                     |
| limit    | No       | 1-1000 (default 500)             |

**Response** `result.list[]`:
```
symbol, contractType, status, baseCoin, quoteCoin, settleCoin,
launchTime, deliveryTime, priceScale, leverageFilter{minLeverage, maxLeverage, leverageStep},
priceFilter{minPrice, maxPrice, tickSize},
lotSizeFilter{minOrderQty, maxOrderQty, qtyStep, minNotionalValue},
fundingInterval
```

---

## Account (Auth required)

### GET /v5/account/wallet-balance
Account balance and equity.

**Params:**
| Param       | Required | Description              |
|-------------|----------|--------------------------|
| accountType | Yes      | `UNIFIED`                |
| coin        | No       | e.g. `USDT` (omit for all)|

**Response** `result.list[0]`:
```
accountType, totalEquity, totalWalletBalance, totalAvailableBalance,
totalPerpUPL, totalInitialMargin, totalMaintenanceMargin,
coin[]{coin, equity, walletBalance, availableToWithdraw, unrealisedPnl,
       cumRealisedPnl, borrowAmount}
```

### GET /v5/account/fee-rate
Trading fee rates.

**Params:**
| Param    | Required | Description          |
|----------|----------|----------------------|
| category | Yes      | `linear`, `inverse`, `spot` |
| symbol   | No       | e.g. `BTCUSDT`       |

**Response** `result.list[]`:
```
symbol, makerFeeRate, takerFeeRate
```

### GET /v5/account/transaction-log
Transaction history (PnL, fees, funding).

**Params:**
| Param    | Required | Description                         |
|----------|----------|-------------------------------------|
| accountType | No   | `UNIFIED`                           |
| category | No      | `linear`, `spot`                    |
| type     | No      | `TRADE`,`SETTLEMENT`,`TRANSFER`,`FEE` |
| startTime| No      | Start timestamp ms                  |
| endTime  | No      | End timestamp ms                    |
| limit    | No      | 1-50 (default 20)                  |

**Response** `result.list[]`:
```
symbol, side, funding, fee, cashFlow, type, transactionTime
```

---

## Positions (Auth required)

### GET /v5/position/list
Current open positions.

**Params:**
| Param    | Required | Description                    |
|----------|----------|--------------------------------|
| category | Yes      | `linear`, `inverse`            |
| symbol   | No       | e.g. `BTCUSDT` (omit for all) |
| settleCoin| No     | e.g. `USDT`                    |

**Response** `result.list[]`:
```
symbol, side, size, avgPrice, markPrice, positionValue, leverage,
unrealisedPnl, cumRealisedPnl, takeProfit, stopLoss, trailingStop,
liqPrice, positionMM, positionIM, positionIdx, riskId, riskLimitValue,
createdTime, updatedTime
```

### GET /v5/position/closed-pnl
Closed position PnL history.

**Params:**
| Param    | Required | Description             |
|----------|----------|-------------------------|
| category | Yes      | `linear`, `inverse`     |
| symbol   | No       | e.g. `BTCUSDT`          |
| startTime| No       | Start timestamp ms      |
| endTime  | No       | End timestamp ms        |
| limit    | No       | 1-200 (default 50)     |

**Response** `result.list[]`:
```
symbol, side, qty, avgEntryPrice, avgExitPrice, closedPnl,
orderType, leverage, createdTime, updatedTime
```

### POST /v5/position/trading-stop
Set TP/SL on an existing position.

**Body:**
```json
{
  "category": "linear",
  "symbol": "BTCUSDT",
  "takeProfit": "105000",
  "stopLoss": "95000",
  "tpTriggerBy": "MarkPrice",
  "slTriggerBy": "MarkPrice",
  "positionIdx": 0
}
```

- `positionIdx`: `0` = one-way, `1` = hedge-buy, `2` = hedge-sell

### POST /v5/position/set-leverage
Set position leverage.

**Body:**
```json
{
  "category": "linear",
  "symbol": "BTCUSDT",
  "buyLeverage": "10",
  "sellLeverage": "10"
}
```

---

## Orders (Auth required)

### POST /v5/order/create
Place a new order.

**Body:**
```json
{
  "category": "linear",
  "symbol": "BTCUSDT",
  "side": "Buy",
  "orderType": "Limit",
  "qty": "0.01",
  "price": "90000",
  "timeInForce": "GTC",
  "positionIdx": 0,
  "reduceOnly": false,
  "orderLinkId": "my-order-001"
}
```

| Field        | Required | Description                                |
|--------------|----------|--------------------------------------------|
| category     | Yes      | `linear`, `inverse`, `spot`                |
| symbol       | Yes      | e.g. `BTCUSDT`                             |
| side         | Yes      | `Buy` or `Sell`                            |
| orderType    | Yes      | `Limit` or `Market`                        |
| qty          | Yes      | Order quantity in base coin                |
| price        | Limit    | Required for Limit orders                  |
| timeInForce  | No       | `GTC`, `IOC`, `FOK`, `PostOnly` (default `GTC`) |
| positionIdx  | No       | `0`=one-way, `1`=hedge-buy, `2`=hedge-sell |
| reduceOnly   | No       | `true` = close only (no new position)      |
| takeProfit   | No       | TP trigger price                           |
| stopLoss     | No       | SL trigger price                           |
| orderLinkId  | No       | Custom order ID (max 36 chars)             |

**Response** `result`:
```
orderId, orderLinkId
```

### POST /v5/order/amend
Modify an active order.

**Body:**
```json
{
  "category": "linear",
  "symbol": "BTCUSDT",
  "orderId": "xxx-xxx-xxx",
  "price": "91000",
  "qty": "0.02"
}
```

### POST /v5/order/cancel
Cancel an active order.

**Body:**
```json
{
  "category": "linear",
  "symbol": "BTCUSDT",
  "orderId": "xxx-xxx-xxx"
}
```

### GET /v5/order/realtime
Query active (unfilled/partially filled) orders.

**Params:**
| Param    | Required | Description                    |
|----------|----------|--------------------------------|
| category | Yes      | `linear`, `inverse`, `spot`    |
| symbol   | No       | e.g. `BTCUSDT` (omit for all) |
| orderId  | No       | Specific order                 |
| limit    | No       | 1-50 (default 20)            |

**Response** `result.list[]`:
```
orderId, orderLinkId, symbol, side, orderType, price, qty, cumExecQty,
cumExecValue, avgPrice, orderStatus, timeInForce, reduceOnly,
takeProfit, stopLoss, createdTime, updatedTime
```

### GET /v5/execution/list
Execution (fill) history.

**Params:**
| Param    | Required | Description                    |
|----------|----------|--------------------------------|
| category | Yes      | `linear`, `inverse`, `spot`    |
| symbol   | No       | e.g. `BTCUSDT`                 |
| orderId  | No       | Specific order                 |
| startTime| No       | Start timestamp ms             |
| endTime  | No       | End timestamp ms               |
| limit    | No       | 1-100 (default 50)            |

**Response** `result.list[]`:
```
symbol, side, orderId, execId, execPrice, execQty, execValue,
execType, execFee, isMaker, orderType, execTime
```

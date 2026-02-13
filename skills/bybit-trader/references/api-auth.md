# Bybit V5 API Authentication

## Base URLs

| Environment | URL                              |
|-------------|----------------------------------|
| Testnet     | `https://api-testnet.bybit.com`  |
| Mainnet     | `https://api.bybit.com`          |

Select via `$BYBIT_ENV`: `testnet` (default) or `mainnet`.

## Public vs Private Endpoints

**Public** (no auth): all `/v5/market/*` endpoints — tickers, orderbook, kline, funding, OI, instruments.

**Private** (auth required): account, position, order, execution endpoints.

## Authentication Headers

Every private request must include:

| Header                | Value                                    |
|-----------------------|------------------------------------------|
| `X-BAPI-API-KEY`     | Your API key                             |
| `X-BAPI-TIMESTAMP`   | Current UTC timestamp in **milliseconds**|
| `X-BAPI-SIGN`        | HMAC-SHA256 signature                    |
| `X-BAPI-RECV-WINDOW` | `5000` (ms tolerance for clock skew)     |
| `Content-Type`       | `application/json`                       |

## Signature Algorithm

```
sign_string = timestamp + api_key + recv_window + payload
signature   = HMAC-SHA256(sign_string, api_secret)
```

- **GET requests**: `payload` = query string (e.g. `accountType=UNIFIED&coin=BTC`)
- **POST requests**: `payload` = raw JSON body (e.g. `{"category":"linear","symbol":"BTCUSDT",...}`)
- **No payload**: `payload` = empty string

### Bash implementation

```bash
timestamp=$(python3 -c 'import time; print(int(time.time() * 1000))')
sign_str="${timestamp}${BYBIT_API_KEY}${recv_window}${payload}"
signature=$(echo -n "$sign_str" | openssl dgst -sha256 -hmac "$BYBIT_API_SECRET" | sed 's/.*= //')
```

## Rate Limits

| Category       | Limit            | Notes                          |
|----------------|------------------|--------------------------------|
| IP (public)    | 600 req / 5 sec  | Market data endpoints          |
| Trade (auth)   | 10-20 req / sec  | Order create/amend/cancel      |
| Query (auth)   | 50 req / sec     | Account, position, order query |

Exceeding limits returns `retCode: 10006`. Back off and retry after 1 second.

## Error Handling

Every response has this structure:
```json
{
  "retCode": 0,
  "retMsg": "OK",
  "result": { ... },
  "time": 1234567890123
}
```

- `retCode == 0` → success
- `retCode != 0` → error, check `retMsg` for details

Common error codes:
- `10001` — Parameter error
- `10003` — Invalid API key
- `10004` — Sign error
- `10005` — Permission denied
- `10006` — Rate limit
- `110007` — Insufficient balance
- `110012` — Insufficient available balance for order
- `110043` — Position does not exist

## Environment Variables

```bash
export BYBIT_API_KEY="your-api-key"
export BYBIT_API_SECRET="your-api-secret"
export BYBIT_ENV="testnet"   # or "mainnet"
```

## Signing Helper

Use `source scripts/bybit-sign.sh` (relative to the skill root) to load helper functions:
- `bybit_public endpoint params` — GET without auth
- `bybit_get endpoint params` — GET with auth
- `bybit_post endpoint body` — POST with auth

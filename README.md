# TicketsData API: On-Demand Event and Ticket Lookups

On-demand event and ticket lookups through one REST API. You pass a public event, and TicketsData looks up its live listings, prices, fees and seat details across ten primary and secondary marketplaces, then returns clean JSON in seconds.

[Website](https://ticketsdata.com) · [Docs](https://ticketsdata.com/docs) · [Postman Docs](https://documenter.getpostman.com/view/60126198/2sBYHaNGXz) · [Pricing](https://ticketsdata.com/pricing) · [Supported marketplaces](https://ticketsdata.com/marketplaces) · [MCP server](https://github.com/ticketsdata/ticketsdata-mcp)

> **Independent service.** TicketsData is an independent on-demand tool. It is not affiliated with, endorsed by or sponsored by any ticket marketplace. All marketplace names are trademarks of their respective owners.

---

## Why TicketsData

- **Looked up live, no cache.** Every request is a fresh lookup of publicly available information at the moment you ask. Typical responses take 1 to 2 seconds, and some come back in under a second.
- **One API, one format.** The same request format works across ten primary and resale marketplaces. The current platform codes are in your dashboard and in the `list_marketplaces` tool, which uses no credits.
- **Full listings, no pagination.** All pages of an event are merged into one response.
- **Seat-level detail.** Section, row, quantity, splits, list price, fees and all-in price, plus primary or resale inventory type.
- **Cross-market reports.** Match one event across marketplaces and compare all-in prices, availability and section-level price spreads in a single call.
- **AI ready.** An official MCP server brings ticket price lookups into Claude, Cursor and other AI assistants.

## Quick start

1. Create an account at [ticketsdata.com](https://ticketsdata.com) and choose a plan on the [Pricing](https://ticketsdata.com/pricing) page.
2. Use your account email and password to authenticate.
3. Make your first request:

```bash
curl -G "https://ticketsdata.com/fetch" \
  --data-urlencode "username=$TD_USERNAME" \
  --data-urlencode "password=$TD_PASSWORD" \
  --data-urlencode "platform=PLATFORM" \
  --data-urlencode "event_url=EVENT_URL"
```

Keep your credentials in environment variables and always use HTTPS.

**Prefer Postman?** Open the official [TicketsData API collection](https://documenter.getpostman.com/view/60126198/2sBYHaNGXz), fork it from the [TicketsData workspace](https://www.postman.com/ticketsdata), set the `username` and `password` variables to your account email and password, and run any endpoint.

## Authentication

Every request takes two query parameters:

| Parameter | Value |
|---|---|
| `username` | Your TicketsData account email |
| `password` | Your TicketsData account password |

## Endpoints

Base URL: `https://ticketsdata.com`

### `GET /fetch`: live listings for one event

| Parameter | Required | Description |
|---|---|---|
| `platform` | yes | The platform code for the marketplace. Get the codes from your dashboard or the `list_marketplaces` tool, which uses no credits |
| `event_url` | yes | Full event URL (an event ID on the marketplaces that accept one) |
| `mode` | no | Per-marketplace view filters, for example `availability`, `pricing`, `quickpicks` on a primary marketplace, or `all` / `qty=N` on some resale marketplaces. See `list_marketplaces` |

Cost: 1 API credit.

### `GET /events`: upcoming events for a performer, venue or organizer

| Parameter | Required | Description |
|---|---|---|
| `platform` | yes | Marketplace name |
| `performer_url` | yes* | Performer, artist or organizer page URL |
| `venue_url` | where supported | A venue or promoter page URL, on the marketplaces that accept one |

Cost: 1 API credit.

### `GET /events?mode=all`: event catalog snapshots

Full or incremental snapshot of the TicketsData event catalog, with filters such as `country`, `state`, `city`, `q`, `date_from`, `date_to`, `updated_since` and cursor pagination. Available on Pro and above. Call with `help=1` to list every parameter without using a credit. See the [docs](https://ticketsdata.com/docs) for details.

### `GET /match`: cross-market report

| Parameter | Required | Description |
|---|---|---|
| `event_url` | yes | Event URL from any supported resale marketplace |

Matches the event on other marketplaces and returns per-market summaries, a cross-market snapshot, section price spreads and recommendations. Cost: 1 report plus up to 12 API credits. Available on Pro and above.

## Code examples

### Python

```python
import os
import requests

params = {
    "username": os.environ["TD_USERNAME"],
    "password": os.environ["TD_PASSWORD"],
    "platform": "PLATFORM",
    "event_url": "EVENT_URL",
}

r = requests.get("https://ticketsdata.com/fetch", params=params, timeout=60)
r.raise_for_status()
data = r.json()

print(data["status"], data["platform"], f'{data["response_s"]}s')
print("Credits left:", data["quota_remaining"])
```

### Node.js (18+)

```javascript
const params = new URLSearchParams({
  username: process.env.TD_USERNAME,
  password: process.env.TD_PASSWORD,
  platform: "PLATFORM",
  event_url: "EVENT_URL",
});

const res = await fetch(`https://ticketsdata.com/fetch?${params}`);
if (!res.ok) throw new Error(`HTTP ${res.status}`);
const data = await res.json();

console.log(data.status, data.platform, `${data.response_s}s`);
console.log("Credits left:", data.quota_remaining);
```

More examples: [`python_example.py`](python_example.py), [`node_example.js`](node_example.js), [`curl_example.sh`](curl_example.sh), and the [Postman collection](https://documenter.getpostman.com/view/60126198/2sBYHaNGXz).

## Response format

Every `/fetch` response uses the same envelope. The `body` contains the listing details for the event.

```json
{
  "status": 200,
  "platform": "PLATFORM",
  "body": {
    "_embedded": {
      "offer": [
        {
          "offerId": "...",
          "section": "605",
          "row": "-",
          "listPrice": "380.00",
          "totalPrice": 459.80,
          "inventoryType": "resale",
          "sellableQuantities": [1, 2, 3, 4]
        }
      ]
    }
  },
  "response_s": 2.14,
  "quota_remaining": 117382
}
```

## Errors

| HTTP | Code | Meaning |
|---|---|---|
| 400 | `invalid_url` | Malformed or unrecognized event URL |
| 400 | `performer_not_found` | Performer page not found |
| 401 | | Invalid credentials |
| 402 | `quota_exceeded` | Monthly credits used up |
| 403 | `plan_restriction` | Feature not in your plan (credit refunded) |
| 404 | `event_not_found` | Event removed or no longer exists |
| 429 | | Too many requests |
| 503 | `service_unavailable` | Marketplace temporarily unavailable |
| 504 | `timeout` | Request timed out |

Retry `503` and `504` up to two times (wait 1.5 s, then 3 s). Other errors are deterministic, so don't retry them.

## Limits

- `/fetch` and `/events` cost 1 API credit each. Credits reset every billing month and don't roll over.
- Shared plans allow 5 to 15 concurrent requests.
- Custom setups are available for larger workloads. [Contact us](https://ticketsdata.com/contact?topic=dedicated).

## MCP server

Run ticket price lookups from AI assistants with the official [TicketsData MCP server](https://github.com/ticketsdata/ticketsdata-mcp).

## Use cases

- Ticket brokers: on-demand price and availability lookups across marketplaces
- Pricing and analytics teams: market and demand research
- Developers: one API in place of a separate integration per marketplace
- AI assistants: ticket price lookups through MCP

## Support

- Docs: [ticketsdata.com/docs](https://ticketsdata.com/docs)
- Postman: [TicketsData API collection](https://documenter.getpostman.com/view/60126198/2sBYHaNGXz) · [workspace](https://www.postman.com/ticketsdata)
- FAQ: [ticketsdata.com/faq](https://ticketsdata.com/faq)
- Email: info@ticketsdata.com

## License

The code examples in this repository are released under the [MIT License](LICENSE). Use of the TicketsData API is governed by the [TicketsData Terms of Service](https://ticketsdata.com/legal/terms).

---

TicketsData™ and the TD logo are trade marks of TicketsData Ltd, registered in England and Wales (company no. 17150266). [ticketsdata.com](https://ticketsdata.com) is the only official TicketsData website.

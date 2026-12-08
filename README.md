# domain-ssl-expiry-monitor-examples

Examples for calling the [Domain & SSL Certificate Expiry Monitor](https://apify.com/duongtuanvu1111/domain-ssl-expiry-monitor) Apify actor from your own code and automation tools.

The actor checks a list of domains and returns one row per domain with:

- SSL certificate expiry, issuer, hostname match and chain check (port 443),
- domain registration expiry, registrar and nameservers via RDAP (the JSON replacement for WHOIS),
- A, AAAA, MX and NS records, plus whether SPF and DMARC exist,
- a list of `alerts`, a `hasAlert` flag, and `changes` since the previous run.

This repo contains only examples. The actor itself runs on Apify.

## Quick start

1. Create a free Apify account and copy your API token from **Console > Settings > API & Integrations**.
2. Export it. Never commit it.

   ```bash
   export APIFY_TOKEN=your_token_here
   ```

3. Run one of the examples:

   ```bash
   ./examples/curl.sh                                   # curl (+ jq if installed)

   pip install apify-client
   python examples/python_example.py                    # Python

   npm install apify-client
   node examples/javascript_example.mjs                 # Node.js 18+
   ```

Example input:

```json
{
    "domains": ["yourcompany.com", "www.yourshop.com", "yourbrand.co.uk"],
    "warnDays": 30,
    "onlyAlerts": true,
    "trackIpChanges": false,
    "checkSsl": true,
    "checkDomain": true,
    "checkDns": true
}
```

Only `domains` is required. `onlyAlerts: true` returns only domains with an alert or a change, which is what you want for a daily scheduled run.

## What is in here

| Path | What it does |
|---|---|
| [`examples/curl.sh`](examples/curl.sh) | Runs the actor synchronously and prints one line per domain |
| [`examples/python_example.py`](examples/python_example.py) | Same with the `apify-client` Python package |
| [`examples/javascript_example.mjs`](examples/javascript_example.mjs) | Same with the `apify-client` npm package |
| [`n8n/workflow.json`](n8n/workflow.json) | n8n workflow: daily schedule, run the actor, send Slack and email when `hasAlert` is true |
| [`INTEGRATION.md`](INTEGRATION.md) | Step-by-step setup for n8n, Make, Zapier/webhooks, Google Sheets and plain cron |

## Good to know

- Country TLDs without a public RDAP service (for example .de, .io, .jp, .ch, .co, .vn) still get SSL and DNS data, but no registration expiry. Those rows have `status: "partial"` and an explanation in `errors`.
- History (used for `changes`) is kept per saved Apify task. Runs started directly through the API without a task share one history.
- Price: $2.50 per 1,000 domains checked. With `onlyAlerts` on, quiet domains are not returned and not charged.

## Links

- Actor page: https://apify.com/duongtuanvu1111/domain-ssl-expiry-monitor
- Actor ID for the API: `duongtuanvu1111~domain-ssl-expiry-monitor`
- Apify API docs: https://docs.apify.com/api/v2
- apify-client for Python: https://docs.apify.com/api/client/python
- apify-client for JavaScript: https://docs.apify.com/api/client/js

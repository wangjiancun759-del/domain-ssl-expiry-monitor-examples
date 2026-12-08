"""Run Domain & SSL Certificate Expiry Monitor and print domains that need attention.

pip install apify-client
APIFY_TOKEN=... python python_example.py
"""
import os

from apify_client import ApifyClient

client = ApifyClient(os.environ["APIFY_TOKEN"])

run_input = {
    "domains": ["apify.com", "github.com", "expired.badssl.com"],
    "warnDays": 30,
    "onlyAlerts": False,  # True: return only domains with an alert or a change
}

# Starts the run and waits for it to finish.
run = client.actor("duongtuanvu1111/domain-ssl-expiry-monitor").call(run_input=run_input)

for item in client.dataset(run["defaultDatasetId"]).iterate_items():
    line = f"{item['domain']}: ssl {item['daysToSslExpiry']}d, domain {item['daysToDomainExpiry']}d"
    if item["hasAlert"]:
        print(f"ALERT {line} -> {', '.join(item['alerts'])}")
    else:
        print(f"ok    {line}")
    if item["errors"]:  # e.g. TLDs without RDAP (.de, .io, .jp ...) give status "partial"
        print(f"      note: {'; '.join(item['errors'])}")

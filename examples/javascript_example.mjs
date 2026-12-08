// Run Domain & SSL Certificate Expiry Monitor and print domains that need attention.
//
// npm install apify-client
// APIFY_TOKEN=... node javascript_example.mjs
import { ApifyClient } from 'apify-client';

const client = new ApifyClient({ token: process.env.APIFY_TOKEN });

const input = {
    domains: ['apify.com', 'github.com', 'expired.badssl.com'],
    warnDays: 30,
    onlyAlerts: false, // true: return only domains with an alert or a change
};

// Starts the run and waits for it to finish.
const run = await client.actor('duongtuanvu1111/domain-ssl-expiry-monitor').call(input);
const { items } = await client.dataset(run.defaultDatasetId).listItems();

for (const item of items) {
    const line = `${item.domain}: ssl ${item.daysToSslExpiry}d, domain ${item.daysToDomainExpiry}d`;
    console.log(item.hasAlert ? `ALERT ${line} -> ${item.alerts.join(', ')}` : `ok    ${line}`);
    if (item.errors.length) console.log(`      note: ${item.errors.join('; ')}`);
}

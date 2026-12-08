# Integration guide

How to get a message when one of your domains or SSL certificates needs attention, using the [Domain & SSL Certificate Expiry Monitor](https://apify.com/duongtuanvu1111/domain-ssl-expiry-monitor) actor.

All options below rely on the same three facts:

- Each result row is one domain. The `hasAlert` field is `true` when the `alerts` list is not empty.
- With `"onlyAlerts": true`, a run returns only domains that have an alert or a change since the previous run. Quiet domains are checked but not returned and not charged. A row can have a change (for example a renewed certificate) and `hasAlert: false`, so filter on `hasAlert` if you only want problems.
- History, which `changes` and the change alerts depend on, is kept per saved Apify task. Runs started straight from the API without a task share one history called `default`.

Useful API endpoints (send your token as `Authorization: Bearer <APIFY_TOKEN>`):

| What | Endpoint |
|---|---|
| Run and wait for the rows (max 300 s) | `POST https://api.apify.com/v2/acts/duongtuanvu1111~domain-ssl-expiry-monitor/run-sync-get-dataset-items` |
| Start a run without waiting | `POST https://api.apify.com/v2/acts/duongtuanvu1111~domain-ssl-expiry-monitor/runs` |
| Rows of the last successful run | `GET https://api.apify.com/v2/acts/duongtuanvu1111~domain-ssl-expiry-monitor/runs/last/dataset/items?status=SUCCEEDED` |

Get your token in **Apify Console > Settings > API & Integrations**.

## Option 0: schedule inside Apify (recommended base for all options)

1. Open the [actor page](https://apify.com/duongtuanvu1111/domain-ssl-expiry-monitor) and click **Try for free**.
2. Paste your domains, set **Warn days before expiry** (default 30), and turn on **Only return domains with an alert or a change**.
3. Click **Start** once to check that the domains are read correctly.
4. Click **Save as a new task**. Give it a name such as `client-domains-daily`.
5. Go to **Schedules > Create new**, choose daily at a fixed hour, and add the task.

Now Apify runs the check every day. The sections below send the results somewhere you will see them.

## n8n

Import [`n8n/workflow.json`](n8n/workflow.json), or build it yourself:

1. In n8n, create a credential of type **Header Auth**. Set **Name** to `Authorization` and **Value** to `Bearer <your Apify token>`.
2. Add a **Schedule Trigger** node: every day, at 08:00.
3. Add an **HTTP Request** node:
   - Method: `POST`
   - URL: `https://api.apify.com/v2/acts/duongtuanvu1111~domain-ssl-expiry-monitor/run-sync-get-dataset-items`
   - Authentication: Generic Credential Type, then Header Auth, then the credential from step 1
   - Send Body: on, Body Content Type: JSON, Specify Body: Using JSON
   - JSON: `{"domains": ["yourcompany.com", "www.yourshop.com"], "warnDays": 30, "onlyAlerts": true}`
   - Options, Timeout: `310000` (the sync endpoint waits up to 300 seconds)

   n8n turns each row of the returned array into one item. If no domain has an alert or change, the array is empty and the workflow stops here.
4. Add an **IF** node with the condition `{{ $json.hasAlert }}` (Boolean) **is true**.
5. On the true branch, add a **Slack** node (Send Message) with the text:

   ```
   {{ $json.domain }}: {{ $json.alerts.join(', ') }}
   SSL expires in {{ $json.daysToSslExpiry }} days, domain in {{ $json.daysToDomainExpiry }} days.
   ```

6. On the same branch, add a **Send Email** node with the same text and the subject `Domain/SSL alert: {{ $json.domain }}`.
7. After importing the JSON file, open the HTTP Request, Slack and Send Email nodes and select your own credentials. The file contains placeholders (`REPLACE_WITH_YOUR_CREDENTIAL_ID`) instead of real credentials. Change the domains, Slack channel and email addresses, then activate the workflow.

If you prefer to keep the schedule in Apify (Option 0), replace the HTTP Request with a GET to the "rows of the last successful run" endpoint, and run the n8n workflow an hour after the Apify schedule.

## Make

1. Create a scenario and set its schedule to **Every day** at a fixed time.
2. Add **HTTP > Make a request**:
   - URL: `https://api.apify.com/v2/acts/duongtuanvu1111~domain-ssl-expiry-monitor/run-sync-get-dataset-items`
   - Method: `POST`
   - Headers: `Authorization` = `Bearer <your Apify token>`
   - Body type: Raw, Content type: JSON (application/json)
   - Request content: `{"domains": ["yourcompany.com", "www.yourshop.com"], "warnDays": 30, "onlyAlerts": true}`
   - Parse response: Yes
   - Timeout: 300
3. Run the module once so Make learns the response structure.
4. Add **Flow Control > Iterator** and map the response **Data** array into it. Each bundle is now one domain.
5. Click the link between the Iterator and the next module and add a **filter**: `hasAlert` (Boolean operators) **Equal to** `true`.
6. Add **Slack > Create a Message** and/or **Email > Send an Email**. Map `domain`, `alerts` (use `join(alerts; ", ")`), `daysToSslExpiry` and `daysToDomainExpiry` into the text.
7. Save and turn the scenario on.

Make also has an official Apify app. With it you can use **Watch Actor Runs** on the task from Option 0, then **Get Dataset Items**, instead of the HTTP module.

## Zapier, or any webhook receiver, via Apify integrations

This keeps the schedule in Apify (Option 0) and pushes to the other tool when a run finishes.

Zapier:

1. Create a Zap. As the trigger, choose the **Apify** app and the **Finished Task Run** event, connect your Apify account, and select the task from Option 0.
2. Add the action **Apify > Fetch Dataset Items** and map the dataset ID from the trigger.
3. Add **Filter by Zapier**: continue only if `hasAlert` is true. If the step returns several rows at once, add **Looping by Zapier** before the filter so each domain is handled separately.
4. Add **Slack > Send Channel Message** or **Email by Zapier > Send Outbound Email**, using `domain` and `alerts` in the text.

Plain webhook (your own endpoint, a Slack workflow webhook, etc.):

1. Open the task from Option 0 and go to the **Integrations** tab.
2. Add an **HTTP webhook**. Set the event to **Run succeeded** and the URL to your endpoint.
3. Apify sends a JSON payload that includes `resource.defaultDatasetId`. Your endpoint then fetches `https://api.apify.com/v2/datasets/<defaultDatasetId>/items` with your token and filters on `hasAlert`.

The same **Integrations** tab also lists ready-made Slack and email integrations. They send a message when the run finishes, not per domain, so use them as a "check the results" notice together with `onlyAlerts`.

## Google Sheets

Simplest way: use the Apify Google Sheets integration.

1. Open the task from Option 0, go to **Integrations**, and add **Google Sheets** (connect your Google account when asked).
2. Choose the spreadsheet and set it to append the run's rows after each successful run.
3. In the sheet, filter or add conditional formatting on the `hasAlert`, `daysToSslExpiry` and `daysToDomainExpiry` columns.

With `onlyAlerts` on, the sheet becomes a log of problems and changes. With it off, you get a full daily snapshot of every domain, which is useful for an audit (for example, which domains lack SPF or DMARC).

Alternative without an integration: in n8n or Make, follow the steps above and replace the Slack node with **Google Sheets > Append row**, mapping the fields you want.

Do not paste a URL that contains `?token=` into a spreadsheet formula such as `IMPORTDATA`. Anyone with access to the sheet could read your token.

## Plain cron + curl

For a server you already have. No other tool needed.

1. Save [`examples/curl.sh`](examples/curl.sh) or the script below as `/usr/local/bin/domain-check.sh`, and make it executable.

   ```bash
   #!/usr/bin/env bash
   set -euo pipefail
   rows=$(curl -sS --fail-with-body -X POST \
     "https://api.apify.com/v2/acts/duongtuanvu1111~domain-ssl-expiry-monitor/run-sync-get-dataset-items" \
     -H "Authorization: Bearer ${APIFY_TOKEN}" \
     -H "Content-Type: application/json" \
     -d '{"domains": ["yourcompany.com", "www.yourshop.com"], "warnDays": 30, "onlyAlerts": true}')
   alerts=$(echo "$rows" | jq -r '.[] | select(.hasAlert) | "\(.domain): \(.alerts | join(", "))"')
   if [ -n "$alerts" ]; then
     echo "$alerts" | mail -s "Domain/SSL alerts" you@yourcompany.com
   fi
   ```

2. Put the token in a file only your user can read, for example `~/.apify_token` with `chmod 600`.
3. Add a crontab line with `crontab -e`:

   ```
   0 8 * * * APIFY_TOKEN=$(cat ~/.apify_token) /usr/local/bin/domain-check.sh
   ```

4. Make sure `jq` and a working `mail` command are installed, or replace `mail` with a `curl` POST to a Slack incoming webhook.

The run uses the shared API history, so keep one domain list per script. For lists that take longer than 300 seconds, start the run with `POST .../runs`, wait, and read the rows with the "last successful run" endpoint.

# Automation (Google Apps Script)

`Code.gs` is deployed as a Google Apps Script **Web App**. It does two jobs:

| Trigger | What happens |
|---|---|
| `POST` from the backend (`task.completed`) | Appends a row to the **Completions** sheet |
| Time-driven trigger, weekly | Emails a digest of the week's tasks and minutes |

The backend never writes to Google directly — it posts one JSON event and
forgets about it. That keeps Google's auth out of the API and means a broken
or slow script can never fail a user's task completion.

## Deploy

1. Create a Google Sheet, then **Extensions → Apps Script**.
2. Replace `Code.gs` with this file.
3. **Project Settings → Script Properties** → add `SHARED_SECRET`.
4. **Deploy → New deployment → Web app** (*Execute as: Me*, *Access: Anyone*).
5. Copy the `/exec` URL into the backend's `COMPLETION_WEBHOOK_URL`.
6. For the digest: **Triggers → Add trigger →** `sendWeeklyDigest`, time-driven, weekly.

## Test the hook without the app

```bash
curl -X POST "$APPS_SCRIPT_URL" -H 'Content-Type: application/json' \
  -d '{"event":"task.completed","secret":"...","data":{"taskTitle":"Make Bed","zoneId":"bedroom","minutes":2}}'
```

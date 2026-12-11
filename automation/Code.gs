/**
 * Tidy Home — Google Apps Script automation.
 *
 * Deployed as a Web App, this receives the `task.completed` webhook from the
 * FastAPI backend and appends a row to a Google Sheet, so a household gets a
 * running log and a weekly summary without anyone opening the app.
 *
 * Deploy:
 *   1. script.google.com → New project → paste this file.
 *   2. Project Settings → Script Properties → add SHARED_SECRET.
 *   3. Deploy → New deployment → Web app → Execute as: Me,
 *      Who has access: Anyone. Copy the /exec URL.
 *   4. Put that URL in the backend's COMPLETION_WEBHOOK_URL, and the same
 *      secret in its WEBHOOK_SHARED_SECRET.
 */

const SHEET_NAME = 'Completions';
const HEADERS = ['Completed at', 'User', 'Task', 'Zone', 'Minutes'];

function doPost(e) {
  try {
    const secret = PropertiesService.getScriptProperties()
      .getProperty('SHARED_SECRET');
    const body = JSON.parse(e.postData.contents);

    // Reject anything that cannot prove it came from our backend.
    if (secret && body.secret !== secret) {
      return json({ ok: false, error: 'unauthorized' });
    }
    if (body.event !== 'task.completed') {
      return json({ ok: false, error: 'unsupported event' });
    }

    appendCompletion(body.data || {});
    return json({ ok: true });
  } catch (err) {
    console.error(err);
    return json({ ok: false, error: String(err) });
  }
}

function appendCompletion(data) {
  const sheet = getSheet();
  sheet.appendRow([
    data.completedAt ? new Date(data.completedAt) : new Date(),
    data.userId || '',
    data.taskTitle || data.taskId || '',
    data.zoneId || '',
    Number(data.minutes || 0),
  ]);
}

function getSheet() {
  const ss = SpreadsheetApp.getActiveSpreadsheet()
    || SpreadsheetApp.create('Tidy Home Log');
  let sheet = ss.getSheetByName(SHEET_NAME);
  if (!sheet) {
    sheet = ss.insertSheet(SHEET_NAME);
    sheet.appendRow(HEADERS);
    sheet.getRange(1, 1, 1, HEADERS.length).setFontWeight('bold');
    sheet.setFrozenRows(1);
  }
  return sheet;
}

function json(payload) {
  return ContentService
    .createTextOutput(JSON.stringify(payload))
    .setMimeType(ContentService.MimeType.JSON);
}

/**
 * Weekly digest. Attach a time-driven trigger (every Monday, 08:00) to email
 * the household what actually got done last week.
 */
function sendWeeklyDigest() {
  const sheet = getSheet();
  const rows = sheet.getDataRange().getValues().slice(1);
  const weekAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);

  const recent = rows.filter(function (r) { return new Date(r[0]) >= weekAgo; });
  if (recent.length === 0) return;

  const minutes = recent.reduce(function (sum, r) { return sum + Number(r[4] || 0); }, 0);
  const byZone = {};
  recent.forEach(function (r) {
    const zone = r[3] || 'unknown';
    byZone[zone] = (byZone[zone] || 0) + 1;
  });

  const lines = Object.keys(byZone).sort().map(function (zone) {
    return '• ' + zone + ': ' + byZone[zone] + ' task(s)';
  });

  const body = [
    recent.length + ' tasks done this week — ' + minutes + ' minutes total.',
    '',
  ].concat(lines).join('\n');

  MailApp.sendEmail({
    to: Session.getActiveUser().getEmail(),
    subject: 'Tidy Home — your week',
    body: body,
  });
}

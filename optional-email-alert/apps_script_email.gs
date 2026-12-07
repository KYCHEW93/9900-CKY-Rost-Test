// Google Apps Script (script.google.com > New project). Deploy > New deployment > Web app > Execute as: Me, Who has access: Anyone.
const SECRET = 'CHANGE-THIS-SECRET';                       // must match optional_email_alert.sql
const TO = 'superior@company.com,admin@company.com';       // who gets the alert (comma separated)
const APP_URL = 'https://YOUR-SITE-ADDRESS';
function doPost(e) {
  const d = JSON.parse(e.postData.contents);
  if (d.secret !== SECRET) return ContentService.createTextOutput('denied');
  const flag = d.on_behalf ? '[ON BEHALF] ' : '';
  const who = d.on_behalf ? `${d.requested_by} on behalf of ${d.employee}` : d.employee;
  MailApp.sendEmail(TO, `${flag}Schedule change request: ${d.employee}`,
    `${who} requested a change for day ${d.day} of ${d.month}.\nReason: ${d.reason}\n\nReview: ${APP_URL}`);
  return ContentService.createTextOutput('ok');
}

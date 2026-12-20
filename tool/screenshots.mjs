// Phone sized screenshots of every page of the web build, using demo links.
// Usage: node tool/screenshots.mjs http://localhost:8080 docs/screenshots
import { chromium } from "playwright";

const [base, out] = process.argv.slice(2);
const pages = [
  ["01_sign_in", ""],
  ["02_lock_screen", "demo=1&lock=1"],
  ["03_home", "demo=1"],
  ["04_send_money", "demo=1&screen=send"],
  ["05_quote_to_south_africa", "demo=1&screen=quote"],
  ["06_ecocash_payout", "demo=1&screen=ecocash"],
  ["07_receipt_with_tracking", "demo=1&receipt=1"],
  ["08_airtime", "demo=1&screen=airtime"],
  ["09_pay_bills", "demo=1&screen=bills"],
  ["10_move_money", "demo=1&screen=move"],
  ["11_mukando_savings_club", "demo=1&screen=mukando"],
  ["12_scheduled_sends", "demo=1&screen=scheduled"],
  ["13_activity", "demo=1&tab=1"],
  ["14_insights", "demo=1&tab=2"],
  ["15_profile", "demo=1&tab=3"],
  ["16_verify_identity", "demo=1&screen=verify"],
];

const browser = await chromium.launch();
const context = await browser.newContext({ viewport: { width: 412, height: 915 }, deviceScaleFactor: 2 });
for (const [name, query] of pages) {
  const page = await context.newPage();
  page.on("pageerror", (e) => console.log(name, "page error:", e.message));
  await page.goto(`${base}/${query ? "?" + query : ""}#/`, { waitUntil: "networkidle" });
  await page.waitForTimeout(4500);
  await page.screenshot({ path: `${out}/${name}.png` });
  console.log("saved", name);
  await page.close();
}
await browser.close();

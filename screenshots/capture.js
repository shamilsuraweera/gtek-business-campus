// Signs in to the Business Central web client and saves a picture of each LMS page.
const { chromium } = require('playwright');
const fs = require('fs');

const base = process.env.BC_URL.replace(/\/+$/, '');
const out = process.env.SHOT_DIR;

const pages = [
  ['01-courses', 50000],
  ['02-course-card', 50001],
  ['03-students', 50002],
  ['04-student-card', 50003],
  ['05-lms-setup', 50004],
  ['06-enrolments', 50005],
  ['07-class-sessions', 50007],
  ['08-attendance', 50008],
];

async function settle(page) {
  await page.waitForLoadState('networkidle', { timeout: 60000 }).catch(() => {});
  await page.waitForTimeout(8000);
}

// Reports what the browser sees as a run annotation, readable without downloading anything.
async function describe(page, label) {
  const parts = [`url=${page.url()}`, `title=${await page.title().catch(() => '?')}`];
  for (const [i, frame] of page.frames().entries()) {
    const text = await frame.locator('body').innerText({ timeout: 5000 }).catch(() => '?');
    parts.push(`frame${i}=${text.replace(/\s+/g, ' ').slice(0, 300)}`);
  }
  console.log(`::notice title=Browser ${label}::${parts.join(' | ')}`);
}

(async () => {
  fs.mkdirSync(out, { recursive: true });
  // The container serves plain HTTP on a made-up host name. Without this, Chromium
  // treats it as insecure and drops cookies that are marked Secure.
  const browser = await chromium.launch({
    args: [`--unsafely-treat-insecure-origin-as-secure=${new URL(base).origin}`],
  });
  const page = await browser.newPage({ viewport: { width: 1600, height: 900 }, ignoreHTTPSErrors: true });
  let failures = 0;
  try {
    await page.goto(`${base}/`, { timeout: 180000 });
    await page.fill('#UserName', process.env.BC_USER);
    await page.fill('#Password', process.env.BC_PASSWORD);
    await page.press('#Password', 'Enter');
    await settle(page);
    await describe(page, 'after sign-in');
    await page.waitForSelector('iframe', { state: 'attached', timeout: 180000 });
    await settle(page);
    await page.screenshot({ path: `${out}/00-home.png` });

    for (const [name, id] of pages) {
      try {
        await page.goto(`${base}/?page=${id}`, { timeout: 120000 });
        await page.waitForSelector('iframe', { state: 'attached', timeout: 120000 });
        await settle(page);
        await page.screenshot({ path: `${out}/${name}.png` });
        console.log(`saved ${name}`);
      } catch (e) {
        failures++;
        console.log(`::error title=Screenshot ${name}::${e.message.split('\n')[0]}`);
      }
    }

    // The attendance sheet needs a selected session, so open it from the session list.
    try {
      await page.goto(`${base}/?page=50007`, { timeout: 120000 });
      await settle(page);
      const frame = page.frameLocator('iframe').first();
      await frame.getByRole('menuitem', { name: 'Attendance Sheet' }).first().click({ timeout: 60000 });
      await settle(page);
      await page.screenshot({ path: `${out}/09-attendance-sheet.png` });
      console.log('saved 09-attendance-sheet');
    } catch (e) {
      failures++;
      await page.screenshot({ path: `${out}/09-attendance-sheet-failed.png` });
      console.log(`::error title=Screenshot attendance sheet::${e.message.split('\n')[0]}`);
    }
  } catch (e) {
    failures++;
    await page.screenshot({ path: `${out}/sign-in-failed.png` }).catch(() => {});
    await describe(page, 'at failure');
    console.log(`::error title=Screenshots::${e.message.split('\n')[0]}`);
  } finally {
    await browser.close();
  }
  process.exit(failures ? 1 : 0);
})();

// Run with Playwright installed: node tests/vault-upgrade.cjs
const assert = require('node:assert/strict');
const path = require('node:path');
const fs = require('node:fs');
const http = require('node:http');
const { chromium } = require('playwright');

async function main() {
  const root = path.resolve(__dirname, '..');
  const server = http.createServer((req, res) => {
    const url = new URL(req.url, 'http://localhost');
    const file = path.resolve(root, '.' + (url.pathname === '/' ? '/index.html' : url.pathname));
    if (!file.startsWith(root + path.sep)) { res.writeHead(404).end(); return; }
    const mime = {'.html':'text/html','.js':'application/javascript','.css':'text/css','.mp4':'video/mp4','.webp':'image/webp'};
    res.setHeader('Content-Type', mime[path.extname(file)] || 'text/plain');
    fs.createReadStream(file).on('error', () => res.writeHead(404).end()).pipe(res);
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const browser = await chromium.launch({executablePath:process.env.CHROMIUM_PATH || undefined});
  try {
    const context = await browser.newContext({viewport:{width:844,height:390},hasTouch:true});
    const pg = await context.newPage();
    const errors = [];
    pg.on('pageerror', error => errors.push(error.message));
    const url = 'http://127.0.0.1:' + server.address().port;
    await pg.goto(url + '/README.md');
    // The 0.4b format predates the recovery snapshot and save revision.
    await pg.evaluate(async () => {
      for (const [name,gold] of [['newmagicdee-academy',730],['newmagicdee-trial-academy',42],['newmagicdee-author-academy',91]]) {
        await new Promise((resolve,reject) => {
          const open=indexedDB.open(name,1);
          open.onupgradeneeded=()=>open.result.createObjectStore('vault');
          open.onerror=()=>reject(open.error);
          open.onsuccess=()=>{
            const db=open.result, tx=db.transaction('vault','readwrite'), store=tx.objectStore('vault');
            store.put({gold,owned:['afterimage','hero-trapper','arc'],equipped:'arc',best:[20,4,9,5]},'profile');
            store.put(10,'run/old');
            tx.oncomplete=()=>{db.close();resolve();};
          };
        });
      }
    });
    await pg.goto(url);
    await pg.locator('#academy-open').click();
    await pg.waitForFunction(()=>document.querySelector('#vault-gold').textContent==='730');
    const old=await pg.evaluate(()=>({owned:academyProfile.owned,equipped:academyProfile.equipped,best:academyProfile.best}));
    assert.deepEqual(old,{owned:['afterimage','hero-trapper','arc'],equipped:'arc',best:[20,4,9,5]});
    assert.equal(await pg.evaluate(async()=>{try{await vaultAction({testGold:0});return true;}catch{return false;}}),false);
    await pg.locator('[data-section="special"]').first().click();
    assert.equal(await pg.locator('#study-list [data-item]').count(),21);
    await pg.locator('[data-item="watchful-echo"]').click();
    assert(await pg.locator('#detail-action').isDisabled());
    await pg.locator('#academy-detail form button').click();
    assert.equal(await pg.evaluate(async()=>{await vaultAction({study:specialTalents.find(i=>i.id==='watchful-echo')});return academyProfile.gold;}),730);
    await pg.locator('[data-item="swift-echo"]').click();
    await pg.locator('#detail-action').click();
    await pg.waitForFunction(()=>academyProfile.gold===530);
    await pg.reload();
    const second=await context.newPage();await second.goto(url);
    const credit=page=>page.evaluate(async()=>{await vaultAction({run:'same-run',coins:19,cleared:8,role:1});});
    await Promise.all([credit(pg),credit(second)]);
    await second.close();
    const total=()=>pg.evaluate(async()=>{await vaultAction();return academyProfile.gold;});
    assert.equal(await total(),549);
    // Simulate loss of a database, while the same-origin recovery copy survives.
    await pg.evaluate(async()=>{
      (await openVault()).close();vaultConnection=null;
      await new Promise((resolve,reject)=>{const r=indexedDB.deleteDatabase(vaultName());r.onsuccess=resolve;r.onerror=reject;});
    });
    assert.equal(await total(),549);
    await credit(pg);
    await pg.evaluate(()=>vaultAction({run:'old',coins:10,cleared:1,role:0}));
    assert.equal(await total(),549);
    await pg.locator('#settings-open').click();
    assert(await pg.locator('#trial-wallet').isHidden());
    await pg.locator('#test-entry').click();
    // Use the author's password from the test runner. It is never written into the repository.
    if(process.env.AUTHOR_TEST_PIN){
      await pg.locator('#test-pin').fill(process.env.AUTHOR_TEST_PIN);
      // A successful mode switch reloads the document. Wait for its deferred
      // scripts instead of polling the new global while the page is parsing.
      await Promise.all([pg.waitForEvent('load'),pg.locator('#test-form [type=submit]').click()]);
      await pg.waitForFunction(()=>trialActive);
      assert.equal(await total(),42);
      await pg.locator('#settings-open').click();
      await pg.waitForFunction(()=>document.querySelector('#wallet-amount').value==='42');
      for(const amount of ['8500','0','280']){
        await pg.locator('#wallet-amount').fill(amount);
        await pg.locator('#wallet-apply').click();
        await pg.waitForFunction(v=>academyProfile.gold===v,Number(amount));
      }
      await pg.reload();assert.equal(await total(),280);
      await pg.locator('#start').click();await pg.locator('.hero-1').click();
      await pg.locator('.hero-1[aria-pressed=true]').click();
      await pg.locator('.choices button').first().click();await pg.locator('#pause').click();
      await pg.locator('#settings-open').click();
      await pg.waitForFunction(()=>document.querySelector('#wallet-target').value==='run' && !document.querySelector('#wallet-apply').disabled);
      await pg.locator('#wallet-amount').fill('715');await pg.locator('#wallet-apply').click();
      assert.equal(await pg.evaluate(()=>game.gold),715);
      assert.equal(await total(),280);
      await pg.reload();
      await pg.locator('#settings-open').click();
      await Promise.all([pg.waitForEvent('load'),pg.locator('#test-entry').click()]);
      await pg.waitForFunction(()=>!trialActive && !document.querySelector('#settings').open);
      assert.equal(await total(),549);
    }
    assert.deepEqual(errors,[]);
    console.log('Passed legacy balance and purchases, prerequisites, concurrent settlement, recovery and mode isolation.');
  } finally {
    await browser.close();await new Promise(resolve=>server.close(resolve));
  }
}
main().catch(error=>{console.error(error);process.exitCode=1;});

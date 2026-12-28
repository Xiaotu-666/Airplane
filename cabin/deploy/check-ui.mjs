import {chromium} from '../services/personnel/target/ui-test/node_modules/playwright-core/index.mjs'
import {readFileSync,mkdirSync} from 'node:fs'
import {fileURLToPath} from 'node:url'
import assert from 'node:assert/strict'
const env=Object.fromEntries(readFileSync(new URL('../.env',import.meta.url),'utf8').trim().split(/\r?\n/).map(s=>s.split('=')))
const output=fileURLToPath(new URL('./target/',import.meta.url))
mkdirSync(output,{recursive:true})
const browser=await chromium.launch({channel:'msedge',headless:true})
try {
  const page=await browser.newPage({viewport:{width:1440,height:900}})
  await page.goto('http://127.0.0.1/')
  await page.locator('input[type=password]').fill(env.DEMO_TEAM)
  const click=name=>page.getByRole('button',{name,exact:true}).click()
  await click('进入人员管理')
  await page.locator('tbody tr').first().waitFor()
  assert.ok((await page.locator('tbody tr').count())>0)
  await page.screenshot({path:output+'deployed-directory.png'})
  await click('考勤汇总')
  await page.getByText('SIM-E0001',{exact:true}).first().waitFor()
  await page.screenshot({path:output+'deployed-attendance.png'})
  console.log('PASS: Edge -> nginx -> gateway -> personnel -> scoped team data')
} finally {await browser.close()}

import assert from 'node:assert/strict'
import { mkdir, readdir } from 'node:fs/promises'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import { chromium } from '../.demo/ui-test/node_modules/playwright-core/index.mjs'

// Use the member D isolated demo from member_d_local.py with its synthetic accounts.
const url = new URL(process.argv[2])
assert.ok(['localhost', '127.0.0.1'].includes(url.hostname) && url.protocol === 'http:')
const cabin = fileURLToPath(new URL('../', import.meta.url))
const project = path.dirname(path.resolve(cabin))
const seed = (await readdir(project)).find(name => name.endsWith('最终发放版'))
const invalidFile = path.join(project, seed, '02_数据包', '03_异常与边界', 'invalid_events.csv')
const evidence = path.join(cabin, '.demo', 'ui-test', 'evidence')
await mkdir(evidence, { recursive: true })

const browser = await chromium.launch({ channel: 'msedge', headless: true })
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } })
try {
  const errors = []
  page.on('pageerror', error => errors.push(error.message))
  const button = name => page.getByRole('button', { name, exact: true })
  const login = async username => {
    await page.getByLabel('账号', { exact: true }).fill(username)
    await page.getByLabel('密码', { exact: true }).fill('demo')
    await button('登录').click()
    await button('退出').waitFor()
  }
  await page.goto(new URL('/member-d.html', url).href)
  await login('sim_team_assistant_01_01')
  await page.locator('tbody tr').first().waitFor()
  await page.getByLabel('员工编号', { exact: true }).fill('SIM-E0001')
  await button('查询').click()
  await page.locator('tbody tr').filter({ hasText: 'SIM-E0001' }).first().waitFor()
  await page.screenshot({path: path.join(evidence, 'event-list.png')})
  await button('CSV 导入').click()
  await page.locator('input[type=file]').setInputFiles(invalidFile)
  await button('预览校验').click()
  await page.getByText('DUPLICATE_SOURCE', { exact: true }).waitFor()
  assert.equal(await page.locator('tbody tr').count(), 6)
  assert.ok(await button('整批提交').isDisabled())
  await page.screenshot({path: path.join(evidence, 'import-errors.png')})
  await button('退出').click()

  let releaseEvents
  const delayEvents = new Promise(resolve => { releaseEvents = resolve })
  await page.route('**/api/v1/events?*', async route => {
    await delayEvents
    await route.continue()
  }, {times:1})
  const delayedResponse = page.waitForResponse(r => r.url().includes('/api/v1/events?'))
  await login('sim_dept_reviewer')
  await button('计分规则').click()
  await page.getByText('安全建议采纳',{exact:true}).waitFor()
  releaseEvents()
  await (await delayedResponse).finished()
  await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))
  assert.equal(await page.locator('tbody tr').count(), 12)
  await button('新增规则版本').waitFor()
  await button('退出').click()
  await login('sim_emp_0001')
  await button('提交申诉').click()
  await page.getByRole('heading', { name: '本人申诉' }).waitFor()
  await page.locator('select option').filter({hasText: 'PUB-12'}).waitFor({state:'attached'})
  assert.equal(await button('事件台账').count(), 0)
  await page.screenshot({path: path.join(evidence, 'employee-appeal.png')})
  assert.deepEqual(errors, [])
  console.log('PASS Edge: event filter, 6 import errors, rule management, employee appeal and role switching')
} catch(error) {
  await page.screenshot({path: path.join(evidence,'failed.png')})
  console.error((await page.locator('body').innerText()).slice(0,600))
  throw error
} finally {
  await browser.close()
}

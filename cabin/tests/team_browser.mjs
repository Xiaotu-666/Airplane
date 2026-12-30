import assert from 'node:assert/strict'
import { mkdir } from 'node:fs/promises'
import { join } from 'node:path'
import { pathToFileURL } from 'node:url'

const origin = process.env.CABIN_TEST_URL
const password = process.env.CABIN_ACCEPTANCE_PASSWORD
const output = process.env.CABIN_UI_EVIDENCE_DIR
const modulePath = process.env.CABIN_BROWSER_MODULE
const { chromium } = await import(modulePath ? pathToFileURL(modulePath).href : 'playwright')
const browser = await chromium.launch({ executablePath: process.env.CABIN_BROWSER_PATH, headless: true })

async function login(username, viewport) {
  const context = await browser.newContext({ viewport })
  const page = await context.newPage()
  await page.goto(origin)
  await page.locator('[autocomplete="username"]').fill(username)
  await page.locator('[autocomplete="current-password"]').fill(password)
  await page.locator('form button[type="submit"]').click()
  const navigation = page.getByRole('navigation', { name: '主导航' })
  await navigation.waitFor()
  return { context, page, navigation }
}

function response(page, pathname, filter = () => true) {
  return page.waitForResponse(reply => {
    const url = new URL(reply.url())
    return reply.ok() && url.pathname === '/api/v1' + pathname && filter(url.searchParams)
  })
}

async function layout(page) {
  assert.equal(await page.locator('iframe').count(), 0)
  assert.equal(await page.getByRole('main').count(), 1)
  assert.equal(await page.getByRole('navigation', { name: '主导航' }).count(), 1)
  assert(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth + 1))
}

async function screenshot(page, name) {
  if (output) await page.screenshot({ path: join(output, name + '.png'), animations: 'disabled' })
}

try {
  if (output) await mkdir(output, { recursive: true })
  const employee = await login('sim_emp_0001', { width: 1440, height: 980 })
  const appealRequest = response(employee.page, '/appeals')
  await employee.navigation.getByRole('link', { name: '我的申诉' }).click()
  const appeals = await (await appealRequest).json()
  assert(appeals.items.some(item => item.status === 'CLOSED'))
  await employee.page.getByRole('heading', { name: '我的申诉' }).waitFor()
  await employee.page.locator('tbody').getByText('已结案', { exact: true }).first().waitFor()
  await layout(employee.page)
  const resultRequest = response(employee.page, '/results')
  await employee.navigation.getByRole('link', { name: '绩效查询' }).click()
  const ownResults = await (await resultRequest).json()
  assert(ownResults.items.length && ownResults.items.every(item => item.employee_id === 'SIM-E0001'))
  const work = employee.page.locator('.performance-workspace')
  await work.locator('tbody tr').first().waitFor()
  assert.equal(await work.getByRole('button', { name: '核算任务', exact: true }).count(), 0)
  await layout(employee.page)
  await screenshot(employee.page, 'employee-performance')
  await employee.context.close()

  const reviewer = await login('sim_dept_reviewer', { width: 1440, height: 980 })
  await reviewer.navigation.getByRole('link', { name: '绩效查询' }).click()
  const dashboard = reviewer.page.locator('.performance-workspace')
  const category = dashboard.locator('button[data-category]').first()
  await category.waitFor()
  await layout(reviewer.page)
  await screenshot(reviewer.page, 'performance-dashboard')
  const categoryRows = response(reviewer.page, '/results', query => query.has('event_category'))
  await category.click()
  const results = await (await categoryRows).json()
  assert(results.items.length > 0)
  await dashboard.getByRole('heading', { name: '绩效查询', exact: true }).waitFor()
  await reviewer.navigation.getByRole('link', { name: '审批待办' }).click()
  await reviewer.page.getByRole('table').first().waitFor()
  await layout(reviewer.page)
  await screenshot(reviewer.page, 'approval-workspace')
  await reviewer.context.close()

  const assistant = await login('sim_team_assistant_01_01', { width: 390, height: 900 })
  const eventRows = response(assistant.page, '/events', query => query.get('page_size') === '20')
  await assistant.navigation.getByRole('link', { name: '奖惩事件' }).click()
  await assistant.page.getByRole('button', { name: '新增事件' }).waitFor()
  assert((await (await eventRows).json()).items.length > 0)
  await assistant.page.locator('tbody tr').first().waitFor()
  await layout(assistant.page)
  assert.equal(await assistant.page.getByRole('navigation', { name: '奖惩事件功能' }).count(), 1)
  await screenshot(assistant.page, 'events-mobile')
  await assistant.navigation.getByRole('link', { name: '人员与考勤' }).click()
  await assistant.page.getByRole('heading', { name: '组织与员工', exact: true }).waitFor()
  await layout(assistant.page)
  await assistant.page.getByRole('button', { name: '派驻管理', exact: true }).click()
  await assistant.page.getByRole('heading', { name: /派驻/ }).first().waitFor()
  await layout(assistant.page)
  await screenshot(assistant.page, 'assignments-mobile')
  await assistant.context.close()
  console.log('PASS unified browser layout, role-scoped performance, chart drill-down, approvals and mobile operations')
} finally {
  await browser.close()
}

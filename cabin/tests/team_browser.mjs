import assert from 'node:assert/strict'
import { mkdir, writeFile } from 'node:fs/promises'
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
    return reply.request().method() === 'GET' && url.pathname === '/api/v1' + pathname && filter(url.searchParams)
  }).then(reply => {
    assert(reply.ok(), `GET ${pathname} returned HTTP ${reply.status()}`)
    return reply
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

async function submit(page, path, button, status) {
  const pending = page.waitForResponse(reply => reply.request().method() === 'POST'
    && new URL(reply.url()).pathname === '/api/v1' + path)
  await button.click()
  const reply = await pending
  const body = await reply.json()
  assert.equal(reply.status(), status, JSON.stringify(body))
  return body
}

async function findEvent(page, employeeId, period, eventId) {
  const filters = page.locator('form.filters')
  await filters.getByLabel('员工编号', { exact: true }).fill(employeeId)
  await filters.getByLabel('考核月', { exact: true }).fill(period)
  await filters.getByRole('button', { name: '查询', exact: true }).click()
  const row = page.getByRole('row').filter({ hasText: eventId })
  await row.waitFor()
  return row
}

async function exerciseEventWrites() {
  const viewport = { width: 1440, height: 980 }
  const reviewer = await login('sim_dept_reviewer', viewport)
  await reviewer.navigation.getByRole('link', { name: '奖惩事件' }).click()
  await reviewer.page.getByRole('button', { name: '计分规则', exact: true }).click()
  await reviewer.page.getByRole('button', { name: '新增规则版本' }).click()
  const rule = reviewer.page.locator('.drawer')
  await rule.getByLabel('规则编号').fill('BROWSER-FULL-ATTENDANCE')
  await rule.getByLabel('版本', { exact: true }).fill('1.0')
  await rule.getByLabel('规则名称').fill('全勤奖励')
  await rule.getByLabel('类别').selectOption('ATTENDANCE')
  const rejected = await submit(reviewer.page, '/rules', rule.getByRole('button', { name: '创建版本' }), 422)
  assert.equal(rejected.code, 'FULL_ATTENDANCE_AUTOMATIC')
  await rule.locator('.error').waitFor()
  await screenshot(reviewer.page, 'duplicate-attendance-rule-rejected')
  await reviewer.context.close()

  const employeeId = 'SIM-E0001'
  const period = '2025-02'
  const assistant = await login('sim_team_assistant_01_01', viewport)
  await assistant.navigation.getByRole('link', { name: '奖惩事件' }).click()
  await assistant.page.getByRole('button', { name: '新增事件' }).click()
  const draft = assistant.page.locator('.drawer')
  await draft.getByLabel('员工编号').fill(employeeId)
  await draft.getByLabel('来源号').fill(`BROWSER-DELIVERY-${Date.now()}`)
  await draft.getByLabel('规则版本').selectOption('RULE-02|1.0')
  for (const label of ['发生日期', '发文日期', '接收日期']) {
    await draft.getByLabel(label).fill(period + '-18')
  }
  await draft.getByLabel('事件描述').fill('浏览器验收通过发放版的合成名册登记服务事件')
  const created = await submit(assistant.page, '/events', draft.getByRole('button', { name: '保存草稿' }), 201)
  assert.equal(created.status, 'DRAFT')
  await draft.waitFor({ state: 'hidden' })
  const draftRow = await findEvent(assistant.page, employeeId, period, created.event_id)
  await draftRow.getByRole('button', { name: '查看', exact: true }).click()
  const submitted = await submit(assistant.page, '/events/' + created.event_id + '/submit',
    draft.getByRole('button', { name: '提交待审' }), 200)
  assert.equal(submitted.status, 'SUBMITTED')
  await assistant.context.close()

  const leader = await login('sim_team_leader_01_01', viewport)
  await leader.navigation.getByRole('link', { name: '奖惩事件' }).click()
  const pending = await findEvent(leader.page, employeeId, period, created.event_id)
  await pending.getByRole('button', { name: '查看', exact: true }).click()
  const review = leader.page.locator('.drawer')
  await review.getByLabel('审核意见').fill('核对发放版业务编号、规则版本和事件日期')
  const approved = await submit(leader.page, '/events/' + created.event_id + '/review',
    review.getByRole('button', { name: '审核', exact: true }), 200)
  assert.equal(approved.status, 'APPROVED')
  await review.waitFor({ state: 'hidden' })
  await pending.getByText('已通过', { exact: true }).waitFor()
  const download = leader.page.waitForEvent('download')
  await leader.page.getByRole('button', { name: '导出 CSV' }).click()
  const exported = await download
  assert.match(exported.suggestedFilename(), /\.csv$/i)
  const stream = await exported.createReadStream()
  const parts = []
  for await (const part of stream) parts.push(part)
  assert(Buffer.concat(parts).toString('utf8').includes(created.event_id))
  await screenshot(leader.page, 'browser-event-approved')
  if (output) {
    const record = { eventId: created.event_id, employeeId, period, states: [created.status, submitted.status, approved.status],
      attendanceError: rejected.code, exported: true }
    await writeFile(join(output, 'browser-event-actions.json'), JSON.stringify(record, null, 2) + '\n')
  }
  await leader.context.close()
  console.log('PASS browser rejected a duplicate attendance rule, entered and approved a real event, and downloaded its CSV')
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
  const firstResponse = await categoryRows
  const firstQuery = new URL(firstResponse.url()).searchParams
  const firstPage = await firstResponse.json()
  assert.equal(firstQuery.get('page'), '1')
  assert.equal(firstQuery.get('page_size'), '20')
  assert.equal(firstPage.page, 1)
  assert.equal(firstPage.page_size, 20)
  assert.equal(firstPage.items.length, 20)
  const nextRows = response(reviewer.page, '/results', query => query.get('page') === '2'
    && query.get('event_category') === firstQuery.get('event_category'))
  await dashboard.getByRole('button', { name: '下一页', exact: true }).click()
  const secondResponse = await nextRows
  const secondPage = await secondResponse.json()
  assert.equal(new URL(secondResponse.url()).searchParams.get('page_size'), '20')
  assert.equal(secondPage.page, 2)
  assert.equal(secondPage.page_size, 20)
  assert.equal(secondPage.total, firstPage.total)
  assert(secondPage.items.length > 0)
  const firstEmployees = new Set(firstPage.items.map(row => row.employee_id))
  assert(secondPage.items.every(row => !firstEmployees.has(row.employee_id)))
  if (output) {
    const pagination = [firstPage, secondPage].map(data => ({
      page: data.page, pageSize: data.page_size, rowCount: data.items.length, total: data.total,
    }))
    await writeFile(join(output, 'performance-pagination.json'), JSON.stringify(pagination, null, 2) + '\n')
  }
  console.log(`PASS chart detail pagination ${firstPage.items.length} + ${secondPage.items.length} of ${firstPage.total}`)
  await dashboard.getByRole('heading', { name: '绩效查询', exact: true }).waitFor()
  const calculations = response(reviewer.page, '/calculations', query => query.get('page') === '1')
  await dashboard.getByRole('button', { name: '核算任务', exact: true }).click()
  assert.equal((await (await calculations).json()).page_size, 20)
  const approvalRows = response(reviewer.page, '/reviews', query => query.get('page') === '1')
  await reviewer.navigation.getByRole('link', { name: '审批待办' }).click()
  assert.equal((await (await approvalRows).json()).page_size, 20)
  await reviewer.page.getByRole('table').first().waitFor()
  await layout(reviewer.page)
  await screenshot(reviewer.page, 'approval-workspace')
  const publications = response(reviewer.page, '/publications', query => query.get('page') === '1')
  await reviewer.navigation.getByRole('link', { name: '公示管理' }).click()
  assert.equal((await (await publications).json()).page_size, 20)
  await reviewer.page.getByRole('table').locator('tbody tr').first().waitFor()
  assert(await reviewer.page.getByRole('table').locator('tbody tr').count() <= 20)
  await reviewer.context.close()

  const admin = await login('sim_system_admin', { width: 1440, height: 980 })
  await admin.navigation.getByRole('link', { name: '工作台', exact: true }).click()
  await admin.page.waitForURL('**/#/home')
  const accounts = response(admin.page, '/users', query => query.get('page') === '1')
  await admin.navigation.getByRole('link', { name: '账号管理' }).click()
  const accountPage = await (await accounts).json()
  assert.equal(accountPage.page_size, 20)
  assert.equal(accountPage.items.length, 20)
  const nextAccounts = response(admin.page, '/users', query => query.get('page') === '2')
  await admin.page.getByRole('button', { name: '下一页', exact: true }).click()
  const accountNext = await (await nextAccounts).json()
  assert.equal(accountNext.page_size, 20)
  const accountIds = new Set(accountPage.items.map(account => account.user_id))
  assert(accountNext.items.every(account => !accountIds.has(account.user_id)))
  await screenshot(admin.page, 'account-pagination')
  await admin.context.close()
  console.log('PASS calculation jobs, approvals, publications and accounts default to 20 rows')

  const assistant = await login('sim_team_assistant_01_01', { width: 390, height: 900 })
  const eventRows = response(assistant.page, '/events')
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
  if (process.argv.includes('--write-fixtures')) await exerciseEventWrites()
  console.log('PASS unified browser layout, role-scoped performance, chart drill-down, approvals and mobile operations')
} finally {
  await browser.close()
}
